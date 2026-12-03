# E2-01 shared `EditorClearBoard` mutation

## Source behavior and production change

The reconstructed `EditorLoop` `'Z'` branch in `third_party/reconstruction-of-zzt/SRC/EDITOR.PAS:763-767` asks for confirmation, removes stats from `Board.StatCount` down to `1`, calls `BoardCreate`, then refreshes the editor display. A declined prompt only redraws the sidebar.

The stat-removal and fresh-board mutation now live in shared `zoo_editor_clear_board`. Android JNI keeps its editor-active guard and ordered redraw request, and no longer implements the board mutation itself. The helper deliberately leaves editor modified-state handling untouched, matching this Pascal branch and the prior Android operation.

## Verification

- Evidence classification: **S+P**. The expected operation order comes from reconstructed Pascal source (S); the new automated check is a production-only regression (P). There is no new direct compiled-Pascal run or differential (D/DP), and no acceptance case or blocker is closed.
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1` passed with exit code 0. Its focused editor harness calls the extracted Android `editorClearBoard` adapter, shared `zoo_editor_clear_board`, production `zoo_stat_remove`, and production `zoo_board_create`. It checks removal IDs `[3, 2, 1]`, the resulting `current_stat_tick`, reset board defaults, preserved world score, error reset, one redraw request, null-state rejection, and inactive-editor rejection.
- `./gradlew.bat --gradle-user-home build/gradle-home --no-daemon --offline :app:assembleDebug` passed. CMake built the shared engine for `arm64-v8a` and `x86_64`; this is compile evidence only, with no device or emulator run.
- The editor display is represented by a draw-call stub in this regression. Prompt confirmation/cancel flow and the full original `EditorLoop` route still need direct compiled-Pascal coverage; the broader E2-01-AC003 requirements, including remaining editor mutations and `.HI` semantics, remain open.

## Result

This closes one Android-specific copy of an existing editor mutation and adds a focused production regression. It preserves the existing acceptance inventory and remains partial work under E2-01-AC003.
