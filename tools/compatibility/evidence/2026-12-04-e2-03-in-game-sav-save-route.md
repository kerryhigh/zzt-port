# E2-03 — `GameWorldSave` `.SAV` filename outcomes

Date: 2026-12-04  
Evidence class: **D + DP + P**  
Acceptance cases: E2-03-AC001 and E2-03-AC004 remain **partial**

## Direct compiled-Pascal routes

`EDSAVE.PAS` calls the original `GameWorldSave('Save game:', SavedGameFileName, '.SAV')` and `WorldSave` routines with three deterministic prompt outcomes:

| Prompt outcome | Captured state | File operation |
|---|---|---|
| Accepted filename `SAVED` | `ACCEPT SAVED ORIGINAL 1 1 1` | Creates the pinned 835-byte `SAVED.SAV` |
| Accepted empty filename | `EMPTY EMPTY ORIGINAL 1 1 0` | Does not create `EMPTY.SAV` |
| Escape from filename prompt | `ESCAPE CANCEL ORIGINAL 1 1 0` | Does not create `CANCEL.SAV` |

The three rows and the accepted `.SAV` bytes repeated identically in two fresh DOSBox-X sessions. The staged `SidebarPromptString` supplies only the deterministic prompt result; call counters and output capture are instrumentation. The original `GameWorldSave` and `WorldSave` bodies run unchanged. The reconstructed `GAME.PAS` SHA-256 remains `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`, as recorded in [`reference_source_hashes.sha256`](../reference_source_hashes.sha256).

- Pinned route output: [`EDSAVEPATHS.OUT`](../../pascal-compat/oracle-outputs/EDSAVEPATHS.OUT), SHA-256 `7F67A6D695E2832391ABF56BE12715ED0CD0CA68A9F06CCB5FEC5CD425637A15`.
- Accepted saved-game file: [`EDSAVESAV.SAV`](../../pascal-compat/oracle-outputs/EDSAVESAV.SAV), 835 bytes, SHA-256 `B4194580F240C7ADADDD4E69FD045D385A90D5A5F007B0FB7C413C78D5233192`.

## Production differential and defect fixed

`tools/runtime-compat/ui_save_callback.c` includes the production `zoo_ui.c`, `zoo_ui_input.c`, `zoo_ui_prompt.c`, and call-stack implementation. It calls `zoo_ui_save_world`, enters the actual `zoo_ui_popup_prompt_string` and `zoo_ui_prompt_string_cb` flow, feeds press/release events through `zoo_ui_input_key`, and advances the actual callback recorded on the call stack. The accepted route types `SAVED` then Enter; it opens `SAVED.SAV` for writing, calls the save boundary once, and closes once. The accepted-empty route sends eight Backspaces to clear the default `ORIGINAL` name, then Enter; Escape returns the original name with `accepted=false`. Both routes perform no file operation. The JavaScript comparator checks all three production outcomes against the pinned direct-Pascal route output.

The harness stubs video writes, saved-screen storage/restoration, and the file-open/save/close boundary. It does not run the full gameplay loop or front-end key dispatcher; those remain outside this supplemental prompt-path comparison. The accepted `.SAV` bytes are compared separately against the compiled-Pascal serializer output.

The regression first exposed a discrepancy: production treated an accepted empty name as `.SAV` and entered the serializer, while Pascal leaves the saved filename unchanged and does not call `WorldSave`. `zoo_ui_save_world_cb` now returns for an empty name, matching the original guard. The expanded actual-prompt runtime differential and the existing 835/835-byte accepted-save comparison pass.

## Verification and limits

- Direct Pascal command: `tools/pascal-compat/verify.ps1 -EditorSaveChangedOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe`; exit code 0, two fresh sessions.
- Shared runtime command: `tools/runtime-compat/verify.ps1`; exit code 0, including the Pascal/production save-prompt differential.
- Repeatability: the complete shared runtime suite passed **3/3** independent runs on the `3f726bfee03bc16d8e704db562a8d8f427e019ce` source tree; each run matched all **3/3** save-prompt outcomes. The serializer suite passed **1/1** run. One initial harness compile attempt exited 1 before test execution because `strcpy` lacked a declaration; the harness declaration was added, then all three full runtime runs passed. No compatibility comparison ran in the failed compile attempt.
- Toolchain: Borland Turbo Pascal 5.5 and DOSBox-X 2022.09.0 (external); Node.js v22.19.0; Python 3.13.7; Android NDK version read from `app/build.gradle`. No proprietary toolchain binary is included.
- The prompt result is controlled. This direct `GameWorldSave` probe does not enter through `ElementPlayerTick` or `GamePlayLoop`; title-screen restore, filesystem error routes, and the broader save/return transition matrix remain open.
- No acceptance ID, integrated replay fixture, E2-11 clean-suite credit, or blocker closure was added. E2-03-AC001 and AC004 remain partial.
