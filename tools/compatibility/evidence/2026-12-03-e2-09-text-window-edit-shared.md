# E2-09 shared TextWindowEdit state machine

## Result

The shared LibZoo text-window editor now executes the deterministic Scroll edit route used by the original Pascal `EditorLoop`. Two fresh Turbo Pascal 5.5/DOSBox-X sessions repeated the pinned `EDTEXT.OUT`; the new production path matched the resulting text length and four bytes (**5/5 fields**). The production runtime suite passed. Windows Release x64 built and its CTest suite passed **3/3**; Android `assembleDebug` built for `arm64-v8a` and `x86_64`.

This verifies one key tape and one serialized Scroll result. E2-09-AC002 and AC004 remain partial. No acceptance case, integrated fixture, clean-suite credit, or blocker closure is added.

## Shared implementation

- `third_party/libzoo/src/libzoo/zoo_window.c::zoo_window_edit_begin` and `zoo_window_edit_key` implement a platform-independent edit state using normalized DOS key byte values. The frontend remains responsible for translating physical keys.
- The state machine follows `TXTWIND.PAS::TextWindowEdit` for cursor movement, page movement, insert/overwrite, backspace, delete, Enter splitting, Ctrl-Y line deletion, and Escape's removal of a final empty line. It keeps the Pascal one-based character position and the 1,024-line limit.
- Pascal-backed line records retain their 51-byte length-prefixed shape. Editing synchronizes the length and written bytes while leaving the old string tail intact; inserted lines allocate a new record, deleted lines release the corresponding record, and window cleanup disposes remaining records.

## Direct compiled-Pascal evidence (D)

- The untouched `EDITOR.PAS`, `TXTWIND.PAS`, `INPUT.PAS`, and `ELEMENTS.PAS` hashes are listed in `tools/compatibility/reference_source_hashes.sha256`; the relevant hashes are also recorded in `tools/compatibility/latest_verification.json`.
- `tools/pascal-compat/EDTEXT.PAS` invokes the original `EditorLoop -> EditorEditStat -> EditorEditStatText -> EditorOpenEditTextWindow -> TextWindowEdit` path. Its deterministic tape is Enter, Ctrl-Y, `X`, Enter, `Y`, Escape on an initial `OLD` Scroll line.
- Two fresh sessions produced the same 15-byte `EDTEXT.OUT`, SHA-256 `84ef23c40b8d3dacda23ca3ac6d842794ea9908fd4df34cb095b9b239715a439`, containing `4 88 13 89 13`.
- Only the staged input tape, controlled Scroll state, and output capture are instrumented. Pascal gameplay and editor routines are unchanged.

## Source-derived mapping (S)

The implementation follows the Pascal branch order and its one-based `charPos` calculations. The original routine trims only a final empty line after Escape; Escape does not cancel the edit. A single final-output trace does not prove the remaining cursor and edit branches, maximum-line boundary, malformed-state handling, or allocation-failure behavior.

## Production differential (DP) and regression (P)

- `tools/pascal-compat/compare-editor-stat-text.js` runs the key tape through shared `zoo_window_edit_begin`/`zoo_window_edit_key`, serializes the resulting lines through `zoo_editor_update_stat_text`, and compares length plus all four bytes against the direct Pascal output: **5/5 matched**, zero unexplained mismatches.
- `tools/runtime-compat/editor_flood_fill.c::run_text_window_edit_checks` and `tools/runtime-compat/editor-flood-fill-smoke.js` assert the same bytes, two created Pascal line records, two record releases, and a closed window with zero lines. The allocator counters are controlled production-harness observations, not a direct Pascal allocator differential; numeric host pointer equality and allocator reuse are not claimed.
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1` exited 0. `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorStatTextOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'` exited 0.

## Platform build checks

- Windows: CMake 3.31.6, Visual Studio 2022, MSBuild 17.14.19, and MSVC 19.44.35215. Configure and Release x64 build exited 0; CTest exited 0 with 3/3 checks passed. The generated `ZZT.exe` is 142,848 bytes (SHA-256 `a54e07458b0681efd5f66f3b5265713ea9d2143b322594eaf75a3e2c8db645b5`).
- Android: Gradle 8.11.1 and NDK 27.2.12479018 / Clang 18.0.3. With `GRADLE_USER_HOME` pointed at the ignored workspace cache, `:app:assembleDebug` exited 0 and produced both listed ABIs. The APK is a build artifact only; no device or emulator run is claimed.
- Node v22.19.0 and Python 3.13.7. The proprietary Turbo Pascal 5.5 and DOSBox-X 2022.09.0 executables are external verification dependencies and are not redistributed.

## Known limits

Direct Pascal comparison currently covers only the single Scroll key tape above. Cursor and page navigation, left/right wrap, insert toggle and overwrite, backspace, Delete, multiple Ctrl-Y cases, empty-window Escape, 1,024 lines, maximum text length, CP437 edge bytes, and allocation failures still need verification through the existing finite E2-09 acceptance cases. The Android and Windows physical-key/editor adapters are outside Engine 2.0 scope. This is not evidence of complete editor compatibility.

The implementation checkpoint is local commit `200feb6f5dc26b0f81ec1fa398cf81efc48e12f9`, tree `1a92ade37ada0e9089144e8c77bec7b90bfba5a4`, parent `3b31584674058a7931d05bb6c1220c86110585b0`. The connected GitHub integration published mapped commit [`c9d3c04628d3c88a4d0162d532b0d6b9f35684ff`](https://github.com/kerryhigh/zzt-port/commit/c9d3c04628d3c88a4d0162d532b0d6b9f35684ff), with the same tree and remote parent `4a4556c941f6bcc1a490552cf7e1053c98af1078`; the `main` branch, parent, and tree were verified after publication.
