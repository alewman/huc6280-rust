#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# The reference, huc6280-python at the pinned commit (684ec86: its history reset of 2026-11-21,
# 5cff9e8, which is the clean rewrite 6ce348e plus SPDX lines with the GPL tools moved out; the
# repin of 6502-python to 58d6d32 after that repository's history rewrite (03d1247: the same
# core); then tool and document moves only: cc65 through CC65_DIR, the Mednafen trace build and
# the closed-box pins moved to emu-tools-gpl/emu-tools-gpl2, one docstring in _alu.py),
# into external/ with a venv (its 6502-python dependency comes with it, by its own pin).
# Usage: scripts/fetch_huc6280python.sh [DEST] [SOURCE]
#   SOURCE: a git URL or a local clone (default: GitHub); the commit is fetched
#   from it, so a local clone that has the commit works too.
#   PYTHON picks the interpreter for the venv (PyPy runs the long rungs several
#   times faster).
set -euo pipefail
COMMIT=684ec8630731806fd16e4d4ea289b1d0006aeb0d
ROOT=$(cd "$(dirname "$0")/.." && pwd)
DEST=${1:-"$ROOT/external/huc6280-python"}
SOURCE=${2:-https://github.com/alewman/huc6280-python}
PYTHON=${PYTHON:-"$HOME/.local/opt/pypy3.11-v7.3.20-linux64/bin/pypy3.11"}
command -v "$PYTHON" > /dev/null || PYTHON=python3
if [ ! -d "$DEST/.git" ]; then
    git clone -q "$SOURCE" "$DEST"
fi
git -C "$DEST" fetch -q "$SOURCE" "$COMMIT" 2>/dev/null || true
git -C "$DEST" checkout -q "$COMMIT"
if [ ! -x "$DEST/.venv/bin/python" ]; then
    "$PYTHON" -m venv "$DEST/.venv"
fi
"$DEST/.venv/bin/python" -m pip install -q -e "$DEST"
echo "huc6280-python $(git -C "$DEST" rev-parse --short HEAD) in $DEST"
