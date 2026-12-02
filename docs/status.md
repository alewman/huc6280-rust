<!-- SPDX-License-Identifier: MIT -->
# Status

The gate is `scripts/ladder.sh` (added 2026-12-02): `cargo fmt --check` and `cargo clippy
-D warnings` from rustup's stable toolchain, `cargo test --release`, rungs 1 to 5
(`scripts/rung1.sh` ... `rung5.sh`, the reference run live), and with `--faults` rung 6, the
seeded faults. It stops at the first failure. The README's "How it is proven" says what each
rung is.

## 2026-12-02: repinned to huc6280-python `684ec86`

The reference moved from `03d1247` to `684ec86`: four commits of tool and document moves from the
GPL clean-out (cc65 through `CC65_DIR`; the Mednafen trace build and the closed-box pins moved
to emu-tools-gpl/emu-tools-gpl2). In `src/` only `_alu.py`'s docstring changed (where the
Mednafen trace patch lives); it is carried into `src/alu.rs`'s header. `tests/dormann.py` now
finds cc65 through `CC65_DIR`; `scripts/reference_dormann.py` imports it from the reference, so
the change arrives with the repin, and its docstring says so. The reference venv was reinstalled
(`scripts/fetch_huc6280python.sh "" ../huc6280-python`): the checkout at `684ec86`, clean, the
package installed editable from it, 6502-python at `58d6d32` (pip's `direct_url.json`).

`nice taskset -c 24-31 scripts/ladder.sh --faults` on the tree of the repin commit,
2026-12-02 (rustc 1.93.1; clippy from rustup stable; the reference on PyPy 7.3.20),
log `external/logs/ladder-2026-12-02.log` (not committed):

| Step | Result |
| --- | --- |
| fmt, clippy `-D warnings` (stable) | clean |
| `cargo test --release` | 23 tests pass |
| 1 | arithmetic tables identical; 5 of 5 scenarios identical |
| 2 | 640,000 cases on both cores, 0 judged differently, under both decimal formulas (masks as in the README) |
| 3 | `success at $5675 after 20936652 instructions (test case 240)` on both |
| 4 | 38 of 38 scenarios identical |
| 5 | 6 of 6 MAME replays (21,013,980 instructions) and both synthetic digests identical |
| 6 | 40 caught, 0 missed (11 by the SingleStepTests sample, 7 by rung 1, 21 by rung 4, 1 by rung 5's synthetic program: the split recorded in docs/seeded-faults.md) |

Ladder passed (exit 0). Wall time about 75 minutes on eight CPUs, most of it rung 2's reference
side and rung 6.

The corpus was huc6280-python's own checkout of SingleStepTests huc6280 at `4ce378e`
(`../huc6280-python/reference/src/huc6280/v1`; the ladder falls back to it when
`external/huc6280-sst` is absent). The MAME traces are the reference's `tests/mame_traces`
(made from the user's ROMs, never committed).

Nothing here was run on a real console: every count above is equivalence with the reference
(execution fidelity), not hardware accuracy.
