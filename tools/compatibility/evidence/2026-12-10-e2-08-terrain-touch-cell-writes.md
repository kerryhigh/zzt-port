# E2-08 Invisible Wall and Forest Touch Cell Writes

The existing direct compiled-Pascal terrain-touch probe now captures the `BoardDrawTile` writes from `ElementInvisibleTouch` at `ELEMENTS.PAS:1186` and `ElementForestTouch` at `ELEMENTS.PAS:1196`. It covers invisible-wall conversion and forest first-use/repeat routes.

The three routes call the untouched Pascal touch callbacks and the shared production callbacks at tile `(11,10)`. Both video callbacks capture the target screen coordinate `(10,9)` and require exactly one ordered write:

- Invisible wall changes to a normal tile and writes `(10,9, DOS attribute=$2A, CP437=$B2)`.
- Forest first-use and repeat both clear the tile and write `(10,9, DOS attribute=$0F, CP437=$20)`.

## Verification

- Direct reference: Turbo Pascal 5.5 `TPC.EXE`, SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`, executed under DOSBox-X 2022.09.0, SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TerrainTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'` (exit code 0).
- Two fresh DOSBox-X executions produced byte-identical `TERRAIN.OUT` captures: 354 raw DOS-CRLF bytes, SHA-256 `063952F7C1EFC705DC3E151EA8F86E784AF4417E3738A2A48BE55420950DAD28`. Retained output: [`2026-12-10-e2-08-terrain-touch-cell-events.out`](2026-12-10-e2-08-terrain-touch-cell-events.out).
- The direct Pascal/production comparison matched 6/6 existing state/sound routes and 70/70 fields, plus 3/3 cell writes and 15/15 event fields (85/85 fields total).
- The focused runtime compatibility suite passed once (exit code 0).

## Scope and interventions

`TERRAIN.PAS` controls the board, target tiles, and first-use/repeat flags, assigns a capture-only `VideoWriteText` callback, and calls the original `ElementDefs[E_INVISIBLE].TouchProc` and `ElementDefs[E_FOREST].TouchProc`. The callback records only writes at video coordinate `(10,9)` and suppresses physical output. Production calls the actual `zoo_e_invisible_touch`, `zoo_e_forest_touch`, `zoo_board_draw_tile`, and `test_video_write`. The Pascal and production touch calls use the same tile coordinates. No gameplay implementation, timer, RNG, allocator result, pointer value, audio device, or host framebuffer is substituted.

This verifies the existing subordinate rows `E2-08-DRAW-ELEMENTS-1186` and `E2-08-DRAW-ELEMENTS-1196` for these three routes only. It adds no acceptance case, integrated fixture, clean-suite credit, or blocker-closure credit. E2-08 AC002 remains partial and AC005 remains pending.
