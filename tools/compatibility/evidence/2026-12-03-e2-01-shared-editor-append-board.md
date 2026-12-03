# E2-01 shared `EditorAppendBoard` mutation

## Source behavior and production correction

The untouched reconstructed routine is `EditorAppendBoard` at `third_party/reconstruction-of-zzt/SRC/EDITOR.PAS:51-67`. It closes the currently active board, increments the board count and current-board index, sets the new board's saved length to zero, calls `BoardCreate`, prompts until the title is nonempty, then returns with the new board active. It does **not** close and reopen the newly-created board.

`zoo_editor_append_board` now follows that source order. The previous helper serialized and reopened the new board immediately, an extra operation that changed its observable in-memory saved length and allocator history. It now closes the prior board once, creates and names the new active board, and leaves serialization to the later board-close/save path. Android JNI still adapts the prompt title and requests a redraw; shared board mutation stays in LibZoo.

## Direct Pascal and differential verification

- `tools/pascal-compat/EDAPPEND.PAS` calls the original `EditorLoop`; the staged copy takes its real automatic-append branch and invokes the private original `EditorAppendBoard` routine.
- Oracle intervention is limited to replacing the title input call with `Board.Name := 'NEW'`, exiting `EditorLoop` immediately after `EditorAppendBoard` returns, installing a no-op `VideoWriteText`, clearing the fixture's world-board arrays to model zero-initialized program state, allocating `IoTmpBuf`, setting `RandSeed := 0`, and generating the transition table. No reference gameplay statements are changed.
- Turbo Pascal 5.5 compiled the staged source and DOSBox-X ran it in separate sessions. The recorded output is pinned at [`EDAPPEND.OUT`](../../pascal-compat/oracle-outputs/EDAPPEND.OUT); SHA-256 of the captured DOS output: `18ffb7c9fc73bc827f9249580d38f4437d07d68b0033f16e459346341aa081db`.
- Direct Pascal versus the compiled production `zoo_editor_append_board` matched **28/28** captured fields: appended ID, count/current board, zero saved length, clean board descriptor in this startup fixture, title bytes, stat count/player position, center and border tile attributes, board-info defaults, and board-edge element.
- The 28-field mutation comparator uses a deterministic successful `zoo_board_close` stub. A separate direct differential now covers the actual save route below; the production-only validation tests still do not characterize allocation-failure behavior.
- The production runtime compatibility suite passed (exit 0); its focused append assertions cover CP437 title assignment, board-count and title validation, initial close-error propagation, no extra close/open, and `BoardCreate` defaults.
- Android `:app:assembleDebug` passed (exit 0) for `arm64-v8a` and `x86_64` after the shared API change. No emulator/device smoke was run.

## Controlled allocator-history probe

`tools/pascal-compat/EDAPHIST.PAS` sets up a second 17-byte board-data block, marks the world as a save, then calls the real `EditorLoop`. The staged EditorLoop enters its original `WorldUnload`/`WorldCreate` path and automatically appends the new board. The probe captures the resulting descriptor state, then calls the original `BoardClose`. Three fresh DOSBox-X sessions produced byte-identical pinned output. After append, the freed slot remained non-null with length zero and did not alias the board-0 descriptor in this controlled allocation history. The later `BoardClose` generated a 319-byte board buffer whose complete bytes matched a clean-slot `EditorAppendBoard` control (`EDAPCLOS.OUT`) byte for byte.

The oracle captures are [`EDAPHIST.OUT`](../../pascal-compat/oracle-outputs/EDAPHIST.OUT) (SHA-256 `E2B9B0A1F62D0555C4DDDB422CF50C842089D11A0BD333C32A9C4667D4D014EA`) and [`EDAPCLOS.OUT`](../../pascal-compat/oracle-outputs/EDAPCLOS.OUT) (SHA-256 `01C47DDE85385150D156CFEEFF4EAD643D13931DB3777210874BE20DB7558BF4`). `compare-editor-append-history.js` verifies all three history captures, validates the declared serialized length, and compares the full record against the clean Pascal control. This allocator-history subprobe is D-only and does not characterize production stale-slot allocation behavior.

## Full append-to-save differential

`EDAPPEND.PAS` now captures `WorldSave('EDAPPSAV', '.ZZT')` after the original `EditorLoop` append path. The unmodified Pascal `WorldSave` executes `BoardClose`, writes the complete world, then calls `BoardOpen`. Its direct output is pinned as [`EDAPPSAV.ZZT`](../../pascal-compat/oracle-outputs/EDAPPSAV.ZZT), SHA-256 `7583AED4B8E35C33F8B9AD84525D8BE7F3267366D51C6B4ED33E5C021FC1028F` (1,154 bytes).

The production serializer harness invokes the shared `zoo_editor_append_board`, real `zoo_world_save`, `zoo_board_close`, `zoo_board_open`, and `zoo_io_world_write` implementations, with no close/save stubs on this route. The regenerated direct Pascal output matched the pinned oracle, then production matched every byte of that output: **1,154/1,154 bytes**, zero differences. The focused EditorAppendOnly command also passed its runtime suite and the existing 28-field direct differential. This verifies one zero-initialized startup route and one generated world; it does not establish general `.ZZT` serialization coverage beyond the existing E2-02 evidence.

Reproduce with `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorAppendOnly -DosboxExecutable C:\DOSBox-X\dosbox-x.exe`; the run passed with exit code 0. It runs the Pascal probe, the production runtime suite, allocator-history checks, the 28-field mutation differential, and the serializer compatibility suite including this full-file comparison. Tool versions are recorded below and in `latest_verification.json`.

## Remaining questions and credit

The tested history covers one freed-slot size and one controlled allocator order; pointer addresses and arbitrary freed-memory contents are excluded, and other allocator histories remain open. Empty-title prompt retry and production allocation-failure effects still need verification. The clean Pascal control proves only that this specific stale zero-length slot leaves the original 319-byte board buffer unchanged. The separate 1,154-byte save differential uses the zero-initialized append startup path, not that stale-slot history.

These probes add D/DP evidence to existing E2-01-AC003 work without changing the frozen acceptance inventory or closing the case, blocker, clean-suite gate, or an integrated fixture. Other editor mutations and complete `.HI` semantics remain outstanding.

Toolchain: Turbo Pascal 5.5 (`TPC.EXE`/`TURBO.TPL` supplied locally and excluded from publication), DOSBox-X 2026.10.01, Node.js 22.19.0, Android NDK 27.2.12479018, Gradle 8.11.1. The source remains identified by the hashes in [`reference_source_hashes.sha256`](../reference_source_hashes.sha256); the `EDITOR.PAS` SHA-256 is `12907752e967bf49d64a3436ed8e6f9054aaa1c5c97a54d0d4b1d37f4d4c16d1`.

The append/save verifier and pinned oracle were tested at local commit `be8b5bee0616c99520db3e1dec21db54ba1e7182` (tree `4f15c15f825c0e99a5c8619a00009f9120da2ec0`), published to [`kerryhigh/zzt-port`](https://github.com/kerryhigh/zzt-port/commit/62d0794f454e76aa88298e14152a5477ba44f49c) with the same tree. Earlier source and allocator-history checkpoints are preserved in that commit's ancestry; connector commits follow remote main parents.
