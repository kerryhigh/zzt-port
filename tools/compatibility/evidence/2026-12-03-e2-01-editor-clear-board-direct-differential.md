# E2-01 `EditorClearBoard` direct Pascal differential

## Scope and classification

- Existing frozen case: `E2-01-AC003`; no acceptance ID was added and the case remains **partial**.
- Evidence: **D+DP**, supplementing the existing source-derived and production-only evidence.
- The probe calls the original `EditorLoop` `'Z'` command, enters the actual `SidebarPromptYesNo` logic, and compares 40 named post-operation fields from compiled Pascal with the shared production `zoo_editor_clear_board` implementation.
- This does not verify every editor mutation, every confirmation/cancel route, or `.HI` behavior. It adds no integrated-fixture credit and closes no case or blocker.

## Reference integrity and permitted instrumentation

- Untouched reconstructed sources are under `third_party/reconstruction-of-zzt/SRC`; the verification script copies that source tree into a disposable `EDCLRCLEAN` stage before compiling. The reference sources are not edited in place.
- `EDITOR.PAS` SHA-256: `12907752e967bf49d64a3436ed8e6f9054aaa1c5c97a54d0d4b1d37f4d4c16d1`.
- `GAME.PAS` SHA-256: `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`.
- `tools/compatibility/reference_source_hashes.sha256` SHA-256: `e9fcbb6ad5557c63cb07d884091d0e76bba22e58f136aaa120f1bcd9e3266538`; it records the same two source hashes.
- The staging patch supplies one `Z` at the existing `EditorLoop` input update, one `Y` at the input-wait point inside the actual yes/no prompt, and exits after the original Z branch returns. Those deterministic keys are the only gameplay-input interventions.
- The probe replaces `VideoWriteText` with a no-op capture stub. It does not replace stat removal, `BoardCreate`, prompt decisions, or the editor mutation branch. The shared production side executes `zoo_editor_clear_board` and captures the same named state fields.

## Result

- Direct Turbo Pascal 5.5 compilation/execution: passed; one focused direct session.
- Oracle pin: `tools/pascal-compat/oracle-outputs/EDCLR.OUT`, SHA-256 `ecdbe9ae02ecedc4f7e79b89d9474d8db4214967a89883f92a4730317c2e54b0`.
- Direct output: `0 1 4321 0 0 30 12 1 4 31 0 0 0 0 0 0 22 14 255 0 0 0 0 0 0 0 0 0 11 101 201 45 12 102 202 46 13 103 203 47`.
- The comparator matched **40/40** defined fields, including world board/count/score, player stat and tile, cleared object tiles, board reset values, strings' lengths, and retained stale stat fields. Unexplained differences: **0**.
- Focused command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorClearBoardOnly -DosboxExecutable C:\DOSBox-X\dosbox-x.exe`; runtime suite and focused differential exited 0.
- Runtime harness: `tools/runtime-compat/verify.ps1`; direct comparison: `tools/pascal-compat/compare-editor-clear-board.js`; production capture: `tools/runtime-compat/editor_flood_fill.c`.

## Full clean runner context

- The latest full clean run passed on local source commit `f30d9f42f19d1143a218823ca8ec8f02dc7744f2`, tree `3bc27c51f658d10d0292fb5953a7ec29e0f22478`; the corresponding public checkpoint at test time was `7c2300583a8b666dc670267a292f839298427dee`, with the same tree.
- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'`.
- Result: **174/174** direct Turbo Pascal sessions (68 standard and 106 standalone/fixture), **83/83** pinned direct outputs, **89/89** configured Pascal-to-production comparisons, and all **10/10** frozen E2-10 integrated fixtures. The replay compared 238 checkpoints, 824,821 state fields, and 169 logical-cycle checkpoints / 587,560 cycle fields. Unexplained comparable mismatches: **0**; runner exit code: **0**.
- Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`), Node v22.19.0, Python 3.13.7. Proprietary compiler/emulator binaries are excluded from the repository.
- One earlier full-run attempt timed out at EDCLEAR because the shared staging copy already contained integrated-replay `GAME.PAS` instrumentation. The probe was changed to copy from the clean reference source tree into an isolated staging directory; the direct focused run and the subsequent full clean run then passed. No expected output or Pascal gameplay semantics were changed to resolve a differential.

