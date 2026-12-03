# E2-09 `EditorAskSaveChanged` save gate and world-name assignment

## Result

The shared engine now exposes the editor's save decision and final world-name assignment. The original compiled Pascal `EditorAskSaveChanged` body matched the shared APIs across **5/5 controlled routes and 165/165 captured fields**. Two fresh DOSBox-X sessions produced byte-identical oracle output; the focused direct differential and the production runtime suite passed with zero unexplained mismatches.

This verifies the save gate and Pascal string assignment only. The probe substitutes a call-count/name-result stub for `GameWorldSave`, so it provides no `.ZZT` save-byte or file-I/O credit. E2-09-AC001 remains partial; no acceptance case, integrated fixture, clean suite, or blocker is closed.

## Direct compiled-Pascal probe (D)

- Untouched reconstructed source hashes: `EDITOR.PAS` `12907752e967bf49d64a3436ed8e6f9054aaa1c5c97a54d0d4b1d37f4d4c16d1`; `GAME.PAS` `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`; `GAMEVARS.PAS` `95f0f75261840f15297465e23a40f7c7df592292c810a53a4faa144ac318e1e0`.
- Probe: [`EDSAVE.PAS`](../../pascal-compat/EDSAVE.PAS), SHA-256 `848fc7af57f67946d79b4746e68de967e298331e6c644b082a923d42aac32e84`.
- Pinned output: [`EDSAVE.OUT`](../../pascal-compat/oracle-outputs/EDSAVE.OUT), 472 bytes, SHA-256 `446196a98a97cc53479ac59098f90d5e8b098f8da4720f945b266d0853ab3c63`.
- The five routes are: unmodified editor; modified editor with prompt declined; accepted prompt and a simulated save that changes the filename to `SAVED`; accepted prompt with Escape set to exercise the original guard; accepted prompt followed by simulated save cancellation. Output captures prompt/save call counts, `World.Info.Name` length and all 20 payload bytes, plus filename length and visible filename bytes.
- The staging copy injects `Q`, seeds the local `wasModified` flag, supplies deterministic prompt results, and exits immediately after the original nested `EditorAskSaveChanged` returns. It replaces `GameWorldSave` with a stub that counts calls and supplies successful-rename/cancel outcomes. The original `EDITOR.PAS` routine is unchanged; the untouched source hashes above are retained. The Escape-with-yes combination is injected at the prompt adapter to cover the source guard even though the standard Pascal yes/no prompt does not normally return that combination.
- Each fresh DOSBox-X session compiled the same staged probe with Turbo Pascal 5.5 and produced the pinned output byte-for-byte.

Command:

```powershell
.\tools\pascal-compat\verify.ps1 -EditorSaveChangedOnly -PascalToolchain 'build\pascal-compat-run\Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Node v22.19.0; Python 3.13.7.

## Source-derived mapping (S)

`EditorAskSaveChanged` first clears `InputKeyPressed`; it prompts only when the editor is dirty; it calls `GameWorldSave` only when the prompt returns true and the resulting key is not Escape; then it always assigns `World.Info.Name := LoadedGameFileName`. `LoadedGameFileName` is a Pascal `string[50]` and `World.Info.Name` is a Pascal `string[20]`. The shared assignment uses the existing Pascal-compatible short-string helper, preserving bytes after the new length as the original assignment does.

## Production differential (DP)

- Shared implementation: `zoo_editor_should_save_changed` and `zoo_editor_set_world_name` in `third_party/libzoo/src/libzoo/zoo_editor.c`.
- Comparator: [`compare-editor-save-changed.js`](../../pascal-compat/compare-editor-save-changed.js), SHA-256 `21c1220ed8c91e1cef3a875a7f9c09cef85391a0c687f281f61d33aababca6d8`.
- Direct comparison matched **5/5 routes and 165/165 fields**; exit code 0.

## Production-only regression (P)

The runtime suite also checks the complete eight-row save-decision truth table, null context, empty-name assignment, 50-byte-to-20-byte truncation, embedded NUL payload, retained bytes after the assigned prefix, invalid pointer/length rejection, and no mutation on rejected API inputs. These are production assertions; they do not add direct Pascal comparisons.

Verification commands and results:

- `tools/runtime-compat/verify.ps1`: exit 0.
- `tools/windows/build.ps1 -BuildDirectory build/windows-e2-09-save-changed`: exit 0; Windows CTest 3/3 passed. `ZZT.exe` is 140,800 bytes, SHA-256 `e774adeea3563c6dc2d11b478456975b57327b1f11c65bb7a119038ab647e450`.
- `GRADLE_USER_HOME=build/gradle-home .\gradlew.bat :app:assembleDebug --offline`: exit 0 for `arm64-v8a` and `x86_64` (Gradle 8.11.1, NDK 27.2.12479018). APK is 825,838 bytes, SHA-256 `e6a3d21c994f9ec45434c7cf5b06887d1e4973c294f188e75c1370b1383e761b`. Android SDK XML and metrics-settings warnings were non-fatal; no device test was run.

## Scope and remaining work

The implementation and focused evidence are committed locally at source revision `deb7ee66e0aad3ece3f6e4e0bd2558ee49052fed` (tree `331790b59cbb5961b36a5361a204c2ed23f2ddaa`). This is not a full clean-suite or E2-10 replay run. Actual `GameWorldSave` serialization, save errors, `.HLP` editing, other editor mutations, and remaining dispatcher routes still require verification. No acceptance ID or frozen denominator changed.
