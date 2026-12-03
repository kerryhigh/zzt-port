# E2-01 shared `EditorAppendBoard` mutation

## Change

The reconstructed `EDITOR.PAS` `EditorAppendBoard` routine (`third_party/reconstruction-of-zzt/SRC/EDITOR.PAS:51-66`) closes the current board, increments `World.BoardCount`, switches `World.Info.CurrentBoard`, sets the new board length to zero, creates the default board, obtains a nonempty title through the prompt, and closes/opens the created board around that title. Android JNI previously contained the engine-side board count, board descriptor, creation, name assignment, and rollback rules.

LibZoo now implements the shared mutation in `zoo_editor_append_board`. Android JNI only collects the title bytes and requests a redraw. The shared API also resets LibZoo's per-board storage descriptor for the new board index, matching its in-memory representation. The title prompt and drawing remain frontend adapters.

## Verification

- Production runtime suite: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1`; exit code 0. Seven append-board cases passed: successful CP437 title and board initialization; maximum board-count refusal; empty and embedded-NUL title refusal; first `BoardClose` failure; second `BoardClose` failure with count/current-board restoration; and new-board `BoardOpen` failure with prior-board reopen.
- The harness compiles the actual production `zoo_editor_append_board`, `zoo_board_data_heap_reset`, and `zoo_board_create` code. `zoo_board_close` and `zoo_board_open` are deterministic stubs in this focused harness so their failure paths can be controlled; this does not verify their serializer/file semantics.
- Android debug build: `.\gradlew.bat --gradle-user-home build/gradle-home --no-daemon --offline :app:assembleDebug`; exit code 0. CMake built `arm64-v8a` and `x86_64`.
- Source-derived and production-only evidence only (**S/P**). No direct compiled-Pascal `EditorAppendBoard` session or D/DP comparison was run. Prompt retry behavior and full board close/open effects remain unverified.
- No new acceptance IDs, integrated fixture credit, clean-suite credit, or blocker closure. E2-01 AC003 remains partial.

Tested production source is local commit `bca42227db7c0f06acabd0ce641cccd67ab1dd8f`, tree `91f8deb0c831bc0044355ed387c27bf320bfdd31`. The checkpoint is published in [`kerryhigh/zzt-port`](https://github.com/kerryhigh/zzt-port/commit/374cd502aa033d0c78cce95bb9eaf8c7cb48d03b) with the same tree.
