# E2-02 synthetic serialization fixtures

**Date:** 2026-12-09  
**Result:** D+DP passed for the three checked-in synthetic files. This is supplemental evidence; it closes no frozen acceptance case and does not complete the serialized-field/boundary matrix in E2-02-AC001.

## Reference and controlled setup

The untouched reconstructed Pascal source is pinned by `tools/compatibility/reference_source_hashes.sha256`. In this run, `third_party/reconstruction-of-zzt/SRC/GAME.PAS` had SHA-256 `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`. The new driver is `tools/pascal-compat/SYNTHFIX.PAS`; it calls the original `WorldCreate`, `BoardClose`, and `WorldSave` without changing their implementations.

For deterministic captures, the probe matches startup by setting `TickSpeed` to 4, allocating `IoTmpBuf`, and replacing `VideoWriteText` with a no-op capture hook. It zeros `World.Info.unk1`, reserved pad bytes, and the fixed stat's unused pointer values so compiler or allocator residue cannot enter these sample files. It initializes the board's reserved pad and start position, then creates `.BRD` using the DOS two-byte length prefix, followed by `.ZZT` (`IsSave=false`) and `.SAV` (`IsSave=true`). These are controlled fixture inputs, not claims about uninitialized-memory behavior.

## Direct source and production results

`tools/pascal-compat/verify-synthetic-fixtures.ps1 -UpdateFixtures` compiled the probe with Turbo Pascal 5.5 and ran it in two fresh DOSBox-X 2022.09.0 sessions. The two captures were identical. The script then called `tools/serializer-compat/compare-synthetic-fixtures.js` against the shared production WASM serializer; the command exited 0.

The paired `.ZZT` and `.SAV` differ only at byte 264: `IsSave` is 0 in the world and 1 in the saved game. The project serializer build and full `tools/serializer-compat/verify.ps1` suite also exited 0. Its `world_roundtrip.wasm` SHA-256 was `36f8010103ec2c98b6f0a8bf9d53cd2006fc414ed853239eabfa2a6f2388d5bc`. The engine source was tested at local revision `f61e33b5a021570c76a8736a6a9a164185b57e72`, tree `96d82ef330f1dbd7dd3a56ceae9b6c81c6f764ae`, published source checkpoint `c688180c6bca65a6fc8956d674e21ec0bbbe98da`.

| Format | Checked-in source output | Size | SHA-256 | Production differential |
| --- | --- | ---: | --- | --- |
| `.ZZT` | `tools/pascal-compat/oracle-outputs/SYNTH.ZZT` | 833 | `4468a14f935ae9512162de80a6d08c0c6f806ee4d7777084acb56ce8b0be3528` | World read/open/close/write matched 833/833 bytes |
| `.SAV` | `tools/pascal-compat/oracle-outputs/SYNTH.SAV` | 833 | `70dacf0e7313789a5f5589ee37847531030f7f3c22f67d5f7b4fc4573a860f22` | Load/resave and production game-save route each matched 833/833 bytes |
| `.BRD` | `tools/pascal-compat/oracle-outputs/SYNTH.BRD` | 321 (319-byte payload) | `0a9cbbc6a5960c321b3b72519cd9f79179b72c4d5ac6190362a94ae752ea1185` | Length prefix validated; import/parse/serialize matched 319/319 payload bytes |

Evidence class **D** is the output of the freshly compiled original Pascal routines; **DP** is the exact byte differential against production. The sample contents are synthetic and contain no bundled ZZT world. The files are committed only as reusable oracle fixtures; the test does not treat their three successful comparisons as completion of AC001.

## Reproduction

Build the shared serializer module and run its compatibility checks, then regenerate and compare the samples without overwriting them:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/serializer-compat/verify.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify-synthetic-fixtures.ps1
```

The focused run used Node.js v22.19.0, the project-configured Android NDK 27.2.12479018 for the WASM build, Turbo Pascal 5.5, and DOSBox-X 2022.09.0. The proprietary Turbo Pascal files are external verification dependencies and are not included in this repository. Pass `-PascalToolchain` and `-DosboxExecutable` to use local installations. The focused run's compiler executable SHA-256 was `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`.

Current checklist state remains 2/11 blockers closed. E2-02 remains partial (4/9 cases); these fixtures add no acceptance-case credit or blocker closure.
