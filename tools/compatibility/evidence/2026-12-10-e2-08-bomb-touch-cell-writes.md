# E2-08 ElementBombTouch Cell Write

The direct compiled-Pascal `ElementBombTouch` probe now captures its `BoardDrawTile` write at `ELEMENTS.PAS:587` on the first activation route. The production callback captures the same video coordinate while invoking the actual shared Bomb touch and board draw routines.

The captured event is exactly one write: screen coordinate `(9,9)`, DOS attribute `$28`, CP437 character `$39` (`9`). The push and blocked routes do not enter the activation redraw branch and remain in the existing state comparison.

## Verification

- Direct reference: Borland Turbo Pascal 5.5 `TPC.EXE`, SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`, executed under DOSBox-X 2022.09.0, SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BombTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'` (exit code 0).
- Two fresh DOSBox-X sessions produced byte-identical `BOMB.OUT` captures: 748 DOS-CRLF bytes, SHA-256 `98321d1635dc634475da1d0789d39fac22b165749d6cdc0751aa05bae2c387af`. Retained output: [`2026-12-10-e2-08-bomb-touch-cell-events.out`](2026-12-10-e2-08-bomb-touch-cell-events.out).
- The direct Pascal/production comparison matched all three activation/push/blocked state routes (84/84 fields) and the activation redraw (one ordered write, 5/5 event fields; 89/89 fields total). The six-route BombTick differential also passed.
- The focused production runtime compatibility suite passed (exit code 0). Its WASM capture was 303,946 bytes, SHA-256 `19412561e7eef7400e7e8cb9d8090ac17c5d8631d84d6e0e9d337f6c26eb957a`.

## Scope and interventions

`BOMBPRB.PAS` sets up the original bomb state, assigns a capture-only `VideoWriteText` callback, and calls the untouched `ElementDefs[E_BOMB].TouchProc`. The callback records the single target coordinate `(9,9)` and suppresses physical output. Production invokes `zoo_e_bomb_touch`, `zoo_board_draw_tile`, and `test_video_write`; it checks that exactly one event occurred at the same coordinate. No Pascal gameplay semantics, RNG, timer, allocator result, pointer value, physical sound device, or host framebuffer is substituted.

This verifies `E2-08-DRAW-ELEMENTS-0587` for the activation route only. It adds no checklist acceptance case, integrated replay fixture, clean-suite credit, or blocker-closure credit. E2-08 AC002 remains partial and AC005 remains pending.
