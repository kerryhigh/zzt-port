# E2-01 shared `EditorAppendBoard` mutation

## Source behavior and production correction

The untouched reconstructed routine is `EditorAppendBoard` at `third_party/reconstruction-of-zzt/SRC/EDITOR.PAS:51-67`. It closes the currently active board, increments the board count and current-board index, sets the new board's saved length to zero, calls `BoardCreate`, prompts until the title is nonempty, then returns with the new board active. It does **not** close and reopen the newly-created board.

`zoo_editor_append_board` now follows that source order. The previous helper serialized and reopened the new board immediately, an extra operation that changed its observable in-memory saved length and allocator history. It now closes the prior board once, creates and names the new active board, and leaves serialization to the later board-close/save path. Android JNI still adapts the prompt title and requests a redraw; shared board mutation stays in LibZoo.

## Direct Pascal and differential verification

- `tools/pascal-compat/EDAPPEND.PAS` calls the original `EditorLoop`; the staged copy takes its real automatic-append branch and invokes the private original `EditorAppendBoard` routine.
- Oracle intervention is limited to replacing the title input call with `Board.Name := 'NEW'`, exiting `EditorLoop` immediately after `EditorAppendBoard` returns, installing a no-op `VideoWriteText`, clearing the fixture's world-board arrays to model zero-initialized program state, allocating `IoTmpBuf`, setting `RandSeed := 0`, and generating the transition table. No reference gameplay statements are changed.
- Turbo Pascal 5.5 compiled the staged source and DOSBox-X ran it in separate sessions. The recorded output is pinned at [`EDAPPEND.OUT`](../../pascal-compat/oracle-outputs/EDAPPEND.OUT); SHA-256 of the captured DOS output: `18ffb7c9fc73bc827f9249580d38f4437d07d68b0033f16e459346341aa081db`.
- Direct Pascal versus the compiled production `zoo_editor_append_board` matched **28/28** captured fields: appended ID, count/current board, zero saved length, clean board descriptor in this startup fixture, title bytes, stat count/player position, center and border tile attributes, board-info defaults, and board-edge element.
- Production comparison caveat: the focused runtime harness compiles the production append helper, `zoo_board_data_heap_reset`, and `zoo_board_create`, but uses a deterministic successful `zoo_board_close` stub. `zoo_board_open` is no longer called by the operation. The comparison therefore verifies append ordering and created active-board fields, not production serialization bytes or failure/allocation effects of the actual close routine.
- The production runtime compatibility suite passed (exit 0); its focused append assertions cover CP437 title assignment, board-count and title validation, initial close-error propagation, no extra close/open, and `BoardCreate` defaults.
- Android `:app:assembleDebug` passed (exit 0) for `arm64-v8a` and `x86_64` after the shared API change. No emulator/device smoke was run.

## Remaining questions and credit

The fixture's initially-zero world slots do not exercise Pascal's untouched `World.BoardData[newBoard]` pointer if it contains stale data after a prior unload/load history. The shared API currently clears the corresponding descriptor; the effect of a stale board slot on subsequent close/save and the required defined model for any freed-pointer reuse need a separate controlled allocator-history probe. Prompt retry on an empty title and actual production close/save byte effects also remain open. These are not treated as matching evidence.

This adds D/DP evidence to existing E2-01-AC003 work without changing the frozen acceptance inventory or closing the case, blocker, clean-suite gate, or an integrated fixture. Other editor mutations and complete `.HI` semantics remain outstanding.

Toolchain: Turbo Pascal 5.5 (`TPC.EXE`/`TURBO.TPL` supplied locally and excluded from publication), DOSBox-X 2026.10.01, Node.js 22.19.0, Android NDK 27.2.12479018, Gradle 8.11.1. The source remains identified by the hashes in [`reference_source_hashes.sha256`](../reference_source_hashes.sha256); the `EDITOR.PAS` SHA-256 is `12907752e967bf49d64a3436ed8e6f9054aaa1c5c97a54d0d4b1d37f4d4c16d1`.

The tested implementation is local commit `6cc53ad39e142eedd449673fc8aad14a8f174ef5` (tree `b9ba90eba137c524d6ac17bb944babe7791c4ee1`), published to [`kerryhigh/zzt-port`](https://github.com/kerryhigh/zzt-port/commit/41e950ccae617d16969b7042ebe152b8c15377ff) with the same tree. The connector commit follows the remote main parent and preserves the source-tree checkpoint.
