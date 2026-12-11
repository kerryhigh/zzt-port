# E2-03 direct Pascal integer-wrap helper differential

## Result

The current shared `Signum` and `Difference` helper mappings now match the reconstructed Pascal routines for all 13 selected cases. Two fresh Turbo Pascal 5.5/DOSBox-X runs produced byte-identical output (153 bytes; SHA-256 `bd96a66575a7ae9fd5c87e8c072aaaf11f6bf56c1c764998bd84a5bb184c94c1`), and one D/DP comparison matched 13/13 values. The shared runtime compatibility verifier passed after the change (exit 0).

The initial comparison found six genuine signed-width discrepancies in the C macros: `Signum(32767 - (-1))` was `+1` instead of Pascal's `-1`; the opposite wrapped subtraction also had the wrong sign; and four `Difference` endpoint cases returned 65,534 or 65,535 where Pascal returned 1 or 2. These were caused by C integer promotion skipping the 16-bit intermediate wrap. This mismatch is corrected in the shared header.

## Scope and implementation

- The direct probe imports the compiled reconstructed `Game` unit and calls its public `Game.Signum` and `Game.Difference` routines. The pinned source remains unchanged.
- The test matrix covers zero, positive and negative values, both signed endpoints, positive and negative wrapped subtraction for `Signum`, ordinary distance, both endpoint orders, two wrapped-distance directions, and equal operands.
- The production capture invokes the actual `zoo_signum` and `zoo_difference` macros from `third_party/libzoo/include/zoo.h` and retains their results as 32-bit values for comparison.
- The shared implementation now uses unsigned narrowing to model 16-bit modulo behavior, followed by an in-range signed conversion. `Difference` wraps its subtraction before the Pascal sign branch and wraps the selected result. This keeps behavior defined in C and independent of host integer width.
- No gameplay callbacks, frontend adapters, serializer, Android layout, or Pascal gameplay semantics were changed.

This maps the two existing source-routine records for the captured helper cases. It adds no top-level acceptance ID, integrated replay fixture, clean-suite credit, or blocker closure. E2-03-AC001 remains partial and Engine 2.0 remains open. The selected vectors are not an exhaustive enumeration of every `Integer` input pair, nor do they close every caller or malformed-state route.

## Published source checkpoint

The tested worktree was committed locally as `fd97bb0bcc1af3b2d4d72edf50fdb859a8700f4d` (tree `eff435fe6ecb4c2202be3290d1e4524bb6152986`) and published through the connected GitHub integration as [`8a8217d9dd4f3c7397a1d50b54ed1b9fcf73030a`](https://github.com/kerryhigh/zzt-port/commit/8a8217d9dd4f3c7397a1d50b54ed1b9fcf73030a), with the same tree and the mapped remote parent. The remote `main` ref, progress report, evidence, and raw Pascal capture were fetched and their commit/tree/blob identifiers verified.

## Evidence

| Evidence | Result |
| --- | --- |
| Direct Pascal sessions | 2/2; output byte-identical |
| Direct Pascal/production comparisons | 1/1 |
| Helper values | 13/13 matched |
| Shared runtime verifier | Passed; exit 0 |
| Unexplained post-fix differences | 0 |
| Integrated replay or release-gate credit | None |

Pinned raw output: [`MATHPRB.OUT`](../../pascal-compat/oracle-outputs/MATHPRB.OUT), 153 bytes; Git blob `ee48bd0a0d69ad0eec634c807c3fb498fb5d0c7a`; SHA-256 `bd96a66575a7ae9fd5c87e8c072aaaf11f6bf56c1c764998bd84a5bb184c94c1`.

Source hashes: reconstructed `GAME.PAS` SHA-256 `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`; production `zoo.h` hash recorded in the accompanying verification record.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify-math-helpers.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
```

The Pascal verifier compiles `SRC\ZZT.PAS` and `MATHPRB.PAS` with `TPC.EXE /B /EBIN /GD /ISRC /USRC` and `TPC.EXE /B /EBIN /UBIN /ISRC /USRC`, runs `BIN\MATHPRB.EXE` in two fresh DOSBox-X sessions, checks both captures against the pinned output, compiles the production macro harness to WebAssembly with the configured Android NDK Clang, then compares all 13 values. Oracle intervention is limited to copying the untouched Pascal source into a build staging directory, setting two local integer variables for the wrap inputs, and capturing routine return values in a text file; there are no changes to reference routines or control flow.

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9.
