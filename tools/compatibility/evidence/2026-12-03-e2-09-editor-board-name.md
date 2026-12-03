# E2-09 EditorGetBoardName shared implementation — 2026-12-03

## Result

The Pascal `EditorGetBoardName` routine now has a shared engine API, `zoo_editor_get_board_name`, that preserves its title sentinel, active-board path, inactive-board record lookup, and source branch order. A direct Turbo Pascal 5.5 probe captured the title “None”, active `Board.Name`, and two inactive board names. The two fresh DOSBox-X runs repeated byte-identically; the normalized visible Pascal string fields matched shared LibZoo in **1/1 comparison and 26/26 fields**. The runtime compatibility suite passed, the Windows x64 build and CTest passed **3/3**, and Android `assembleDebug` passed for arm64-v8a and x86_64.

This verifies selected `EditorGetBoardName` branches only. E2-09-AC001 remains partial; the `.HLP` edit/save path, `EditorAskSaveChanged` state effects, remaining selector/dispatcher routes, and broader editor mutation coverage remain open. This focused work adds no clean-suite or E2-10 fixture credit and closes no acceptance case or blocker.

## Direct Pascal probe

- Untouched reference: `third_party/reconstruction-of-zzt/SRC/EDITOR.PAS`, SHA-256 `12907752e967bf49d64a3436ed8e6f9054aaa1c5c97a54d0d4b1d37f4d4c16d1`, as pinned in `tools/compatibility/reference_source_hashes.sha256`.
- Fixture: `tools/pascal-compat/EDGNAME.PAS`. It calls the original public function after `WorldCreate`; it does not edit the Pascal source or inject gameplay hooks. The controlled state has `BoardCount=2`, `CurrentBoard=1`, `Board.Name='ACTIVE'`, and two allocated 51-byte inactive-board records named `BOARD` and `SEVEN!!`.
- Three source routes are captured: board 0 with `titleScreenIsNone=true`; the current board; and inactive boards 0 and 2 with the sentinel disabled. Each output records the short-string length and visible bytes. Pascal short-string tail bytes are not compared because they are outside the value's defined content and can retain allocator/stack history.
- Command: `tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe' -EditorBoardNameOnly`.
- The runner compiled the fixture in a clean staged source copy, ran it in two fresh DOSBox-X sessions, confirmed identical output against the pinned `tools/pascal-compat/oracle-outputs/EDGNAME.OUT`, ran `tools/runtime-compat/verify.ps1`, and invoked `tools/pascal-compat/compare-editor-board-name.js`.
- Captured fields: `4 78 111 110 101 6 65 67 84 73 86 69 5 66 79 65 82 68 7 83 69 86 69 78 33 33`.
- Generated Pascal output: 78 bytes, SHA-256 `12D1C5F10C9B3FA86A82FA1C433DD3B2D6FA1C59A145D9CB873D06ACDCC3B577`. The pinned text file uses the repository's LF line ending.
- Toolchain: Borland Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0 SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node v22.19.0; Python 3.13.7.

## Shared production checks

- Implementation: `third_party/libzoo/src/libzoo/zoo_editor.c::zoo_editor_get_board_name`, declared in `third_party/libzoo/include/zoo_editor.h`.
- The runtime harness asserts exact length/content for the four deterministic names; byte-for-byte copying of both 51-byte inactive records; title/current/inactive route behavior; and the original current-board branch occurring before inactive-board range validation. The latter retains the Pascal route where a requested board ID equal to the current ID returns `Board.Name` even if that ID is outside the inactive-board range.
- Production-only safe API checks reject null state/output, an invalid inactive board ID, a null inactive record, and an inactive record shorter than 51 bytes. These guards are production safety behavior; malformed pointer cases are not passed to Pascal and are not counted as D/DP.
- Runtime harness: `tools/runtime-compat/editor_flood_fill.c::run_editor_get_board_name_checks`; comparator: `tools/pascal-compat/compare-editor-board-name.js`; runtime suite exit code: 0. The generated WASM harness was 41,756 bytes, SHA-256 `C16F77AD4D782EBAF565F467DA5295D1419F3AA172DC171BC4071BD3A53FC0FA`.
- Evidence classes: **D+S+DP+P**. The differential had zero unexplained differences among its 26 deterministic fields. The P-only guard checks and raw backing-record assertions remain separately classified.

## Platform build checks

- Windows command: `windows/build.ps1 -BuildDirectory 'build/windows-e2-09-editor-name'`; exit code 0. Visual Studio 2022 MSBuild 17.14.19, MSVC 19.44.35215. CTest passed 3/3: engine/I/O smoke, sharp-bilinear renderer, and PCM timing. Executable: `build/windows-e2-09-editor-name/Release/ZZT.exe`, 140,800 bytes, SHA-256 `A6DC51E7E084D35BE8E78E1DBC353A859A38EFE8A03F3ECCC3CE53DB41226CE5`.
- Android command: with `GRADLE_USER_HOME=build/gradle-home`, `gradlew.bat :app:assembleDebug --offline`; exit code 0. Gradle 8.11.1 and the configured Android NDK 27.2.12479018 built arm64-v8a and x86_64. APK: 1,087,406 bytes, SHA-256 `D0541EB213D4BE4E06AABF06FABD3F8273F09634429FD981FE3D2F908FA5BA50`. This is a build check, not a device test.

## Source and publication record

- Local implementation/test commit: `d7a814bae02b7f5639a5cda7e81dc62606b152b2`, tree `dae5fd80020666131838b3eca32e7651bcfe049b`.
- Published through the connected GitHub integration: [`0bb8988ed1f25aa0092c15b983ddfba79422b368`](https://github.com/kerryhigh/zzt-port/commit/0bb8988ed1f25aa0092c15b983ddfba79422b368), with the same tree and mapped parent. The integration read-back returned the published Pascal fixture and its matching blob ID.
