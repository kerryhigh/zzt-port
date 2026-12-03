# E2-01 shared editor mutation API

## Change

Editor mutation rules previously lived in Android JNI. The shared LibZoo zoo_editor_context and APIs now own tile preparation, normal and pattern placement, plotting, tile copy/paste, clipboard-pattern operations, text placement, stat parameter updates, and stat script replacement. Android JNI keeps platform argument conversion, validation, and redraw requests. The implementation preserves the Android implementation's existing behavior, including modified-state timing, stat defaults, shallow clipboard script aliasing, and clipboard lifetime.

The following editor mutations remain in the Android frontend and keep E2-01-AC003 partial: board clearing (editorClearBoard), board creation/append plus name assignment (editorAppendBoard), and board metadata assignment (editorUpdateBoardInfo). Editor drawing and UI remain frontend responsibilities.

## Verification

- Production-only runtime suite: powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1; exit code 0. This exercised production LibZoo through the extracted Android JNI adapter, including the existing editor-map and flood-fill checks.
- Android build: .\gradlew.bat --gradle-user-home build/gradle-home --no-daemon --offline :app:assembleDebug; exit code 0. CMake built arm64-v8a and x86_64. This is compile evidence only; no emulator/device run occurred.
- Direct differential: node tools/pascal-compat/compare-editor-placement.js build/pascal-compat-investigation/EDPLACE.OUT build/pascal-compat-investigation/EDSTAT.OUT build/runtime-compatibility/editor_flood_fill.wasm; exit code 0, 65/65 compared fields across six cases. The Pascal captures were reused, not recompiled in this checkpoint.
- Reused direct Pascal output hashes: EDPLACE.OUT SHA-256 0126DE2A3FD95B5A22073EC47DB15DAE3760350B67245B70F6A017D08ED3EF3F; EDSTAT.OUT SHA-256 A5C5E2525923E168BAB59EB19183E097D72C52C42B264169B141B6BFA12A9874.
- The corresponding Pascal fixture sources are unchanged: EDPLACE.PAS SHA-256 F0D836A9A148DB70BD38673628A9FF7688E1D842675F33E25EDDD009DE5C5713; EDSTAT.PAS SHA-256 70CD4E29E12F1A46E05FBB243F8D22057FC7E1A8865F4AA427CE1071906627F0.

The DP comparison runs the actual shared production editor API compiled into the WASM harness. Extracted JNI functions are thin production wrappers. Pascal draw/removal callbacks are not part of this comparison. This evidence adds no new acceptance case and closes no Engine 2.0 blocker. Android device behavior remains unverified.

The frozen source inventory now maps its existing EditorFloodFill, EditorPlaceTile, and EditorPrepareModifyTile rows to the shared routines and fixtures above. The EditorSetAndCopyTile row remains unresolved because EDSTAT sets up its Pascal stat copy directly instead of calling that editor routine.

The existing .HI load, ranking/insertion, and record-save paths already use shared LibZoo APIs with D/DP evidence listed in the inventory. This checkpoint reused those records and did not run a new Pascal high-score session; file-system and prompt adapters remain frontend work.

## Board-info mutation

The board name and board-info assignment path is now implemented by shared LibZoo API zoo_editor_update_board_info. Android JNI still receives the byte array and requests a redraw, while validation, Pascal short-string compare/assignment, metadata updates, and range behavior live in shared code. The runtime harness extracts the existing zoo_io_pstring_assign_pascal and zoo_io_pstring_matches_pascal functions from zoo_game_io.c, so this check executes their production implementations.

The new production-only runtime cases pass: a CP437 board name containing bytes 0x82 and 0xFF; maximum shot/neighbor values and both signed 16-bit time-limit endpoints; a same-name metadata update; refusal of a changed name containing NUL without partial writes; and invalid-value refusal without partial writes. The complete runtime compatibility command exited 0. The Android debug build also exited 0 for arm64-v8a and x86_64. The freshly built editor_flood_fill.wasm SHA-256 is 887D9A70B98FE9FC8868A1BFB9690BBC9FF8E6F7FBF3CEAF460C31027A6EEFCD.

This board-info check is S/P evidence only: it derives the expected behavior from reconstructed Editor.PAS and runs a production regression harness. It did not call the original Pascal EditorEditBoardInfo routine or produce a fresh D/DP comparison. The source inventory therefore marks that routine mapping partial. The earlier EDPLACE/EDSTAT captures remain reused D outputs with 65/65 DP fields matched; they are separate evidence. No new acceptance case or blocker closure is claimed.
