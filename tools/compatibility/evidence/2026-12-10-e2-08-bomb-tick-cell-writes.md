# E2-08 ElementBombTick Cell Write

The direct compiled-Pascal Bomb probe now captures the `BoardDrawTile` write from the fuse-4 countdown route at `ELEMENTS.PAS:562`. After the original callback decrements the fuse from 4 to 3, it draws the bomb at screen coordinate `(9,9)` with DOS attribute `$28` and CP437 character `$33` (`3`).

The production capture enables cell recording only for the same fuse-4 route and requires one ordered write at the target coordinate.

## Verification

- Direct reference: Borland Turbo Pascal 5.5 `TPC.EXE`, SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`, executed under DOSBox-X 2022.09.0, SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BombTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'` (exit code 0).
- Two fresh DOSBox-X sessions produced byte-identical complete `BOMB.OUT` captures: 776 DOS-CRLF bytes, SHA-256 `6f1c6749a6ec50a6a218ba2b38464bdbac99653e84e48f50db4dde53eb661375`. Retained output: [`2026-12-10-e2-08-bomb-tick-cell-events.out`](2026-12-10-e2-08-bomb-tick-cell-events.out).
- The BombTick direct Pascal/production comparison matched six routes and 138/138 existing state fields, plus one ordered fuse-4 redraw (5/5 event fields; 143/143 fields total). The same focused run passed the BombTouch comparison and runtime compatibility suite.
- Production WASM capture: 304,238 bytes, SHA-256 `1ecb52f76a80a57d1ef50946d9c21c49609d8fc292fd1b376b8b8f93476da83f`.

## Scope and interventions

`BOMBPRB.PAS` initializes the bomb, board, stats, fuse, and deterministic sound state, assigns a capture-only `VideoWriteText` callback, then calls the original `ElementDefs[E_BOMB].TickProc`. The callback records the single target coordinate `(9,9)` and suppresses physical output. Production invokes the shared `zoo_e_bomb_tick`, `zoo_board_draw_tile`, and `test_video_write` code and asserts exactly one event. No gameplay implementation, RNG, timer, allocator outcome, pointer value, physical audio device, or host framebuffer is substituted.

This verifies `E2-08-DRAW-ELEMENTS-0562` for the fuse-4 decrement route only. It adds no checklist acceptance case, integrated replay fixture, clean-suite credit, or blocker-closure credit. E2-08 AC002 remains partial and AC005 remains pending.
