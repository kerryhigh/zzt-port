# E2-02: negative DataLen alias to an empty script

**Result:** a source-produced board with a backward alias to a nil, zero-length script and a second alias to the first loads in the original Pascal engine. The shared engine previously returned `ZOO_ERROR_INVAL (-2)` for that board; it now matches the original on **16/16 normalized fields**. This is supplemental D/DP evidence for the existing E2-02 serialization cases, not acceptance-case or blocker closure.

## Direct Pascal evidence

`ZNEGZERO.PAS` calls the original `WorldCreate`, adds three stats with nil, zero-length `Data`, and calls the original `BoardClose`. The fixture changes only the serialized `DataLen` words for stats 2 and 3 to `-1` and `-2`, writes the resulting board record, and calls the original `BoardOpen`. Video writes are suppressed, the board information and player stat are seeded, and the stat template is initialized to zero. No reference gameplay or serialization routine is changed.

The resulting stat records have DataLen values `0, 0, -1, -2`; all four serialized `Data` pointers are nil. Two fresh Turbo Pascal sessions produced identical captures and identical 432-byte board files. The original `BoardOpen` completed with three stats at `(10,10)`, `(11,10)`, and `(12,10)`; all three script lengths were zero and all pointers were nil and equal. The output file has 46 DOS bytes. No numeric host-pointer comparison is used.

- Board fixture: [`ZNEGZERO.BRD`](../../pascal-compat/oracle-outputs/ZNEGZERO.BRD), SHA-256 `bb6e2cd2a0816513de8496710e989186804e8efab966ce947912236b2a513181`.
- Pascal output: [`ZNEGZERO.OUT`](../../pascal-compat/oracle-outputs/ZNEGZERO.OUT), SHA-256 `8378176519a6a25a5917d1de7bece3fcff49e5bcb05252837d514d458c771c84`; Git preserves its CRLF bytes.
- Reconstructed `GAME.PAS` SHA-256: `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`.

## Production differential and regressions

Before the fix, the real shared `zoo_board_open` rejected the Pascal board with error `-2`. The fix permits an earlier zero-length source while retaining the existing checks for unsupported references and positive-length data without storage. After the fix, the original capture and production BoardOpen match **16/16 fields**, including three lengths, pointer nullness and alias relationships, positions, board ID, and stat count. The full board is supplied to the actual shared BoardOpen, not a replacement parser model.

The focused verifier compiles the untouched reference engine, compares two fresh Pascal sessions against each other and the pinned files, runs the serializer suite, and compares the real shared engine to Pascal. The pinned comparison is also part of the serializer verifier and the new Pascal probe is registered in the full Pascal suite. The existing Pascal zero-length BoardClose/BoardOpen/AddStat/BoardChange regression matched **35/35 fields**. The runtime compatibility and serializer suites exited 0. Android debug and test APK builds passed offline for arm64-v8a and x86_64; the Windows Release x64 build and **3/3 CTest checks** passed. These build results are not device tests.

Tested local checkpoint: `7ad930f906f48bb5ea95d69b95c626ae91ef87d1`, tree `24d1e00ad2837651a26b740b6be88f748192e801`; its matching published checkpoint is [`7b5271d51b4f6e0e6c89a133537f71226d91985d`](https://github.com/kerryhigh/zzt-port/commit/7b5271d51b4f6e0e6c89a133537f71226d91985d). The shared-engine fix is local commit `f6a2095c02fa7c2294514f63838f001b2b70626a`, published as [`7e8e07cb0f8643ff5c92cfe2903e6538c757c043`](https://github.com/kerryhigh/zzt-port/commit/7e8e07cb0f8643ff5c92cfe2903e6538c757c043). Serializer WebAssembly SHA-256: `4c9922763c02fec1c0f63e1f4cd3673ec66a3883a16c6d0747b67fd406f1e2ce`. Turbo Pascal 5.5 compiler SHA-256: `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; runtime SHA-256: `98d24b53817139cb83b7f4ed2723de103772af93a43c9e1e9d8d6d01298b6949`. DOSBox-X 2022.09.0 SHA-256: `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`; Node v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 / Clang 18.0.3. Proprietary compiler binaries are not distributed.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -NegativeZeroAliasOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

## Limits

The probe covers an earlier nil zero-length source and a two-link backward chain. A subsequent [non-nil zero-length source probe](2026-12-07-e2-02-negative-nonnull-alias.md) found and verified a fix for a related mismatch. Self/forward/out-of-range references and other memory/allocator histories remain unverified; their treatment must follow the existing nondeterminism contract. This test does not exercise a complete world file operation or assert physical pointer values. The acceptance inventory remains unchanged, E2-02 and E2-06 remain open, and this focused run is not the E2-11 clean release gate.
