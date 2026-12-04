# E2-09 supplemental: missing external .HLP edit/save workflow

## Result

The original compiled-Pascal EditorEditHelpFile missing-file route and the shared LibZoo route now agree on the observable result. Two fresh Turbo Pascal/DOSBox-X sessions repeated the same captures. MISSING.HLP exists after the route but contains zero bytes. The production comparator matched that empty byte stream and verified the captured Pascal diagnostic.

The direct diagnostic records IOResult 0 after the route, a successful reopen of the resulting file, length 0, two edit-key checkpoints, Rewrite IOResult 103, and no WriteLn result because the save routine exits before writing. The checkpoints show the inserted X (byte 88) followed by Escape (byte 27), with X still in the line buffer. The 50-byte diagnostic capture is pinned in EDHLMDG.OUT; EDHLMIS.OUT is the expected empty output file.

The focused production runtime suite passed once on its own and once inside the focused Pascal verifier. The x64 Windows build passed all 3 CTest checks. Android assembleDebug passed for arm64-v8a and x86_64. These platform builds are non-regression checks only; they add no device, integrated replay, clean-suite, acceptance-case, or blocker-closure credit.

The frozen acceptance inventory remains 54 cases. E2-09-AC001, AC002, AC004, and AC005 remain partial. E2-06 remains open because this one error sequence does not establish every Pascal file-error or allocator history.

## Source-derived expectations (S)

EDITOR.PAS::EditorEditHelpFile selects external help when ResourceDataHeader.EntryCount is negative, asks for a base name, opens the corresponding .HLP through TextWindowOpenFile, edits the resulting text window, and attempts to save it. TXTWIND.PAS::TextWindowOpenFile handles the failed Reset path and closes the unopened text file; the observable IOResult left for the later save path is 103. TXTWIND.PAS::TextWindowSaveFile calls Rewrite and checks IOResult before writing each line. The pending 103 is therefore observed after Rewrite and causes an early return before WriteLn. A subsequent IOResult call clears the one-shot error.

These source-derived expectations explain the behavior; the direct compiled-Pascal route below verifies the resulting bytes and diagnostic. This result does not generalize to unrelated IOResult call sites.

## Direct compiled-Pascal probe (D)

EDTBRCH.PAS::CaptureEditorHelpFileMissingWorkflow removes the test file, selects external-file loading, supplies MISSING, Enter, X, and Escape through the established deterministic input boundary, then calls the original EditorEditHelpFile. It captures the resulting file and diagnostic. Two fresh compiled-Pascal/DOSBox-X sessions produced byte-identical output: EDHLMIS.OUT is empty (SHA-256 E3B0C44298FC1C149AFBF4C8996FB92427AE41E4649B934CA495991B7852B855); EDHLMDG.OUT is 50 bytes (SHA-256 308814DB8BEA7C6622051381E00A7B30367F267EDA021A209B4706B70BC22B61).

Reference gameplay source remains untouched. The verifier instruments only a fresh staging copy of TXTWIND.PAS: it stores the value from the existing IOResult call before taking the same early-exit branch, preserving the call count and order. The probe separately supplies deterministic keys, suppresses screen output, and records the state at existing test boundaries. These interventions are not applied to the preserved source or production engine.

## Direct differential and production regression (DP/P)

compare-editor-help-file.js compares the zero-byte Pascal output to the shared LibZoo route and checks the direct diagnostic against its pinned expected values. The production runtime assertions verify that the missing open leaves IOResult 103, the error is consumed once, the edit window remains usable, the route performs one expected read open and one write open for MISSING.HLP with the expected modes, Rewrite creates or truncates the file, no line bytes are emitted, and save returns with IOResult cleared.

The final focused run completed one direct comparison and two direct Pascal sessions with no unexplained mismatch. Runtime compatibility passed 2/2 runs at this final code state. An earlier runtime harness attempt modeled the missing path as a successful zero-length memory handle; the fixture was corrected to use a failed-open handle before the passing final runs. That was a test-harness setup error, not a production differential.

## Commands and toolchain

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorStatTextBranchesOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
powershell -NoProfile -ExecutionPolicy Bypass -File windows/build.ps1
.\gradlew.bat assembleDebug
```

Toolchain: Borland Turbo Pascal 5.5 (TPC SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909); DOSBox-X 2022.09.0 (SHA-256 B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6); Node v22.19.0; Python 3.13.7; Android Gradle 8.11.1; Android NDK 27.2.12479018 / Clang 18.0.3; Visual Studio 2022 MSBuild 17.14.19 / MSVC 19.44.35215. Proprietary compiler and emulator binaries remain external and are not redistributed.

## Remaining limits

This focused route does not verify empty or cancelled names, other filename edge cases, permission-denied or other DOS file errors, packaged help resources, failed writes, multiline help, all edit keys, or the full EditorLoop dispatcher. It does not establish general IOResult behavior across Pascal file operations. No Engine 2.0 acceptance ID changed, no integrated replay fixture was completed, and neither a clean suite nor an E2 blocker was closed.

## Checkpoint provenance

- Implementation and direct probe local commit: 3c20f2041dfa3accd00dec0a6231f08f833201f6; tree c537a342d46e87676287ef0f0cbb986195c8c859; parent 0062c4f85b56048a053c1cf0b922bb4550e8e77d.
- Connected GitHub integration mapping on the new public repository: https://github.com/kerryhigh/zzt-port/commit/426cff890e0e9d1fdfcd6fd42d80a3e19eaa73c7; the published tree matches the local tree, and its parent is the prior mapped main checkpoint 34d16255185534575f5ff4297493afe6cefb9481.
