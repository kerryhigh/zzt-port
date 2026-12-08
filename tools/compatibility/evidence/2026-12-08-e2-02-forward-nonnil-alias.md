# E2-02-AC009: controlled nonnil forward alias in `.BRD`

**Status: complete for this case; E2-02 remains partial.** Direct compiled-Pascal verification found that `BoardOpen` preserves a forward `DataLen=-2` alias when stat 2 still owns a live, zero-length allocation and its serialized pointer word is nonnil. The previous production load kept stat 1 nil while DOS returned the same live pointer for stats 1 and 2.

## Reference and direct Pascal evidence (D)

The untouched reconstructed reference source is pinned by `tools/compatibility/reference_source_hashes.sha256`: `GAME.PAS` SHA-256 `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596` and `GAMEVARS.PAS` SHA-256 `95f0f75261840f15297465e23a40f7c7df592292c810a53a4faa144ac318e1e0`. The probe compiles the reconstructed engine with Borland Turbo Pascal 5.5 and runs it under DOSBox-X 2022.09.0. The reference gameplay routines are not patched.

[`FWDNNIL.PAS`](../../pascal-compat/FWDNNIL.PAS) creates three object stats, allocates one byte for stat 2 with original `GetMem`, leaves its `DataLen` at zero, and calls original `BoardClose`. It patches only stat 1's serialized `DataLen` to `-2`, writes the `.BRD`, then invokes original `BoardOpen` while the controlled allocation is live. The probe asserts that stats 1 and 2 both have `DataLen=0` and point to that allocation. It suppresses only `VideoWriteText` and creates the minimal initialized board required by the routine.

Two fresh Turbo Pascal sessions produced the same 432-byte normalized board and 36-byte state output. The four-byte DOS pointer word is set to zero only in the pinned board used for byte comparison; both raw captures independently require it to be nonzero. The normalized [`FWDNNIL.BRD`](../../pascal-compat/oracle-outputs/FWDNNIL.BRD) SHA-256 is `b6b7439214501c4ac6af790b2cfa8e454141c5a6d84a6120a1e42d9589faa465`; [`FWDNNIL.OUT`](../../pascal-compat/oracle-outputs/FWDNNIL.OUT) SHA-256 is `7fbfd2bf93e646505f5deeec61e0807668f9c2dea453bba43b51056356c5792f`. The output is `loaded 0 3 10 10 0 11 10 0 1 1 1 1`. Numeric DOS pointer equality is neither stored as a production address nor required.

## Shared-engine differential and guards (DP + P)

The first production differential found the material mismatch: BoardOpen field 7 was Pascal nonnil (`1`) versus production nil (`0`). Production now records forward aliases during the stat pass and, after the target record has been loaded, remaps the alias only when the target has a nonnil, zero-length opaque identity. It resolves chains in reverse stat order. A nonnil preexisting target unrelated to the serialized pointer remains rejected by the existing guard. `.BRD` editor import follows the same controlled rule.

[`compare-forward-nonnil-alias.js`](../../pascal-compat/compare-forward-nonnil-alias.js) checks the pinned normalized fixture/output, then compares production `zoo_board_open` and `zoo_editor_brd_import_record` for both Pascal captures. BoardOpen matches 18/18 defined fields per capture; editor import matches 17/17 fields per capture. The DOS word is never treated as a host pointer or dereferenced. The complete serializer suite passes, including the existing forward-target, heap-cleared/unknown history, and out-of-range rejection guards.

Focused command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -ForwardNonNullAliasOnly -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Result: exit code 0. Two fresh Pascal sessions and two production comparator executions passed, including both BoardOpen and editor-import comparisons.

## Reused-stage regression

The complete reused-stage runner passed on local implementation commit `41d1afed344bc18a43d9c5fe084ab2f11b729c17`, tree `fe361f06474a5052b5aaf2f5cb243c800ae0e19c`; the connected GitHub integration published the same tree as [`5bc0e12cf50e8925566a7731be00cd3d6280e1ca`](https://github.com/kerryhigh/zzt-port/commit/5bc0e12cf50e8925566a7731be00cd3d6280e1ca). The runner passed 190 Turbo Pascal 5.5 sessions (78 standard probes plus 112 standalone/fixture sessions), 94/94 configured direct differential routes, and 96/96 actual comparator executions. Both FWDNNIL captures were compared. The ten existing E2-10 fixtures passed: 238 checkpoints, 824,821 state fields, 169 logical cycles, and 587,560 per-cycle state fields. There were zero unexplained comparable mismatches. The existing staging directory was reused, so this does not satisfy E2-11's clean-staging release gate.

Full runner command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

## Platform integration checks

- Windows: `powershell -NoProfile -ExecutionPolicy Bypass -File windows/build.ps1 -BuildDirectory build/windows-e2-02-forward-nonnil`; Release x64 build passed and CTest passed 3/3. The generated `ZZT.exe` was 147,456 bytes (SHA-256 `f999afc9a77e377ce026c3ab878e750273c270f26f00c6a42d2e719ed15fa718`).
- Android: `$env:GRADLE_USER_HOME='build/gradle-user-home'; .\gradlew.bat --offline :app:assembleDebug :app:assembleAndroidTest`; both targets passed for arm64-v8a and x86_64. The debug APK was 1,124,046 bytes (SHA-256 `a6965fcb432b0e5c60a3edae86f516fdeb211b6ceeba3fc6ba2a69ab4508713d`); the Android-test APK was 67,144 bytes (SHA-256 `68e04cc2f2c2883442c141c7310f18f21c5fba4dd2a95977b2912cb8ed743ffa`). No Android device or emulator smoke was run.

These are shared-engine integration/build checks, not a claim that Engine 2.0 is complete. The larger `.ZZT`/`.SAV`/`.BRD`/`.HI` edge matrix, other pointer/allocation histories, and E2-11 fresh-staging verification remain open.
