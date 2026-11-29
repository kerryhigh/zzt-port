# E2-08-AC003 supplemental OOP `#SHOOT` sound producer evidence

**Date:** 2026-11-29  
**Result:** passed (D/DP)  
**Acceptance status:** E2-08-AC003 remains partial; no new acceptance ID and no E2-10 fixture credit.

## Comparison

The compiled reconstructed Pascal `OopExecute` and production `zoo_oop_execute` were compared at the `#SHOOT` sound-producing branch. Two controlled outcomes match: a successful shot appends priority-2 bytes `48,1,38,1`; a blocked shot appends no sound. The comparison covers the OOP cursor, cycle, sound priority/state, queue cursor and length, and all active queue bytes: 2/2 cases and 24/24 fields, including 4/4 success-cue bytes.

The Pascal probe calls the original `BoardShoot`: an Empty tile makes the eastward shot succeed, while a Solid tile makes it fail. The production OOP harness substitutes a controlled `zoo_board_shoot` result to isolate the OOP command's sound branch; it verifies that production `zoo_oop_execute` requests a bullet from (10,10) toward (11,10), then exercises the real production sound queue. This probe does not claim a `BoardShoot` state differential; the independent runtime suite covers production BoardShoot behavior.

## Verification

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -SoundShootOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'`
- Direct Pascal compile/run: exit 0; 1 standalone session.
- Runtime compatibility suite: exit 0.
- Pascal/production comparator: exit 0; 2/2 cases and 24/24 fields matched; unexplained differences: 0.
- Output: `build/pascal-compat-sound-shoot/OOPSHOT.OUT`, 55 bytes, SHA-256 `F9EF60DC9B53E82C8ABAAF8308DB23A9B46F308791250808D1E1101FF91E4EA7`.
- Production harness: `build/runtime-compatibility/oop_label.wasm`, 62,531 bytes, SHA-256 `911798CB6BFFB04D4C523E09DFE65DC1AD21EF420A5CBC8669026C5228C9FF90`.
- Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 Clang 18.0.3.

## Instrumentation and boundaries

The clean reconstructed `OOP.PAS` and `SOUNDS.PAS` and production `zoo_oop.c` and `zoo_sound.c` were not modified. The focused runner builds in ignored `build/` staging. A first comparator run exposed that the test harness had left production `SoundCurrentPriority` at its initializer value 0 while Pascal was explicitly seeded to -1; the harness initial state was corrected, and the focused compile, runtime suite, and comparator were rerun successfully. This was a test setup difference, not a production mismatch.

The queue comparison does not advance the hardware timer or claim physical PC-speaker output. Other element/gameplay sound producers, event ordering across those producers, duration progression, and stop boundaries remain open under AC003. Focused results are supplemental and are excluded from the full-clean suite and integrated replay totals.

## Source and fixture hashes

- Clean reconstructed `OOP.PAS`: `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`
- Clean reconstructed `SOUNDS.PAS`: `9A24453F13EA86CF832719F204BEF135B41A0FD6FED4C1D80657551516406378`
- Production `zoo_oop.c`: `AC9635F6EE226D8E685E0FB581F474189C08A6761C3306878015585BBF8AFA1C`
- Production `zoo_sound.c`: `95F8AD506C91CC0CCD115949F05C6BDE6AB9EFC2840EFAD5E85D141C710CD3D3`
- `OOPSHOOT.PAS`: `334844B2FA1B4EFBD5A85503CA102F80A2588B1B50B18062D5873022C18093F4`
- `compare-oop-shoot.js`: `83EF1456A342BC36614B1FFE3B38FD195EF88D54FDECBF592A183A1971EFAF04`
- `oop_label.c`: `02267F565286EFDF6DCEAA64D507D538E108C7481261A8B831B7FBE00A22B24B`
- `run.js`: `A0206FD335CFD8D7B858FF567EBE97CEB16ED5B30D6122240D2E7C2E50968F84`
- Pascal runner: `039B1B59A8CA91827AE27B50F2254CB814954C4CB17381FFF3D94D7A29612F9F`
- Runtime runner: `BA25844E03888FB7B53A24F86D96B3CBCBCA490B36760B8D0250AC248E530594`

Tested local source commit: `7cf16e1a13cdd84badf1d57a5fecc5b7e7bca269` (tree `0c01a84c6a110c177f01fe2f18f4a749bd085709`). Published mirror: `81a5dd1abc1a17cb32dd9a6ca8911d8e0c3891c7` (same tree). The frozen acceptance inventory remains 54 cases.
