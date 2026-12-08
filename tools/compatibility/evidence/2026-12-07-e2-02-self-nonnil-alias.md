# E2-02-AC008: controlled non-nil self-reference in `.BRD`

**Status: complete for this case; E2-02 remains partial.** Direct compiled-Pascal verification found that original `BoardOpen` accepts stat 1 with `DataLen=-1` and a non-nil DOS pointer word when the pointer comes from a controlled live allocation. Before this change, the shared loader and `.BRD` editor parser rejected that record with `ZOO_ERROR_INVAL (-2)`.

## Direct Pascal capture (D)

[`SELNNIL.PAS`](../../pascal-compat/SELNNIL.PAS) creates one stat, obtains its data pointer with the original `GetMem`, and leaves `DataLen=0` while `BoardClose` serializes the stat. Because the zero-length script is not freed by `BoardClose`, the allocation remains live. The probe changes only the serialized `DataLen` word to `-1`, writes the `.BRD` fixture, then calls original `BoardOpen`. It asserts success, the signed length `-1`, a non-nil result, and pointer equality with the still-live allocation.

Two fresh Turbo Pascal 5.5 / DOSBox-X sessions produced the same normalized board and state. The normalized [`SELNNIL.BRD`](../../pascal-compat/oracle-outputs/SELNNIL.BRD) is 360 bytes with SHA-256 `625a3a265cc821302355c3cddbc9ae6c518d40462458d07711c3862b93e07c37`; [`SELNNIL.OUT`](../../pascal-compat/oracle-outputs/SELNNIL.OUT) is 25 bytes with SHA-256 `1320b1297683e6e0b2f6519460f90e197e596e5e5204b2b0d1f60f4612d8e838`. The four pointer bytes in the pinned `.BRD` are zeroed only for comparison; the comparator separately requires each unnormalized Pascal capture to contain a nonzero word. Numeric DOS pointer equality is not required.

## Shared-engine differential and guards (DP + P)

[`compare-self-nonnil-alias.js`](../../pascal-compat/compare-self-nonnil-alias.js) parses the real fixture through both production `zoo_board_open` and `zoo_editor_brd_import_record`. It compares the full signed length, stat coordinates, non-nilness, and opaque self-identity representation: 11/11 BoardOpen fields and 10/10 editor-import fields matched in each of two direct captures. The raw pointer word is retained in Pascal metadata and is never interpreted as a host address or dereferenced.

Production-only serializer guards now also verify that controlled non-nil self references load in both paths, while heap-cleared/unknown history, nonnil forward references, and out-of-range references remain rejected. Existing controlled nil-self, zero-length pointer, and forward-alias routes continue to pass.

Verification command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -SelfNonNullAliasOnly -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Result: passed. The focused route ran two fresh Pascal sessions, the serializer compatibility suite, and both production parser differentials. The broader E2-02 matrix remains open; this one direct differential adds AC008 only and does not close E2-02, E2-10, or E2-11.


## Reused-stage regression and platform integration

The full compatibility runner passed on the implementation tree recorded as local commit `900892b54788d91f6397f1bd15a19fe796f34c2f` (tree `e6a5d25ff653ae65bbc2299c302f632ed962b59d`). It completed 187 Turbo Pascal 5.5 sessions (77 standard probes and 110 standalone/fixture sessions), all 93 unique configured direct-differential routes, and all 94 actual comparator executions. The two `SELNNIL` captures each passed the production BoardOpen and editor-import comparison. The ten frozen E2-10 integrated fixtures completed with 238 checkpoints, 824,821 state fields, 169 logical cycles, and 587,560 per-cycle fields; there were zero unexplained comparable mismatches. The stage was reused, so this does not satisfy E2-11's fresh-staging release gate.

Full-run command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The log is `build/e2-02-self-nonnil-full-regression.log`, SHA-256 `40B94A36FCE57BA23480F7E53F2B306BC9011B85E72AF5C16097A031ED9D25C8`.

The Windows Release x64 build passed and CTest passed 3/3 (`win32_engine_io_and_80x25`, `sharp_bilinear_integer_and_fractional`, `win32_pcm_pascal_drum_timing`). Android `:app:assembleDebug` and `:app:assembleAndroidTest` both built offline. No Android device or emulator smoke was run. These platform builds verify shared-engine integration only; they do not establish frontend or device behavior. Toolchain versions and artifact hashes are recorded in [`latest_verification.json`](../latest_verification.json).

This verification completes E2-02-AC008 only. The frozen 57-case inventory now records 25 complete, 22 partial, 10 pending, and zero failing cases. Engine blockers closed remain 2/11; E2-02 remains partial, the integrated replay corpus remains the existing 10 fixtures, and the E2-11 clean verification gate remains pending.
