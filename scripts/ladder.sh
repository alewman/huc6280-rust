#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# The gate: every rung of this transcription, in order, stopping at the first failure
# (README "How it is proven" and docs/status.md have the counts). The reference's side of
# every rung is run live, from external/huc6280-python (scripts/fetch_huc6280python.sh).
#
#   scripts/ladder.sh            # fmt, clippy, cargo test, rungs 1-5
#   scripts/ladder.sh --faults   # and rung 6, the seeded faults (slow)
#
# Needs: the reference fetched (scripts/fetch_huc6280python.sh), Dormann's source
# (scripts/fetch_dormann.sh) and cc65 2.19 (CC65_DIR or the PATH), the SingleStepTests
# corpus (CORPUS, default external/huc6280-sst/v1, else the reference checkout's
# reference/src/huc6280/v1 beside this repository), and for rung 5's replays the MAME
# traces (TRACES, default ../huc6280-python/tests/mame_traces; the synthetic runs alone
# without them). Everything niced; JOBS parallel processes (default 8).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
export PYPY_GC_NURSERY="${PYPY_GC_NURSERY:-1M}"
export JOBS="${JOBS:-8}"
CORPUS=${CORPUS:-"$ROOT/external/huc6280-sst/v1"}
[ -d "$CORPUS" ] || CORPUS="$ROOT/../huc6280-python/reference/src/huc6280/v1"
TRACES=${TRACES:-"$ROOT/../huc6280-python/tests/mame_traces"}
NICE="nice -n 19"
step() { printf '\n== %s\n' "$*"; }

step "0. format, lint (rustup stable), cargo test --release"
# fmt and clippy from rustup's stable toolchain when there is one (CI's may be newer).
STABLE=$(ls -d "$HOME"/.rustup/toolchains/stable-*/bin 2>/dev/null | head -1 || true)
LINT_CARGO=cargo
[ -n "$STABLE" ] && LINT_CARGO="env PATH=$STABLE:$PATH $STABLE/cargo"
$LINT_CARGO fmt --check
$NICE $LINT_CARGO clippy --release --all-targets --target-dir external/target-clippy-stable -- -D warnings
TESTS=$($NICE cargo test --release 2>&1) || { printf '%s\n' "$TESTS" | tail -30; echo "cargo test: FAILED"; exit 1; }
echo "cargo test: $(printf '%s\n' "$TESTS" | grep -o '[0-9]* passed' | awk '{ n += $1 } END { print n }') tests pass"

step "1. directed trace lockstep and the ADC/SBC tables"
$NICE scripts/rung1.sh

step "2. SingleStepTests huc6280, all 640,000 cases, both decimal formulas ($CORPUS)"
$NICE scripts/rung2.sh "$CORPUS"

step "3. Dormann's 65C02 extended opcodes test, relocated"
$NICE scripts/rung3.sh

step "4. interrupts in lockstep"
$NICE scripts/rung4.sh

step "5. MAME replays and the synthetic long runs"
$NICE scripts/rung5.sh "$TRACES"

if [ "${1:-}" = "--faults" ]; then
    step "6. seeded faults (each must be caught)"
    $NICE scripts/rung6.sh "$CORPUS"
fi
step "ladder passed"
