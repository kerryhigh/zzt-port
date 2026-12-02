# E2-06 zero-length stat removal and aliased script storage

**Evidence:** direct compiled Turbo Pascal 5.5 (**D**) and direct Pascal/production comparison (**DP**), supplemental to E2-06-AC001 through AC004. All four acceptance cases remain partial.

## Result

The new `BIND0RM.PAS` probe creates a zero-length stat and a one-byte stat whose script pointers alias, then exercises both removal orders. One route removes the zero-length stat before adding a replacement script. The other removes the positive-length stat, adds a replacement, removes the remaining zero-length stat, and adds a second replacement. The captures compare stat counts, `DataLen`, logical alias relationships, and script bytes; numeric host pointer values are not compared.

The initial production differential exposed a real mismatch: after positive-first removal, production reused the original zero-length block for the next script, while Pascal did not. Three of 43 fields differed, including the replacement alias and the surviving byte. The reconstructed `GAME.PAS::RemoveStat` places both the alias scan and `FreeMem` inside `if DataLen <> 0`; production `zoo_stat_remove` now keeps the free/release operation inside that same condition. Both removal orders then matched **43/43 fields**. Two fresh Pascal runs produced byte-identical captures, and the focused runtime suite passed (exit 0).

The focused `-BindRemoveOnly` regression also passed **78/78 fields**, and the existing `-BindTailOnly` matrix passed **49/49 allocation scenarios per trace and 294/294 fields** across two fresh Pascal captures. Windows Release x64 rebuilt successfully with CTest **3/3**; Android `assembleDebug` succeeded for `arm64-v8a` and `x86_64`. No Android device smoke was run. These are focused supplemental runs, not clean-suite or E2-10 integrated-fixture credit. E2-06 and AC001–AC004 remain open.

## Reproduction

    powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindZeroRemoveOnly -PascalToolchain 'build/pascal-compat-verification' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
    powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindRemoveOnly -PascalToolchain 'build/pascal-compat-verification' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
    powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindTailOnly -PascalToolchain 'build/pascal-compat-verification' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'

All three commands exited 0. Each focused runner compiled the shared runtime compatibility target and ran its direct Pascal comparison. The clean full verification suite was not rerun.

- Oracle source: untouched reconstructed `GAME.PAS`, SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`. The complete source hash manifest is `tools/compatibility/reference_source_hashes.sha256`.
- Probe interventions: `New(IoTmpBuf)`, `WorldCreate`, `BoardCreate`, explicit zero/one-byte stat setup, separate `Z` and `P` scenarios within each fresh process, logical pointer-equality observations, and `VideoWriteText := QuietWrite`. Original Pascal gameplay routines were not modified.
- Turbo Pascal 5.5 `TPC.EXE` SHA-256: `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- DOSBox-X executable SHA-256: `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Node.js `v22.19.0`; Python `3.13.7`; Clang `18.0.3`.
- Retained four-row direct Pascal capture: [`2026-12-02-e2-06-bind-zero-remove.out`](2026-12-02-e2-06-bind-zero-remove.out), 226 bytes, DOS CRLF, SHA-256 `BEB505EF86871B63DDD032BB4CA6D7336F6B08B1D8951E829DE9BEEEC17C32BF`; the two sessions' corresponding rows are identical.
- Production capture used by the final direct comparison: `build/runtime-compatibility/oop_movement.wasm`, 267,197 bytes, SHA-256 `EDCC5E90482B09245102117D45AF5EED96D783DB4BA56586AEB8FF680F05B3B5`.
- Windows executable: `build/windows-stage1/Release/ZZT.exe`, 140,288 bytes, SHA-256 `F70C57F721AD885F963769AC1FBF1885203230A49E7F8E12F5E496E45A9CA812`; MSBuild 17.14.19. The successful build emitted existing `int16_t` to `uint8_t` conversion warnings.
- Android debug APK: `app/build/outputs/apk/debug/app-debug.apk`, 816,558 bytes, SHA-256 `69C6DD6237353AC2A9DB46561C3B67325AA6201C411D48C95D5BF8DA06C8F2EF`; Gradle 8.11.1, NDK 27.2.12479018. Build emitted an existing unused `old_board` warning and environment SDK/metrics warnings; none prevented packaging.

