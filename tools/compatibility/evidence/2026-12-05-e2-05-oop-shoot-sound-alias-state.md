# E2-05 `#SHOOT` sound producer with aliased script cursor

**Evidence classes:** D + DP; the shared runtime suite is separately classified P.  
**Acceptance case:** E2-05-AC002 remains partial. This focused comparison adds no acceptance ID and earns no integrated-replay or clean-suite credit.

## Scope and setup

The direct Turbo Pascal probe initializes a world and board, places one object at (10,10), and gives it `#SHOOT EAST`, `#CYCLE 7`, and `#END`. It runs twice: the east tile is empty in the success route and solid in the blocked route. Sound state is reset before each route. `OopExecute` receives `Board.Stats[1].DataPos` itself as its `var` cursor, then the probe records the real stat cursor/length, cycle, sound state, and active queue bytes.

The production harness executes LibZoo's real `zoo_oop_execute` and `#SHOOT` command path with the equivalent script and state. Its board-shoot callback result is controlled to exercise the successful and blocked outcomes. It compares the same cursor, stat, cycle, sound-state, and emitted queue values. This is a focused command probe, not an integrated game-loop replay or a complete test of projectile collision behavior.

## Results

Two independent focused runs each passed:

- D: 2/2 direct compiled-Pascal sessions reproduced the pinned output.
- DP: 2/2 Pascal-to-production comparisons matched both routes and all 26 values per run. Each run compared 11 scalar values per route (22 total) and the four active queue bytes from the successful route. The blocked route emitted no queue bytes.
- P: the shared runtime compatibility suite passed in both focused runs.
- Unexplained mismatches: 0.

The successful route leaves `DataPos=12`, `DataLen=26`, and `Cycle=0`; sound priority is 2 and the active queue is `48 1 38 1`. The blocked route leaves the same cursor, length, and cycle, with priority -1 and an empty queue. The complete rows are preserved byte-for-byte in [`2026-12-05-e2-05-oop-shoot-sound-alias-state.out`](2026-12-05-e2-05-oop-shoot-sound-alias-state.out): 61 bytes, SHA-256 `B24200B3913D71DE15EF7C2B6E1BFF9C3BF5E83182791A1BA45AE09D5E3D1D33`.

## Oracle and interventions

The reference gameplay units were not edited. Each route calls `WorldCreate` and `BoardCreate`, constructs the stated object/tile/script state, resets sound fields, and invokes `OopExecute` directly with the object's `DataPos` passed by reference. The probe allocates the text I/O buffer required by the compiled Pascal program and writes captured values to `OOPSHOT.OUT`. The production harness initializes equivalent state, controls only the board-shoot result, and captures the actual LibZoo OOP/sound state. It normalizes LibZoo's zero-based sound-buffer cursor to Pascal's one-based `SoundBufferPos`; it does not compare host pointers or environment-dependent memory bytes.

Reference source hashes:

- `third_party/reconstruction-of-zzt/SRC/OOP.PAS`: `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`
- `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS`: `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`

Probe/tool fingerprints:

- `tools/pascal-compat/OOPSHOOT.PAS`: SHA-256 `88B65580EC7B8D43F779280FE221F8D88646925A679E12CE7CDF5FBB5D2C630D`
- `tools/runtime-compat/oop_label.c`: SHA-256 `19D459F313DE99AF328D6058146BB04B59B21BF7A34D0108BE40F0BFF0C80AAC`
- `tools/pascal-compat/compare-oop-shoot.js`: SHA-256 `A5D910B000D83A4A47A911F88A60F28973916EA0003A34705A827E1F5BA33BDA`
- Built production harness `oop_label.wasm`: SHA-256 `D9952F7D04C3C27BEF639BBC4D68A40C712F626C6D5E725A20F37A320876A1C5`
- Borland Turbo Pascal 5.5 `TPC.EXE`: SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`
- DOSBox-X 2022.09.0: SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`
- Node.js 22.19.0; Python 3.13.7.

Reproduce with:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -SoundShootOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The Turbo Pascal compiler/runtime and DOSBox-X are external verification dependencies and are not redistributed by this project.

## Limit

This verifies only the two existing successful/blocked `#SHOOT` sound-producer routes under an aliased cursor. AC002 still requires the broader command-by-command cursor/state matrix and compound interactions in the frozen checklist. No release blocker is closed by this supplemental result.
