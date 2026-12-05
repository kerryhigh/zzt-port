# E2-05 empty numeric OOP value route

**Evidence:** direct compiled Pascal (**D**), Pascal/production differential (**DP**), and shared production regression (**P**). This supplements frozen `E2-05-BR-OOP-0679` and `E2-05-AC002`; it adds no acceptance ID, integrated-replay credit, clean-suite credit, or blocker closure.

## Result

The probe executes `#GIVE HEALTH` with no value and `#TAKE HEALTH` with no value, followed by `#CYCLE 5`. In the reconstructed source, `OopReadValue` assigns `OopValue := -1` for an empty value (`OOP.PAS:101-104`), so the `OopValue > 0` condition at `OOP.PAS:679` is false and the counter is unchanged. The following cycle command runs normally and sets the final `OopValue` to 5.

Across the initial run and the post-inventory verification rerun, four fresh DOSBox-X sessions produced the same 62-byte raw output (SHA-256 `E43E3D85CA522C712C0FCBEAB67C9C5DC808F7C05B9280946ADCF4A867D7F34B`). Both production comparisons matched the two routes and all **22/22 fields** per invocation. The shared runtime compatibility suite passed **2/2** runs. Unexplained Pascal/production mismatches: **0**.

```text
1 91 92 93 94 95 96 5 -1 22 5
2 91 92 93 94 95 96 5 -1 22 5
```

The fields are case, Health, Ammo, Gems, Torches, Score, BoardTimeSec, Cycle, DataPos, DataLen, and OopValue. The six counters remain at their seeded values 91 through 96; `Cycle` is 5 after the following command; `DataPos` is -1; `DataLen` is 22. The final value of 5 is expected because the second script line replaces the parser's intermediate -1.

Raw oracle bytes are retained at [`2026-12-05-e2-05-oop-missing-value.out`](2026-12-05-e2-05-oop-missing-value.out).

## Oracle, production, and interventions

- The direct probe is [`tools/pascal-compat/OOPGIVM.PAS`](../../pascal-compat/OOPGIVM.PAS). It compiles against the untouched reconstructed Pascal engine and calls the real `OopExecute` routine with `Board.Stats[1].DataPos` by reference. It initializes a world and board, creates one Object stat, seeds the six counters, and fixes the two script byte strings. `VideoWriteText` is replaced with a no-op to suppress display writes; `IoTmpBuf` is initialized for the test process. No Pascal gameplay source or expected output was changed. No RNG, clock, or hardware sound output is involved.
- The reconstructed `OOP.PAS` SHA-256 is `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`.
- Production capture: `tools/runtime-compat/oop_label.c::run_oop_missing_value_capture_checks`; differential: [`tools/pascal-compat/compare-oop-missing-value.js`](../../pascal-compat/compare-oop-missing-value.js). The comparison calls the shared `zoo_oop_execute` implementation.
- The one passing **P** run executed the full shared-runtime regression script. This focused probe does not count as an E2-11 clean-staging run or an E2-10 integrated replay fixture.

Reproduce from the repository root with the licensed local Turbo Pascal 5.5 toolchain and DOSBox-X:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\pascal-compat\verify.ps1 -OopMissingValueOnly -PascalToolchain 'build\pascal-compat-verification' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The completed focused run exited 0. The first harness assertion incorrectly expected the final OopValue to remain -1 even though the following `#CYCLE 5` changes it to 5; this assertion was corrected. A preliminary production build also lacked the new capture exports; the exports were added. Neither setup issue was a Pascal/production behavior mismatch. The pinned-oracle rerun passed.

## Reproduction artifacts

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| Raw direct Pascal output | 62 | `E43E3D85CA522C712C0FCBEAB67C9C5DC808F7C05B9280946ADCF4A867D7F34B` |
| `tools/pascal-compat/OOPGIVM.PAS` | 1,496 | `5C3F557AC61D6D60D13E4F8B76786AF16F36983B74DA5158D755CB0FB258DE99` |
| `tools/pascal-compat/compare-oop-missing-value.js` | 2,018 | `BCE7352D005E3B7753C85F9144E85C49769E93811F0D9674980B2FA839FB9F33` |
| `tools/pascal-compat/verify.ps1` | 584,641 | `5E2338AE4B344D426A68DEAE9456FF95488FE801831E1DD2813D8CABD40374BF` |
| `tools/runtime-compat/oop_label.c` | 128,058 | `2D70B02C49D8DF75CA103647A1207E8A92F36CB57E4F8190F54DE0E472152BB5` |
| Production `oop_label.wasm` | 84,971 | `E0FE94092772D5D2C73AB4E57655031F71D36BD1DD89414E0E0618D51EDDE241` |

Toolchain: Borland Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909` (proprietary and not redistributed); DOSBox-X 2022.09.0 SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node.js v22.19.0; Python 3.13.7.

Tested source commit `a306b3719dbcd2d72482ece1c2f72c149e0815c8`, tree `ed7a4aeac819670761f466253bdbc888f84c8435`. Published through the connected GitHub integration as [commit `886bcaffb7b8eb3578cb235e3be357066b7010e6`](https://github.com/kerryhigh/zzt-port/commit/886bcaffb7b8eb3578cb235e3be357066b7010e6), with the same tree and mapped parent `c90e85be457a50914a4668144e6a001862708e0d`.

This verifies the empty-value false route for these two commands only. The complete per-command parser/state matrix and combined parser, lock, recursion, termination, malformed-input, RNG/sound, and interaction cases remain open; E2-05-AC002 remains partial.
