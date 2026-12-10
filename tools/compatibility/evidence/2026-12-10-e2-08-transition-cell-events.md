# E2-08 transition cell events

## Result

The direct compiled Pascal capture and the shared LibZoo production renderer match every ordered cell write in both remaining transition producer routes. This verifies the two frozen source-callsite rows `E2-08-CELL-GAME-0363` and `E2-08-DRAW-GAME-0424`; it does not close E2-08-AC002 or AC005 because other callsites and `BoardDrawTile` branches remain partial.

| Route | Direct Pascal writes | Production writes | Result |
| --- | ---: | ---: | --- |
| `TransitionDrawToFill(#219, $44)` during world load | 1,500 | 1,500 | Exact ordered match |
| `TransitionDrawToFill(#219, $05)` plus `TransitionDrawToBoard` | 3,170 | 3,170 | Exact ordered match |

Each event compares the original byte X/Y coordinate, color attribute, and glyph byte. The board-change capture contains 1,500 transition fill writes, 170 border writes, and 1,500 tile writes. The border loop's repeated corner writes are retained and compared in their original order.

## Controlled setup and interventions

- Compiled the untouched reconstructed Pascal engine modules with Turbo Pascal 5.5 in two separate DOSBox-X sessions. `TRNDRAW.PAS` assigns an output-only `VideoWriteText` capture procedure; no reference gameplay routine is patched.
- `WorldCreate` and `BoardCreate` establish the original engine state. A repeatable 60×25 board uses empty, normal, solid, and white text tiles with patterned byte colors. Darkness and monochrome are disabled so the capture covers empty, normal-element, solid-element, and text drawing paths.
- The probe seeds `TransitionTable` with the deterministic permutation `cell[i] = (i * 37) mod 1500`. This isolates drawing from RNG initialization; the separate `TRNTBL.OUT` differential continues to verify `GenerateTransitionTable` and its RNG state.
- Production uses the same board and permutation setup in `run_transition_cell_capture_checks`, captures the actual `zoo_board_draw_fill_transition` and `zoo_board_draw_transition` routines, and returns the ordered callback events. No alternate behavior model is used.
- The two direct Pascal output files from fresh sessions were byte-identical. The comparison reports the first differing event with two writes of context on either side if a mismatch occurs.

## Reproduction

From the repository root, with the excluded Turbo Pascal 5.5 toolchain staged at `build/pascal-compat-run/Z` and DOSBox-X 2022.09.0 installed at `C:\DOSBox-X\dosbox-x.exe`:

```powershell
& '.\tools\pascal-compat\verify.ps1' `
  -TransitionCellsOnly `
  -PascalToolchain 'build\pascal-compat-run\Z' `
  -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The focused command rebuilds the shared runtime compatibility harness and runs its regression suite before comparing the Pascal output. On 2026-12-10 it exited 0: 4,670/4,670 ordered writes matched and the runtime suite passed. A final repeat using the updated two-session guard is recorded in `latest_verification.json`.

## Preserved direct oracle output

[`2026-12-10-e2-08-transition-cell-events.out`](2026-12-10-e2-08-transition-cell-events.out) is the raw direct Pascal event capture, 166,688 bytes, SHA-256 `53a87c7cdac129fa38f9751ca7124330ea25c6dc3b7ebd0fa191c1af9518b5ae`.

Evidence class: **D+DP**. The result covers only these two transition callsites and the stated controlled board matrix; it does not claim complete cell-output coverage or Engine 2.0 completion.
