# E2-01 shared editor board-change route

## Source behavior and production correction

The reconstructed `EditorLoop` `'B'` command calls `BoardChange(i)` after board selection. Original `BoardChange` first restores the player tile at `Board.Stats[0]`, then calls `BoardClose` and `BoardOpen`, even when `i` is already the current board. `BoardOpen` falls back to the current board for a positive ID beyond `World.BoardCount`.

Android's `editorSwitchBoard` previously reimplemented close/open, skipped the player-tile restoration, returned early for the current board, and rejected every ID above the board count. It now calls shared `zoo_board_change`; the Android adapter only checks representability, forwards the selected ID, returns the engine error, and requests the ordered redraw on success.

## Verification

- New evidence classification: **S+P** for the Android adapter route. The expected order is read from reconstructed Pascal source (S); the runtime regression (P) compiles the extracted Android adapter and actual production `zoo_board_change`, while `BoardClose` and `BoardOpen` are controlled stubs that record state and model the documented positive out-of-range fallback.
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1` passed with exit code 0. The regression checks player glyph/color restoration before close, a normal switch, a same-board close/reopen, an ID above `BoardCount` passing through to the fallback, close/open error propagation, redraw suppression on errors, and rejection above `INT16_MAX`.
- Existing direct compiled-Pascal/production evidence for the shared `BoardChange` path is reused, not recounted: the two-board alias/save differential matched 2,740/2,740 fields and normalized saved bytes, and the six full board-edge transition routes matched 60/60 fields. These do not exercise Android's editor-selection UI. See [`E2-06 BoardChange`](2026-12-02-e2-06-board-change.md) and [`E2-03 board-edge transitions`](2026-11-26-e2-03-board-edge-full-transition-differential.md).
- Android `:app:assembleDebug` passed for `arm64-v8a` and `x86_64`. No emulator/device run or new direct compiled-Pascal `EditorLoop` B-selection probe was performed.

## Result

This removes the Android duplicate of an existing shared semantic operation and corrects three observable route differences. It adds no acceptance IDs, integrated-fixture credit, or blocker closure; E2-01-AC003 remains partial because other editor mutations and complete `.HI` semantics remain open.
