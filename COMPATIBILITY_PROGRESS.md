# Engine 2.0 compatibility progress

**Milestone status:** in progress  
**Mandatory blockers closed:** 1/11  
**Latest verification date:** 2026-11-28  
**Frozen inventory:** revision `engine-2.0-initial-freeze` (2026-11-24)  
**Reference source hashes:** [`reference_source_hashes.sha256`](tools/compatibility/reference_source_hashes.sha256)

Counts below are generated from the frozen checklist inventory and the latest recorded verification run. Checklist completion markers do not close a release blocker until the blocker pass gate and clean rerun pass.

## Blocker status

| Blocker | Status | Complete / total acceptance cases | Partial | Pending | Checklist coverage |
|---|---:|---:|---:|---:|---:|
| E2-01 | partial | 1/5 | 0 | 4 | 20.0% |
| E2-02 | partial | 0/5 | 5 | 0 | 0.0% |
| E2-03 | partial | 2/4 | 1 | 1 | 50.0% |
| E2-04 | open | 0/5 | 0 | 5 | 0.0% |
| E2-05 | open | 0/5 | 0 | 5 | 0.0% |
| E2-06 | open | 0/5 | 0 | 5 | 0.0% |
| E2-07 | partial | 2/5 | 1 | 2 | 40.0% |
| E2-08 | partial | 0/5 | 1 | 4 | 0.0% |
| E2-09 | partial | 1/5 | 3 | 1 | 20.0% |
| E2-10 | closed | 5/5 | 0 | 0 | 100.0% |
| E2-11 | open | 0/5 | 0 | 5 | 0.0% |

A percentage is shown only for a finite checklist-case denominator. Source enumeration counts are reported separately and are not folded into these percentages.

## Acceptance case status

- Passing/complete: **11**; partial: **11**; pending: **32**; failing: **0**.
- Required evidence classes mapped: **54/54**; D: 42, S: 15, P: 11, DP: 49, I: 10 cases (categories can overlap; required evidence is not a passing result).
- Acceptance cases missing or invalid required evidence classes: **0**; IDs: none.
- Acceptance cases without an evidence classification: **31**; IDs: E2-01-AC001, E2-01-AC003, E2-01-AC004, E2-01-AC005, E2-03-AC004, E2-04-AC001, E2-04-AC002, E2-04-AC003, E2-04-AC004, E2-04-AC005, E2-05-AC001, E2-05-AC002, E2-05-AC004, E2-05-AC005, E2-06-AC001, E2-06-AC002, E2-06-AC003, E2-06-AC004, E2-06-AC005, E2-07-AC004, E2-07-AC005, E2-08-AC001, E2-08-AC002, E2-08-AC004, E2-08-AC005, E2-09-AC001, E2-11-AC001, E2-11-AC002, E2-11-AC003, E2-11-AC004, E2-11-AC005.
- Unclassified source inventory entries: **1430**; explicitly excluded adapter/presentation entries: **10**.
- Evidence totals remain separate: D counts compiled-Pascal sessions; DP counts configured direct comparisons; S counts source-derived model rows; P counts recorded production-only regressions; I counts only completed full integrated fixtures.

## Evidence inventory

- Direct compiled-Pascal probe sessions in the last completed full suite: **156** (59 standard programs; 97 standalone sessions).
- Direct Pascal-to-production differential invocations in the last completed full suite: **81/81** passed; failed: **0**; last complete result: **81/81 configured direct Pascal-to-production comparison invocations passed on published mirror c5d838c06c46bea9685f15b94dfef55a79a39f51 (local tested source commit c5618476a04efd47040073cd075521fa108f6bde, tree b5b5c3f17f17fb678d0942412eca9fca4547e254). The existing F07 comparison additionally asserts GAME.PAS:1515 and :1564 Random(100) caller values (17 and 59) against their compiled-Pascal state snapshots and production state. SoundInitDrumTable matched all 50 RNG range/value calls and both final RandSeed words plus four production drum patterns / 56 played frequencies; DrawPlayerSurroundings matched all seven Random(7) outcomes / 77 fields; seeded RNG primitive matched 224 draws / 1,344 fields; OOP random direction callers matched 66/66 fields; GenerateTransitionTable matched 1,500 coordinates and both final seed words (3,002/3,002 fields); aligned-axis Centipede callers matched 34/34 fields. E2-10 remained 238 checkpoints, 824,821 state fields, and 169 logical-cycle snapshots. No unexplained comparable mismatch**.
- Direct `.HI` Pascal-to-shared-engine byte comparisons: **1606/1606** passed (1 save, 1598 load/reset, 7 insertion cases); source-model rows: **256**.
- Direct `.HI` incomplete-prefix sweep: **1590/1590** lengths (0–1589); **2528100/2528100** table bytes matched; matrix SHA-256 `B084CD783C682E52904A78249DA5C7BD79337303CAB91BC0968BDDB44EF48983`.
- Direct input-buffer differential for E2-07-AC001: **256/256** lengths; **512/512** transitions / 3584 fields; differences: 0; wrapped ring result: passed; `INPUTMAT.OUT` SHA-256 `e295f5a2e375916e174f22b1a8263b934f5410d0c0790a68e339a0474dfc0185` (D+DP; included in existing probe/comparison counts).
- Direct player-action differential for E2-07-AC002: **350/350** fields across 16 player-tick cases, 10 prompt cases, and 3 abort-loop paths; differences: 0; F07 support: 13/13 checkpoints and 5/5 cycles (D+DP; focused comparisons are included in direct suite totals, F07 remains counted only in E2-10).
- Direct Turbo Pascal seeded RNG primitive vector for E2-07-AC003: **224/224** draws and **1344/1344** numeric fields matched; call sites source-mapped **29/29**, directly verified **28/29**, with integrated-only **I** support for **0/29** additional sites (credited only under E2-10); pending direct caller evidence **1** (E2-07-RNG-GAME-1699); `GenerateTransitionTable` directly matched 1500/1500 coordinates plus 2/2 seed words; vector output SHA-256 `300DFDD9F8C62887731B5D5E9DB88FB51F2D3C068CF643CD0FA98D7488B2C980`; AC003 remains partial.
- Direct Pascal `.BRD` `BoardClose` record: **289/289** payload bytes matched through shared LibZoo import/export; external file: 291 bytes; SHA-256 `e97bfa7b3c33355f54bd04e8574bf5eb3e4d14ad834918d021e590ad04a7dddd`.
- Direct Pascal `.BRD` short-string boundaries: **9/9** complete records matched; 289/289 bytes per record; raw lengths 0, 1, 49, 50, 51, 127, 255, 50, 1; AC002 remains partial.
- Direct Pascal `.BRD` Boolean/reserved bytes: **4/4** complete records matched; raw values 0, 1, 2, 255 for both Boolean fields; 16 reserved bytes and 289/289 record bytes per case; AC002 remains partial.
- Direct Pascal `.BRD` shared-script aliases: **4050/4050** complete record bytes matched across 2/2 layouts; board 2, stat 3 -> stat 2 (`DataLen=-2`), then stat 4 -> latest earlier shared stat 3 (`DataLen=-3`); original BoardOpen and production parser resolve stats 2, 3, 4 to one 98-byte script allocation (2 Pascal and 2 production pointer links); result passed ([evidence](tools/compatibility/evidence/2026-11-27-e2-02-pascal-brd-datalen-alias-chain.md); D/DP; AC002 remains partial).
- Direct Pascal `.BRD` stat-count boundaries: **4/4** counts matched (0, 1, 149, 150); [190, 223, 5107, 5140]/[190, 223, 5107, 5140] full payload bytes matched, zero-script stats only; result passed (D/DP; AC002 remains partial).
- Direct Pascal BoardOpen RLE: **256/256** run-count bytes; 768256/768256 complete decoder snapshot bytes match. Pascal BoardClose run lengths: 255, 255, 255, 255, 255, 225 for 1500 cells; 289 complete `.BRD` payload bytes and 25928 complete `.ZZT` bytes match production; result passed (D+DP; [evidence](tools/compatibility/evidence/2026-11-27-e2-02-pascal-rle-boundaries.md); AC002 remains partial for its other matrix cases).
- Direct Pascal `.SAV`/`.ZZT` WorldSave board-count boundaries: **8/8** complete files matched for BoardCount 0, 1, 99, 100; 467992/467992 full-file bytes matched, including both IsSave values; result passed (D/DP; AC002 remains partial).
- Direct Pascal `.SAV` Boolean/reserved bytes: **4/4** complete files matched; raw values 0, 1, 2, 255 for all seven Keys fields and IsSave; 14 reserved bytes and 26465/26465 file bytes per case; AC002 remains partial.
- Direct Pascal `.ZZT` Boolean/reserved bytes: **4/4** complete files matched; raw values 0, 1, 2, 255 for all seven Keys fields and IsSave; 14 reserved bytes and 105860/105860 full-file bytes matched; result passed (D/DP; AC002 remains partial).
- Direct Pascal `.SAV`/`.ZZT` WorldSave strings: **26/26** field instances across 2/2 files contain embedded NUL/CP437 bytes `008082ff`; full file bytes **52930/52930** matched; SHA-256: CP437.ZZT `47c5a657b5c4fb9c04e99ac4fd8a623c79870cd5db9aaf3ba37f0f34ff33cdfa`, CP437.SAV `1eddbe003459ab80ff88730f070d03cc4d148b1d7c5be7a0bbe007f427f345d7`; result passed (D/DP; AC002 remains partial).
- Direct Pascal `.SAV` short-string stale tails: **4/4** fields and 26465/26465 complete-file bytes matched; fields: World.Info.Name (capacity 20; length 1; retained 19-byte tail), World.Info.Flags[1] (capacity 20; length 1; retained 19-byte tail), current Board.Name (capacity 50; length 1; retained 49-byte tail), current Board.Info.Message (capacity 58; length 1; retained 57-byte tail); result passed (D/DP; AC002 remains partial).
- Direct Pascal `.ZZT` short-string stale tails: **4/4** fields and 26465/26465 complete-file bytes matched; IsSave byte 0; result passed (D/DP; AC002 remains partial).
- Direct Pascal `BoardClose`/`WorldSave` differential: **25928/25928** full `.ZZT` bytes matched production serialization; SHA-256 `5ca053d06dbc8673c93c02e65c97bdf4692995bd1642d6341cc1b8ed24f6f9fa`; unexplained mismatches: 0.
- Source-produced legacy-format samples in [`serialization_fixture_manifest.json`](tools/compatibility/serialization_fixture_manifest.json): **4/4** have complete byte comparisons; this establishes one valid sample per listed format, not the outstanding serialized-field and malformed-boundary matrix.
  - `.ZZT`: 25928/25928 bytes; SHA-256 `5ca053d06dbc8673c93c02e65c97bdf4692995bd1642d6341cc1b8ed24f6f9fa`; pass (DP).
  - `.SAV`: 26465/26465 bytes; SHA-256 `956ffd4165a10113f2b1c9fb9a396018bfa1eb59c566dffb612285f93eb41f37`; pass (DP).
  - `.BRD`: 289/289 bytes; SHA-256 `e97bfa7b3c33355f54bd04e8574bf5eb3e4d14ad834918d021e590ad04a7dddd`; pass (DP).
  - `.HI`: 1590/1590 bytes; SHA-256 `419fceab58ebf6880d90ba7d87b3584f08ac8af63564eab0d86276e7544da09c`; pass (DP).
- Source-derived expectation cases: **256**; these are separate from compiled-Pascal probes.
- Production-only regression cases: **2**; these remain separate from direct Pascal probes and differentials.
- Integrated replay fixtures: **10/10** complete from [`integrated_replay_fixture_manifest.json`](tools/compatibility/integrated_replay_fixture_manifest.json). Prototype comparisons: 41690 fields across 12 checkpoints; per-cycle checkpoints: present.
- Integrated generated save: **565/565** deterministic byte positions match; 396 positions are classified as uninitialized Pascal padding or process-specific pointers; differing classified values: 327; production result: 0.
- Integrated save reload: compiled Pascal WorldLoad=True; production zoo_world_load=0; round-trip save preserved 949/949 bytes; 12 process-pointer positions classified.
- Serializer suite: Passed in the clean Turbo Pascal runner on published source commit ec49c6a17f46cc4c43c7124d7e90ec5c7019abf7 (local 759c6691db7a2208704cf36e382301ecc8d96e3d); tools/serializer-compat/verify.ps1 exited 0. Exhaustive codec check covered all 65,536 signed words and 256 packed signed bytes; existing .ZZT/.SAV/.BRD fixtures, all 16 DEMO boards, malformed reads, RLE, stale strings, raw Boolean/reserved bytes, stat aliasing, partial board-length reads, and full WorldLoad partial payloads passed. The SHORTRD.PAS comparison matched ten deterministic values; the unread allocator tail is excluded. Full per-field/error-boundary matrix remains open.
- Runtime compatibility suite: Passed fresh for the production compatibility harness built from local source commit 29522c73662c1e8b029fff23ba29d5fc01297769; tools/runtime-compat/verify.ps1 exited 0 and rebuilt integrated_gameplay.wasm with the shared transition-table helper used for the direct differential.
- Android CP437/key bridge: Passed after shared-source revision 29522c73662c1e8b029fff23ba29d5fc01297769; powershell -NoProfile -ExecutionPolicy Bypass -File tools/android-compat/verify.ps1 exited 0; all 256 CP437 bytes, colors, blink phases, monochrome mapping, and DOS keyboard mapping passed.
- Android build: Passed after shared-source revision 29522c73662c1e8b029fff23ba29d5fc01297769; .\gradlew.bat --gradle-user-home build\gradle-home --no-daemon --offline :app:assembleDebug :app:assembleDebugAndroidTest; exit 0; 64 actionable tasks (4 executed, 60 up-to-date); CMake completed arm64-v8a and x86_64 builds. No device test. The sandbox denied Android metrics settings access and the installed SDK tools warned about SDK XML version 4; neither prevented the build.
- Windows build/CTest: Passed after shared-source revision 29522c73662c1e8b029fff23ba29d5fc01297769; powershell -NoProfile -ExecutionPolicy Bypass -File windows/build.ps1; exit 0; Release x64 targets built; CTest 3/3 passed: Win32 engine I/O/80x25, sharp-bilinear integer/fractional scaling, and Pascal drum timing.

## Frozen source inventory

| Inventory | Cases | Classified with D/S/P/DP/I | Explicitly excluded | Unclassified |
|---|---:|---:|---:|---:|
| Pascal routines | 223 | 6 | 2 | 215 |
| Element callback routines | 58 | 0 | 0 | 58 |
| Pascal branch sites | 991 | 12 | 6 | 973 |
| OOP words and aliases | 58 | 0 | 0 | 58 |
| Serialized fields | 87 | 0 | 0 | 87 |
| RNG call sites | 29 | 29 | 0 | 0 |
| Editor routines requiring scope/mutation mapping | 27 | 3 | 2 | 22 |
| Input paths requiring core/adapter mapping | 11 | 0 | 0 | 11 |

Total unclassified source inventory entries: **1430**; explicitly excluded: **10**. Source locations, routine-to-production candidates, callback branches, parser words, serialized fields, RNG sites, editor procedures, and input routines are kept as explicit acceptance records; an empty test mapping is not treated as coverage.

## Per-cycle integrated replay

- Required fixtures: 10 (fixed by `e2-10-required-fixtures-v1`).
- Completed fixtures: 10/10; completed IDs: E2-10-F01, E2-10-F02, E2-10-F03, E2-10-F04, E2-10-F05, E2-10-F06, E2-10-F07, E2-10-F08, E2-10-F09, E2-10-F10; pending IDs: none.
- Logical-cycle snapshots in the latest verification record: 169/169 matched across 587560 state-field comparisons.
- Prototype: INTEGPRB: six zero-speed cycles with L0/S0/T1/C1-C6/T2-save/T3-reload/F0 checkpoints; same-Pascal-file load and round-trip save; not one of the ten fixtures with 41690 total field comparisons across 12 checkpoints; per-checkpoint counts: variable: 3,473 at L0/S0/T2/T3/F0; 3,475 at T1 and each cycle; this is not counted as a complete E2-10 fixture.
- Logical sound-queue events in the prototype: 2 events / 20 event fields; checkpoint sound state: compared; overflow: False.
- Ordered playfield cell writes in the prototype: 9 events / 36 event fields; capture: matched; generated oracle sidecar SHA-256: 6f153a1c437a476912a973144f6ee3e8e483b6478dbc16b9039e58bad0d246fa.
- Generated `.SAV` comparison: 565/565 stable bytes matched; 396 classified positions (327 differing values); raw file size/hash: 961 bytes / `378a6aaae4ef3f8f040f720c006a8896c6a52d4b672b599d0367fb3ace704700`. Pascal save error result: no return value; failure-path outcome remains outstanding.
- Same-file reload/round-trip: Pascal WorldLoad=True, production zoo_world_load=0; 949/949 loaded-file bytes preserved exactly; 12 process pointer bytes classified; input and second-save hashes: `378a6aaae4ef3f8f040f720c006a8896c6a52d4b672b599d0367fb3ace704700` / `8b4d70ab16e3c730f592197a508b409d0bf0e6e244491bd979b738e75466b0e3`.
- Per-cycle checkpoint comparisons: implemented.
- State-transition checkpoints: implemented.
- First-divergence reporting: implemented.
- First-divergence diagnostic negative control: passed; First divergence at cycle 1, field 0 (ammo): Pascal=1, production=0; state summaries and surrounding field/input context were emitted. This instrumentation check receives no replay-fixture or compatibility-case completion credit.
- `E2-10-F01` DEMO start and ordinary traversal: **passed** in the latest run; 12 checkpoints / 41604 state fields; 0 state differences; 0 sound events; 5 cell writes; 25241/25241 stable generated-save bytes and 25241/25241 round-trip bytes matched.
- `E2-10-F02` walls, pushers, duplicators, and collision ordering: **passed** in the latest run; 12 checkpoints / 42414 state fields; 0 state differences; 4 sound events; 16 cell writes; 643/643 stable generated-save bytes and 1051/1051 round-trip bytes matched.
- `E2-10-F03` combat, bullets, keys/doors, and pickups: **passed** in the latest run; 12 checkpoints / 41158 state fields; 0 state differences; 7 sound events; 664 cell writes; 558/558 stable generated-save bytes and 876/876 round-trip bytes matched.
- `E2-10-F04` object stat order plus multiple interacting OOP scripts: **passed** in the latest run; 12 checkpoints / 41940 state fields; 0 state differences; 0 sound events; 5 cell writes; 598/598 stable generated-save bytes and 962/962 round-trip bytes matched.
- `E2-10-F05` board edges, neighbor transitions, and passages: **passed** in the latest run; 15 checkpoints / 51562 state fields; 0 state differences; 1 sound events; 6006 cell writes; 896/896 stable generated-save bytes and 1556/1556 round-trip bytes matched.
- `E2-10-F06` dark room, torch, Energizer, timers, and death: **passed** in the latest run; 126 checkpoints / 438702 state fields; 0 state differences; 4 sound events; 3730 cell writes; 552/552 stable generated-save bytes and 870/870 round-trip bytes matched.
- `E2-10-F07` pause, zero/positive-speed scheduling, and delayed input: **passed** in the latest run; 13 checkpoints / 44226 state fields; 0 state differences; 0 sound events; 4 cell writes; 461/461 stable generated-save bytes and 829/829 round-trip bytes matched.
- `E2-10-F08` save, restore, world reload, and board change: **passed** in the latest run; 17 checkpoints / 58328 state fields; 0 state differences; 1 sound events; 6006 cell writes; 896/896 stable generated-save bytes and 1562/1562 round-trip bytes matched.
- `E2-10-F09` editor mutation, .BRD round-trip, and play of the edited board: **passed** in the latest run; 12 checkpoints / 40872 state fields; 0 state differences; 0 sound events; 5 cell writes; 750/750 stable generated-save bytes and 1152/1152 round-trip bytes matched.
- `E2-10-F10` malformed-file recovery and high-score insertion path: **passed** in the latest run; 7 checkpoints / 24015 state fields; 0 state differences; 0 sound events; 29 cell writes; 610/610 stable generated-save bytes and 858/858 round-trip bytes matched; malformed-load post-failure state 3385/3385 comparable fields matched (0 differences; excluded: World.BoardLen[0] (private raw-buffer length)).
- DEMO start and ordinary traversal: 12 checkpoints; 41604 state-field comparisons total; passed (D+DP+I evidence).
- walls, pushers, duplicators, and collision ordering: 12 checkpoints; 42414 state-field comparisons total; passed (D+DP+I evidence).
- combat, bullets, keys/doors, and pickups: 12 checkpoints; 41158 state-field comparisons total; passed (D+DP+I evidence).
- object stat order plus multiple interacting OOP scripts: 12 checkpoints; 41940 state-field comparisons total; passed (D+DP+I evidence).
- board edges, neighbor transitions, and passages: 15 checkpoints; 51562 state-field comparisons total; passed (D+DP+I evidence).
- dark room, torch, Energizer, timers, and death: 126 checkpoints; 438702 state-field comparisons total; passed (D+DP+I evidence).
- pause, positive-speed scheduling, and delayed input: 13 checkpoints; 44226 state-field comparisons total; passed (D+DP+I evidence).
- save, restore, world reload, and board change: 17 checkpoints; 58328 state-field comparisons total; passed (D+DP+I evidence).
- editor mutation, .BRD round-trip, and play of the edited board: 12 checkpoints; 40872 state-field comparisons total; passed (D+DP+I evidence).
- malformed-file recovery and high-score insertion path: 7 checkpoints; 24015 state-field comparisons total; passed (D+DP+I evidence); malformed-load post-failure state 3385/3385 comparable fields matched (0 differences; excluded: World.BoardLen[0] (private raw-buffer length)).
  - L0: 3467 fields; matched.
  - S0: 3467 fields; matched.
  - T1: 3467 fields; matched.
  - C1: 3467 fields; matched.
  - C2: 3467 fields; matched.
  - C3: 3467 fields; matched.
  - C4: 3467 fields; matched.
  - C5: 3467 fields; matched.
  - C6: 3467 fields; matched.
  - T2: 3467 fields; matched.
  - T3: 3467 fields; matched.
  - F0: 3467 fields; matched.
  - L0: 3501 fields; matched.
  - S0: 3501 fields; matched.
  - T1: 3501 fields; matched.
  - C1: 3501 fields; matched.
  - C2: 3555 fields; matched.
  - C3: 3555 fields; matched.
  - C4: 3555 fields; matched.
  - C5: 3555 fields; matched.
  - C6: 3555 fields; matched.
  - T2: 3545 fields; matched.
  - T3: 3545 fields; matched.
  - F0: 3545 fields; matched.
  - L0: 3419 fields; matched.
  - S0: 3419 fields; matched.
  - T1: 3458 fields; matched.
  - C1: 3458 fields; matched.
  - C2: 3427 fields; matched.
  - C3: 3427 fields; matched.
  - C4: 3427 fields; matched.
  - C5: 3433 fields; matched.
  - C6: 3433 fields; matched.
  - T2: 3419 fields; matched.
  - T3: 3419 fields; matched.
  - F0: 3419 fields; matched.
  - L0: 3495 fields; matched.
  - S0: 3495 fields; matched.
  - T1: 3495 fields; matched.
  - C1: 3495 fields; matched.
  - C2: 3495 fields; matched.
  - C3: 3495 fields; matched.
  - C4: 3495 fields; matched.
  - C5: 3495 fields; matched.
  - C6: 3495 fields; matched.
  - T2: 3495 fields; matched.
  - T3: 3495 fields; matched.
  - F0: 3495 fields; matched.
  - L0: 3402 fields; matched.
  - S0: 3402 fields; matched.
  - T1: 3401 fields; matched.
  - C1: 3402 fields; matched.
  - T2 (neighbor entry): 3418 fields; matched.
  - C2: 3419 fields; matched.
  - T3 (passage): 3467 fields; matched.
  - T4: 3467 fields; matched.
  - C3: 3468 fields; matched.
  - C4: 3468 fields; matched.
  - C5: 3468 fields; matched.
  - C6: 3468 fields; matched.
  - T2 (post-save): 3437 fields; matched.
  - T3 (post-load): 3437 fields; matched.
  - F0: 3438 fields; matched.
  - L0: 3402 fields; matched.
  - S0: 3402 fields; matched.
  - T1: 3425 fields; matched.
  - C1: 3425 fields; matched.
  - C2: 3425 fields; matched.
  - C3: 3531 fields; matched.
  - C4: 3531 fields; matched.
  - C5: 3531 fields; matched.
  - C6: 3531 fields; matched.
  - C7: 3531 fields; matched.
  - C8: 3531 fields; matched.
  - C9: 3531 fields; matched.
  - C10: 3531 fields; matched.
  - C11: 3531 fields; matched.
  - C12: 3531 fields; matched.
  - C13: 3531 fields; matched.
  - C14: 3531 fields; matched.
  - C15: 3531 fields; matched.
  - C16: 3531 fields; matched.
  - C17: 3531 fields; matched.
  - C18: 3531 fields; matched.
  - C19: 3531 fields; matched.
  - C20: 3531 fields; matched.
  - C21: 3531 fields; matched.
  - C22: 3531 fields; matched.
  - C23: 3531 fields; matched.
  - C24: 3531 fields; matched.
  - C25: 3531 fields; matched.
  - C26: 3531 fields; matched.
  - C27: 3531 fields; matched.
  - C28: 3531 fields; matched.
  - C29: 3531 fields; matched.
  - C30: 3531 fields; matched.
  - C31: 3531 fields; matched.
  - C32: 3531 fields; matched.
  - C33: 3531 fields; matched.
  - C34: 3531 fields; matched.
  - C35: 3531 fields; matched.
  - C36: 3531 fields; matched.
  - C37: 3531 fields; matched.
  - C38: 3531 fields; matched.
  - C39: 3531 fields; matched.
  - C40: 3531 fields; matched.
  - C41: 3531 fields; matched.
  - C42: 3531 fields; matched.
  - C43: 3531 fields; matched.
  - C44: 3531 fields; matched.
  - C45: 3531 fields; matched.
  - C46: 3531 fields; matched.
  - C47: 3531 fields; matched.
  - C48: 3531 fields; matched.
  - C49: 3531 fields; matched.
  - C50: 3531 fields; matched.
  - C51: 3531 fields; matched.
  - C52: 3531 fields; matched.
  - C53: 3531 fields; matched.
  - C54: 3531 fields; matched.
  - C55: 3531 fields; matched.
  - C56: 3531 fields; matched.
  - C57: 3531 fields; matched.
  - C58: 3531 fields; matched.
  - C59: 3531 fields; matched.
  - C60: 3531 fields; matched.
  - C61: 3531 fields; matched.
  - C62: 3531 fields; matched.
  - C63: 3531 fields; matched.
  - C64: 3531 fields; matched.
  - C65: 3531 fields; matched.
  - C66: 3531 fields; matched.
  - C67: 3433 fields; matched.
  - C68: 3433 fields; matched.
  - C69: 3433 fields; matched.
  - C70: 3433 fields; matched.
  - C71: 3433 fields; matched.
  - C72: 3433 fields; matched.
  - C73: 3433 fields; matched.
  - C74: 3433 fields; matched.
  - C75: 3433 fields; matched.
  - C76: 3433 fields; matched.
  - C77: 3433 fields; matched.
  - C78: 3433 fields; matched.
  - C79: 3433 fields; matched.
  - C80: 3433 fields; matched.
  - C81: 3433 fields; matched.
  - C82: 3433 fields; matched.
  - C83: 3433 fields; matched.
  - C84: 3433 fields; matched.
  - C85: 3433 fields; matched.
  - C86: 3433 fields; matched.
  - C87: 3433 fields; matched.
  - C88: 3433 fields; matched.
  - C89: 3433 fields; matched.
  - C90: 3433 fields; matched.
  - C91: 3433 fields; matched.
  - C92: 3433 fields; matched.
  - C93: 3433 fields; matched.
  - C94: 3433 fields; matched.
  - C95: 3433 fields; matched.
  - C96: 3433 fields; matched.
  - C97: 3433 fields; matched.
  - C98: 3433 fields; matched.
  - C99: 3433 fields; matched.
  - C100: 3433 fields; matched.
  - C101: 3433 fields; matched.
  - C102: 3433 fields; matched.
  - C103: 3433 fields; matched.
  - C104: 3433 fields; matched.
  - C105: 3433 fields; matched.
  - C106: 3433 fields; matched.
  - C107: 3433 fields; matched.
  - C108: 3433 fields; matched.
  - C109: 3433 fields; matched.
  - C110: 3433 fields; matched.
  - C111: 3433 fields; matched.
  - C112: 3433 fields; matched.
  - C113: 3433 fields; matched.
  - C114: 3433 fields; matched.
  - C115: 3433 fields; matched.
  - C116: 3433 fields; matched.
  - C117: 3433 fields; matched.
  - C118: 3433 fields; matched.
  - C119: 3433 fields; matched.
  - C120: 3433 fields; matched.
  - T2: 3419 fields; matched.
  - T3: 3419 fields; matched.
  - F0: 3419 fields; matched.
  - L0: 3402 fields; matched.
  - S0: 3402 fields; matched.
  - T1: 3402 fields; matched.
  - C1: 3402 fields; matched.
  - T2: 3402 fields; matched.
  - C2: 3402 fields; matched.
  - T3: 3402 fields; matched.
  - C3: 3402 fields; matched.
  - C4: 3402 fields; matched.
  - C5: 3402 fields; matched.
  - T2: 3402 fields; matched.
  - T3: 3402 fields; matched.
  - F0: 3402 fields; matched.
  - L0: 3402 fields; matched.
  - S0: 3402 fields; matched.
  - T1: 3401 fields; matched.
  - C1: 3402 fields; matched.
  - T2: 3418 fields; matched.
  - C2: 3419 fields; matched.
  - T3: 3467 fields; matched.
  - T4: 3467 fields; matched.
  - C3: 3468 fields; matched.
  - C4: 3468 fields; matched.
  - C5: 3468 fields; matched.
  - C6: 3468 fields; matched.
  - T2: 3437 fields; matched.
  - T3: 3401 fields; matched.
  - T4: 3437 fields; matched.
  - T5: 3401 fields; matched.
  - F0: 3402 fields; matched.
  - L0: 3406 fields; matched.
  - S0: 3406 fields; matched.
  - T1: 3406 fields; matched.
  - C1: 3406 fields; matched.
  - C2: 3406 fields; matched.
  - C3: 3406 fields; matched.
  - C4: 3406 fields; matched.
  - C5: 3406 fields; matched.
  - C6: 3406 fields; matched.
  - T2: 3406 fields; matched.
  - T3: 3406 fields; matched.
  - F0: 3406 fields; matched.
  - L0: 3421 fields; matched.
  - S0: 3421 fields; matched.
  - C1: 3421 fields; matched.
  - C2: 3438 fields; matched.
  - T2: 3438 fields; matched.
  - T3: 3438 fields; matched.
  - F0: 3438 fields; matched.

## Mismatches, limitations, and remaining work

- Known unexplained mismatches in the latest recorded run: **0**. This count does not imply complete coverage; unexplained mismatch triage is still a release gate.

### Mandatory remaining work

- E2-01: complete source-to-shared-engine routine mapping; centralize remaining editor mutations and normalize source inventory scope exclusions.
- E2-02: complete the frozen byte/error boundary matrix for all four formats, including per-field serialization cases, applicable truncation boundaries, returned errors, reset/preservation, and untouched-buffer suffix comparisons. The six-case empty/one-byte-header and 0-3-byte-payload EditorTransferBoard matrix, five-value signed .BRD and nine-field .SAV boundary differentials, .BRD stat counts 0/1/149/150 (10,660 payload bytes matched) and .SAV/.ZZT WorldSave board counts 0/1/99/100 (8 full files / 467,992 bytes matched), strings, Boolean/reserved records, and one shared-script DataLen=-2 alias record (2,025 bytes matched), .SAV Boolean/reserved records, embedded NUL and CP437 00/80/82/FF bytes in all 13 WorldSave strings per .SAV/.ZZT file, including all ten flags, and .SAV/.ZZT stale-tail records covering four strings each (26,465 bytes matched per file), now have D/DP evidence; keep E2-02 open until the remaining frozen matrix passes.
- E2-03: finish lifecycle-transition cases and the exact transition pass gate. Player-abort decisions, accepted-abort boundary (22/22), refused No/Escape aftermath (44/44), the title-P refused-abort/zero-speed-cycle/accepted-abort/return-to-title route (3 checkpoints / 10,242 fields), six edge-callback outcomes (60/60 under service stubs) plus six full production board-edge routes (60/60 through actual BoardChange, serialized BoardClose/Open, call-stack continuation, and BoardEnter), title quit, unsupported-version refusal, empty-file refusal, cancel/retry, and missing-world reload now have partial D/DP evidence; remaining save/return outcomes and the broader successful/refused board/world transition matrix remain mandatory.
- E2-04 through E2-08: close remaining element, OOP, allocator/alias, input/RNG, virtual-cell/text-window, and broader sound producer/timer cases. E2-07 has 29/29 RNG source sites mapped and 28/29 directly verified; GAME.PAS:1699, DOS-time Randomize seeding, and the register-message production mapping remain mandatory. The Centipede aligned-axis branches at ELEMENTS.PAS:205/:208 now have direct D/DP evidence; two of these three remaining sites have integrated-only support under E2-10.
- E2-09: complete editor board/property/stat/object/copy-paste mutations and their direct Pascal comparisons; high-score table byte semantics are shared and directly verified.
- E2-11: after E2-01 through E2-10 close, complete the fresh staging run, repeat heap-sensitive cases, and publish the completion record.

### Non-blocking limitations and optional investigations

- Physical Android device testing, UI rendering, platform audio, and frontend adapters are outside Engine 2.0 scope.
- Allocator reuse, unread destination tails, BIOS time, and physical sound output follow the explicit environment-dependent compatibility contract in ENGINE_2.0_CHECKLIST.md.

## Known discrepancies and unresolved questions

- Short-payload .BRD editor import directly reaches BoardCreate and matches eight selected production board/player fields. A controlled SHORTHD.BRD one-byte 03 EditorTransferBoard run now captures the reopened prior board with visible BoardLen 259 and cleared neighbor links; production matches eight selected state fields, board-name bytes, and all four neighbor values. Prior uncontrolled allocator attempts remain recorded but are not counted. Other allocator histories, untouched suffix behavior, and the broader truncation/error boundary matrix remain open; see tools/compatibility/evidence/2026-11-27-e2-02-short-header-controlled-reopen.md.
- Player element metadata differs: Pascal mutates ElementDefs[4].Character while LibZoo uses a draw callback. Resulting virtual-cell behavior across all animation cases remains to be proven.
- Editor flood-fill and .HI table semantics are now shared and directly compared; placement/paste/stat mutation side effects and other Editor.PAS state changes remain outside the platform-neutral API.
- F05 and F08 each counted 834 Pascal and 835 production identical-value redraws; that one-count same-value output cadence remains classified under the existing poll/render environment rule. In F05 state-transition T3, the cumulative effective-cell counter is Pascal 6003 versus production 6004 even though the complete ordered 6006-write stream and every logical-cycle counter match; this derived counter is excluded only at intermediate T checkpoints in F05/F08 and remains recorded for E2-03 transition acceptance. Undefined and process-pointer bytes follow the checklist contract.
- Title malformed-restore comparison: Pascal World.BoardLen[0] is 319 while LibZoo’s augmented private board buffer is 327. This implementation-specific internal size is excluded from equality; the refusal result and remaining 3,385 comparable world/board/stat/tile fields match, and external .ZZT/.SAV bytes are checked by the serializer suite.
- E2-02 FULLLOAD.PAS directly observed zero-length GetMem pointer presence of 1/0 for missing boards 1/15 in three matching DOSBox-X sessions, while production stores NULL/NULL. Seven deterministic WorldLoad fields match. Original BoardOpen dereferences the zero-length pointer without a length check; opening an absent board was not invoked and its defined compatibility envelope remains unresolved. See tools/compatibility/evidence/2026-11-28-e2-02-pascal-zzt-missing-trailing-boards.md.

## Latest verification record

- Latest full Pascal-runner attempt: exit code 0; Clean Turbo Pascal 5.5/DOSBox-X 2026.10.01 run on published source commit b204b95708cc0d69cac582e2b7106bf678265695 (local 7b3fe1c643e777363364a36699c42141e05ec33c; tree 76b97997d67d1e8dfc3e3bc676f19e3b042d2ba3): 150 direct Pascal sessions (55 standard, 95 standalone), 75/75 configured Pascal-to-production comparisons, and E2-10 F01-F10 (238 checkpoints, 824,821 state fields, 169 logical-cycle snapshots). The .HI high-score verifier matched all 1,590 prefix lengths 0..1,589 and all 2,528,100 resulting table bytes; high-score comparisons total 1,606 with zero differences. The full-load missing-trailing-board case matched seven deterministic WorldLoad fields and all 1,135 on-disk current-board bytes through production WorldSave; GetMem(0) presence remains a separate allocation observation. The 511-byte title-R .SAV refusal matched 3,384/3,386 comparable fields. Serialization, runtime, lifecycle, editor, and integrated checks passed; no unexplained comparable mismatch; full runner exit code 0.
- Latest integrated Pascal differential `E2-10-F10`: exit 0; 24015 snapshot fields, 0 logical sound events, 29 ordered playfield cell writes, 610/610 generated-save stable bytes, and 858/858 loaded-file round-trip stable bytes matched.
- Toolchain: Borland Turbo Pascal 5.5 (TPC.EXE and TURBO.TPL; excluded from repository); DOSBox-X 2026.10.01; executable SHA-256 B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3; external tool, not redistributed.
- Platform build toolchains: Windows: Visual Studio 2022 MSBuild 17.14.19, Windows SDK 10.0.26100.0, x64; CTest 3/3 passed; Android: Gradle 8.11.1 offline; Android NDK 27.2.12479018; arm64-v8a and x86_64.
- Source revision: LibZoo baseline `7fb3e89a8467e66a4b8cbc290c708b9fa5290886`; local LibZoo overlay `e5d2fe7`; Pascal source hashes in the manifest; root Git revision: c5d838c06c46bea9685f15b94dfef55a79a39f51.
- Last completed full Pascal suite exit code: 0; command recorded: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'; exit 0`.
- Run record: [`latest_verification.json`](tools/compatibility/latest_verification.json).

## Recent progress

- E2-07-AC003 remains partial. SoundInitDrumTable direct caller comparison matched all 50 RNG range/value calls and final state words, and all four played patterns (56 frequencies); the hidden drum-5 Data[16] RNG step was also captured. Direct caller inventory is now 26/29, with GAME.PAS:1515, :1564, and :1699 still lacking direct D/DP evidence. Clean suite: 156 Pascal sessions (59 standard, 97 standalone), 81/81 comparisons, F01-F10 (238 checkpoints / 824,821 fields / 169 cycles), exit 0. Runtime suite exit 0. Evidence: tools/compatibility/evidence/2026-11-28-e2-07-sound-drum-rng.md.
- E2-07-AC003 remains partial. Direct DrawPlayerSurroundings caller evidence now covers all seven Random(7) outcomes and matches 77/77 fields; the frozen direct caller inventory is 22/29, with 7 sites still lacking D/DP evidence (two have integrated-only F06/F07 support). Clean suite: 155 direct Pascal sessions (58 standard, 97 standalone), 80/80 comparisons, and F01-F10 (238 checkpoints / 824,821 fields / 169 cycles), exit 0. Runtime compatibility suite exit 0. Evidence: tools/compatibility/evidence/2026-11-28-e2-07-draw-surroundings-rng.md.
- E2-07-AC003 remains partial. Direct caller evidence increased to 21/29 RNG source sites: both aligned-axis Centipede Random(10) branches at ELEMENTS.PAS:205/:208 matched 34/34 numeric fields, with 8 caller sites still lacking direct D/DP evidence and two of those carrying integrated-only E2-10 support. The seeded primitive matched 224/224 draws / 1,344 fields; OOP direction callers matched 66/66; GenerateTransitionTable matched 1,500 coordinates and both final seed words. Clean suite: 154 direct Pascal sessions, 79/79 comparisons, F01-F10 (238 checkpoints / 824,821 fields / 169 cycles), exit 0. Evidence: tools/compatibility/evidence/2026-11-28-e2-07-centipede-aligned-rng.md.
- Platform regression after shared-source commit 29522c73662c1e8b029fff23ba29d5fc01297769: Android CP437/key suite passed; offline Gradle debug and Android-test APK build passed for arm64-v8a/x86_64; Windows Release x64 build and CTest 3/3 passed. No Android device was connected.
- E2-07-AC003 remains partial. The direct Pascal/production RNG vector matched 224/224 draws and 1,344/1,344 numeric fields; the new OOPRND probe matched six OopExecute snapshots / 66 fields for RNDNS, RNDNE, and both RNDP branches. Frozen call-site inventory: 18/29 direct D/DP, 3/29 integrated-only support (credited under E2-10), 11 pending direct. Clean suite: 152 direct Pascal sessions, 77/77 comparisons, F01-F10 (238 checkpoints / 824,821 fields / 169 cycles), exit 0. Evidence: tools/compatibility/evidence/2026-11-28-e2-07-oop-random-directions.md.
- E2-02 missing trailing .ZZT records: direct Pascal WorldLoad and production zoo_world_load match seven deterministic fields; after loading, production zoo_world_save matches the full 1,135-byte Pascal BoardClose file record. An initial probe compared different private/internal record representations and was corrected; no engine change was needed. Pascal GetMem(0) presence was 1/0 for boards 1/15 across three same-setup DOSBox-X sessions, production stores NULL/NULL, and absent-board open remains unverified. Clean 2026-11-28 suite: 150 direct Pascal sessions, 75/75 differentials, F01-F10 (238 checkpoints / 824,821 fields / 169 cycles), exit 0. Frozen inventory remains 54 cases; E2-02 remains partial.
- E2-02 AC002: direct compiled-Pascal WorldSave wrote embedded NUL and CP437 bytes 00/80/82/FF to the world name, all ten flags, current board name, and message for both .ZZT (IsSave=0) and .SAV (IsSave=1). Production matched all 26 string-field instances and 52,930/52,930 file bytes (SHA-256 .ZZT 47c5a657b5c4fb9c04e99ac4fd8a623c79870cd5db9aaf3ba37f0f34ff33cdfa; .SAV 1eddbe003459ab80ff88730f070d03cc4d148b1d7c5be7a0bbe007f427f345d7). The clean run passed 149 direct Pascal sessions and 74/74 direct comparisons; F01-F10 matched 238 checkpoints, 824,821 state fields, and 169 logical cycles. AC002 remains partial; the frozen 54-case inventory is unchanged. Evidence: tools/compatibility/evidence/2026-11-27-e2-02-pascal-zzt-cp437-strings.md.
- E2-02 AC002: direct compiled-Pascal WorldSave ZZT raw Boolean/reserved cases preserved IsSave values 0, 1, 2, and 255 plus seven Keys bytes and 14 reserved bytes; all four 26,465-byte files (105,860 bytes total) match production. The same run rechecked paired SAV files. Clean suite: 149 sessions, 73/73 direct comparisons, F01-F10 at 238 checkpoints / 824,821 fields / 169 cycles. AC002 remains partial and the frozen 54-case inventory is unchanged. Evidence: tools/compatibility/evidence/2026-11-27-e2-02-pascal-zzt-boolean-reserved.md.
- E2-02 AC002: direct compiled-Pascal WorldSave board-count boundaries 0, 1, 99, and 100 passed for both .SAV and .ZZT. Eight complete files and 467,992/467,992 bytes matched production with IsSave=1/0; counts 99/100 contain 100/101 board records. Clean run: 149 direct sessions, 73/73 comparisons, F01-F10 at 238 checkpoints / 824,821 fields / 169 cycles. AC002 remains partial; the frozen 54-case inventory is unchanged. Evidence: tools/compatibility/evidence/2026-11-27-e2-02-pascal-world-board-counts.md.
- E2-02 AC002: direct compiled-Pascal BoardClose stat counts 0, 1, 149, and 150 matched the shared .BRD parser/exporter across complete payloads of 190, 223, 5,107, and 5,140 bytes (10,660 bytes total). Clean run: 149 direct sessions, 72/72 comparisons, F01-F10 at 238 checkpoints / 824,821 fields / 169 cycles. AC002 remains partial; the frozen 54-case inventory is unchanged. Evidence: tools/compatibility/evidence/2026-11-27-e2-02-pascal-brd-stat-counts.md.
- E2-02 AC002: direct compiled-Pascal WorldSave non-save `.ZZT` stale tails passed. ZZTTAIL.ZZT preserves four tails, keeps IsSave=0, and matches all 26,465 production round-trip bytes (SHA-256 6055e1b0b25bf58af0bd197a4a72f01101255b87c742ae2a2dc585e1e95895a0); the paired SAVTAIL.SAV retains IsSave=1 and also matches. Clean suite: 149 sessions, 71/71 comparisons, F01-F10 at 238 checkpoints / 824,821 fields / 169 cycles. AC002 remains partial; the frozen 54-case inventory is unchanged. Evidence: tools/compatibility/evidence/2026-11-27-e2-02-pascal-zzt-stale-tails.md.
- E2-02 AC002: direct compiled-Pascal WorldSave stale short-string tails passed for the world name, flag, current board name, and message. The existing differential compared all 26,465 SAVTAIL.SAV bytes with production (SHA-256 c3cbcc6a858faa7eeee78f7d664256dc1cb9d0f0fc8cdde049a376a076e2686f). Clean run: 149 direct sessions, 71/71 comparisons, F01-F10 at 238 checkpoints / 824,821 fields / 169 cycles; AC002 remains partial and the frozen 54-case inventory is unchanged. Evidence: tools/compatibility/evidence/2026-11-27-e2-02-pascal-sav-stale-tails.md.
- E2-02 AC002: direct compiled-Pascal BoardClose shared-script alias passed on the 2026-11-27 clean run. Board 2 stat 3 aliases board 2 stat 2 (98-byte payload), serializes wire DataLen=-2, and all 2,025 record bytes match the shared .BRD parser/exporter. Clean suite: 149 direct sessions, 71/71 direct comparisons, F01-F10 at 238 checkpoints / 824,821 fields / 169 cycles; AC002 remains partial. Evidence: tools/compatibility/evidence/2026-11-27-e2-02-pascal-brd-datalen-alias.md.
- E2-02 AC002 signed .SAV world-header boundaries passed on eb33726d49b71af239b9024b661bec0bf536bf7d: the existing compiled-Pascal WORLDSAV session emitted five WorldSave files for -32768, -1, 0, 1, and 32767. Production decoded nine signed world-header fields and matched every byte in each 26,465-byte save. The clean suite passed 148 direct Pascal sessions, 67/67 direct comparisons, and F01-F10 at 238 checkpoints / 824,821 fields / 169 cycles; E2-02 remains partial and no acceptance case was added. Evidence: tools/compatibility/evidence/2026-11-27-e2-02-pascal-signed-world-header.md.
- E2-02 AC002 signed .BRD boundaries passed on a21746dd55bd1ba680a5749491be6838c241fc88: the existing compiled-Pascal BOARDENC session emitted five BoardClose files for -32768, -1, 0, 1, and 32767. Production decoded TimeLimitSec plus StepX/StepY/Cycle/Follower/Leader/DataPos for all four stat records and re-emitted each full 289-byte payload byte-for-byte. Clean suite: 148 direct Pascal sessions, 66/66 direct comparisons, F01-F10 at 238 checkpoints / 824,821 fields / 169 cycles; E2-02 remains partial and no acceptance cases were added. Evidence: tools/compatibility/evidence/2026-11-27-e2-02-pascal-signed-brd-boundaries.md.
- E2-02 signed serialization portability fix on e2bbf2d45f535c03b532b309ae6f2eaefd30d6d8: replaced implementation-defined 16/8-bit signed conversions in shared world and .BRD codecs with range-safe Pascal bit interpretation; writers preserve the original wire bytes. Exhaustive production regression passed all 65,536 word patterns and 256 packed-byte patterns. The clean Pascal run passed 148 sessions, 65/65 differentials, and all ten integrated fixtures; runtime, Windows 3/3 CTest, Android compatibility/build, and serializer checks passed. E2-02 AC002 and the blocker remain partial; the frozen inventory did not change. Evidence: tools/compatibility/evidence/2026-11-27-e2-02-portable-signed-serialization.md.
- E2-02-AC003/AC004: controlled one-byte SHORTHD.BRD short-header EditorTransferBoard completed in the original Pascal path using a documented 60,000-byte heap-sink allocation history. Direct output was board 6 41 0 21 47 30 12 259 0 0 0 0; production matched eight selected fields, name bytes, and four neighbors. Clean run: 148 direct Pascal sessions (54 standard/94 standalone), 65/65 differentials, F01-F10 at 238 checkpoints / 824,821 fields / 169 cycles. E2-02 remains partial and the 54-case inventory is unchanged. See tools/compatibility/evidence/2026-11-27-e2-02-short-header-controlled-reopen.md.
- Earlier pre-hook E2-02 checkpoint: BRDXFER used ZZT memory limits and its short-payload differential passed; the corrected one-byte header attempt then timed out without output. This was superseded by the controlled heap-sink D/DP capture in tools/compatibility/evidence/2026-11-27-e2-02-short-header-controlled-reopen.md.
- E2-10-F10: extended the existing malformed-world replay with a pre-fallback state snapshot. Turbo Pascal 5.5 and production matched 3,385/3,385 comparable fields (BoardLen[0] excluded); the clean suite passed 147 sessions, 65/65 differentials, and all ten frozen integrated fixtures. Inventory and corpus totals did not change.
- E2-03-AC001: compiled the original Pascal GameTitleLoop W world-selection route, then P play, one actual paused cycle, and return-to-title; direct Pascal/production replay matched at 3 checkpoints / 10,360 fields. Corrected clean-run totals: 147 direct sessions and 65/65 differentials. E2-10 F01-F10 remain 10/10; the frozen inventory is unchanged and E2-03 remains partial.
- E2-03-AC001: connected BOARDENT direct Pascal captures to two production comparisons. The callback-boundary replay under service stubs matched 60/60 fields; a second replay through actual BoardChange, serialized BoardClose/Open, call-stack continuation, and BoardEnter also matched 60/60. The clean runner passed 146 direct sessions, 64/64 differentials, F01-F10, runtime compatibility, and the first-divergence negative control. External world-file routes and the broader lifecycle matrix remain open; E2-03 stays partial and the frozen inventory is unchanged.
- E2-03-AC001: extended the original GameTitleLoop probe through refused abort, verified zero-speed tick advancement, accepted abort, and return-to-title. The direct Pascal/production replay matched 3 checkpoints / 10,242 fields. The clean run passed 146 direct sessions, 63/63 configured differentials, F01-F10, runtime verification, and the diagnostic negative control; the frozen 54-case inventory remains unchanged and E2-03 stays partial.
- E2-03-AC001: added direct compiled-Pascal refused-abort aftermath captures for N and Escape, each followed through the actual GamePlayLoop zero-speed cycle boundary to accepted exit. Both routes matched production at 44/44 fields total. The clean full runner passed 145 direct sessions, 62/62 configured differentials, and F01-F10; E2-03 remains partial and the frozen 54-case inventory is unchanged.
- E2-03-AC001: added a compiled-Pascal accepted player-abort GamePlayLoop capture and compared the shared-engine exit boundary across 22 fields. The clean full runner exited 0; its direct-session tally is corrected from 140 to 142 to include ABORTLP compile/run. E2-03 remains partial; no case or fixture IDs were added.
- Generalized integrated replay snapshots to live stat counts and unique script owners; the clean Pascal suite passed 84 direct sessions and 43/43 configured differentials. The two-script, three-stat prototype matched 31,158 fields across nine checkpoints. E2-10 remains open at 0/10 fixtures.
- Earlier E2-02 checkpoint (84 direct sessions): short-payload editor transfer matched production; corrected short-header behavior was still unresolved at that time. A later controlled allocator-history direct capture and D/DP comparison is recorded in tools/compatibility/evidence/2026-11-27-e2-02-short-header-controlled-reopen.md.
- Pre-transition prototype checkpoint: the integrated Pascal/production replay matched 31,260 state fields, two sound events / 20 fields, and nine cell writes / 36 fields. The later T1 checkpoint addition is recorded in the latest result.
- Extended the integrated replay with ordered playfield cell writes. After the staged BRDXFER boundary fix, a clean full Pascal runner passed 84 direct sessions and 43/43 comparisons, with zero unexplained mismatches. The prototype remains outside E2-10 required fixtures, which are 0/10 complete.
- Added dynamic L/S/T/C/F replay checkpoints and normalized game-role comparison. The clean Pascal suite passed 84 direct sessions and 43/43 configured differentials; the prototype matched 34,744 fields across ten checkpoints, plus sound and cell-write traces. E2-10 remains at 0/10 required fixtures.
- Added generated .SAV differential capture to the E2-10 prototype. The clean run still passed 84 direct Pascal sessions and 43/43 configured differentials; ten state checkpoints, 34,744 fields, two sound events, nine cell writes, and 565 deterministic save bytes matched. Another 396 fresh-world undefined/pointer bytes are classified; the prototype remains 0/10 required fixtures and Pascal save error outcomes remain open.
- Extended INTEGPRB through a second state transition, same-file .SAV load, and round-trip save. The clean full run passed 84 direct Pascal sessions and 43/43 configured comparisons; 12 checkpoints/41,690 fields matched, WorldLoad=true matched zoo_world_load=0, 565 fresh-world stable bytes and 949 loaded-file bytes matched. Compiling and running the allocator-sensitive replay in separate fresh DOSBox-X sessions standardizes its allocation history. E2-10 remains partial at 0/10 fixtures.
- Added a direct Pascal BoardClose/WorldSave differential at the actual file boundary. The clean full runner passed 84 direct sessions and 44/44 configured comparison invocations; all 25,928 .ZZT bytes matched shared LibZoo output, and the 289-byte board record still round-trips through shared .BRD import/export. E2-02 AC001 remains partial; the four-format fixture manifest and field/error matrix remain open.
- Added a repeatable integrated first-divergence negative control to the clean Pascal runner. On 2026-11-25 the full runner passed 84 direct sessions and 44/44 comparisons; an intentional disposable C1 ammo mismatch was reported at cycle 1 with adjacent-field context, and the original Pascal capture SHA-256 remained unchanged. This verifies diagnostics only and leaves E2-10 at 0/10 fixtures.
- E2-10-F01 DEMO traversal completed in a clean 2026-11-25 run: 12 checkpoints / 41,472 state fields, five ordered cell writes, two right moves across board 1, and 25,241 stable bytes across save/load round-trip; 85 direct Pascal sessions and 45/45 configured comparisons passed; corpus is 1/10.
- E2-10-F02 walls/pushers/Duplicator replay passed in a clean 2026-11-25 run: 12 checkpoints / 42,378 state fields, four sound events, 16 cell writes, stable save comparisons, and zero unexplained differences; 86 direct Pascal sessions and 46/46 configured comparisons passed; the fixed corpus is 2/10.
- Added the frozen E2-10-F03 combat/key/door/pickup replay through the original compiled-Pascal GamePlayLoop and shared production zoo_tick; the normalized input hook is limited to its staged INPUT.PAS compile.
- Clean Pascal verification on ae4b501 passed 87 direct sessions and 47/47 configured differentials; F01-F03 now pass 12-checkpoint integrated comparisons with no unexplained differences.
- F03 matched 41,122 state fields, seven sound events / 186 fields, 664 cell writes / 2,656 fields, 558 stable fresh-save bytes, and 876 stable round-trip bytes; runtime verification passed after harness cleanup.
- F04 completed in the clean 2026-11-25 run at ca271c7: 88 direct Pascal sessions and 48/48 configured differentials passed; the stat-order fixture matched 41,904 fields across 12 checkpoints, five cell writes, 598 stable save bytes, and 962 round-trip bytes. F01-F04 are now 4/10; F05-F10 remain open.
- E2-10-F05 completed in the clean 2026-11-25 run at af5929bf67fc32c1600d90582a98792db4452bcf: 119 direct Pascal sessions and 49/49 configured differentials passed; the neighbor/passage replay matched 51,493 fields across 15 checkpoints, one sound event, 6,006 effective cell changes, 896 stable generated-save bytes, and 1,556 round-trip bytes. The 834/835 same-value redraw count is separately classified under the existing clock/poll cadence contract. The frozen corpus is 5/10; F06-F10 remain open.
- E2-10-F06 passed in a post-fix clean 2026-11-25 runner at 1c39252ba592d90760fdab1acc2a37c46fa0307f: 120 direct Pascal sessions and 50/50 configured differentials passed; the dark-room/torch/Energizer/time-limit death replay matched 126 checkpoints/438,324 fields, four sound events, 3,730 effective cell changes, and all stable save/load bytes. The first-divergence negative control passed in the same run. The frozen corpus is 6/10.
- E2-10-F07 passed in the clean 2026-11-25 runner at 2adbf0bb4021533f0477217003164749921d819f: 121 direct Pascal sessions and 51/51 configured comparisons passed; the positive-speed pause/delayed-input replay matched 13 checkpoints / 44,187 state fields, zero sound events, four effective cell changes, 461 stable fresh-save bytes, and 829 round-trip bytes. Same-value redraw counts matched 3/3. The frozen corpus is 7/10; F08-F10 remain open.
- E2-10-F08 passed in the clean 2026-11-25 runner at 6668babc88d5d53add6f0f1ceb4c1eac12f57dea: 122 direct Pascal sessions and 52/52 comparisons passed. The six-cycle save/restore/world-reload replay matched 17 checkpoints / 58,251 state fields, one sound event, 6,006 effective cell changes, 896 stable generated-save bytes, and 1,562 round-trip bytes. Pascal and production both loaded the .SAV and baseline .ZZT; the F05/F08 redraw cadence difference remains separately classified. The fixed corpus is 8/10; F09-F10 remain pending.
- E2-10-F09 passed in the clean 2026-11-25 runner committed as 080cc69bf2abfa745ecc2ad37b5d27117dba8fc2: corrected ledger count 124 direct Turbo Pascal sessions and 53/53 configured differentials; the real Pascal EditorLoop exported/imported .BRD before GamePlayLoop. The integrated comparison matched 12 checkpoints / 40,788 fields, five cell writes, zero sound events, all 324 .BRD bytes, 750 stable save bytes, and 1,152 round-trip bytes; F10 remains pending (9/10).
- E2-03-AC002 passed in the clean 2026-11-26 run at 80fd8d8915a5ffff3795d478a7d3f598bf8ffb27: nine deterministic schedule rows / 117 fields matched direct compiled Pascal and shared production for TickSpeed 0, 1, 6, and 9 at phases 0 and 5980, plus the four-PIT stall. Existing F07 supplies pause/resume coverage. E2-03 remains open.
- E2-03-AC003 passed in the clean 2026-11-26 run on source commit 41409f7f2b0cc8a4278ebe426bcdccbbc3f8ca47: all ten frozen integrated fixtures passed (238 checkpoints / 824,821 state fields / 169 logical cycles), with 17 sound events and 16,470 ordered effective cell writes matched. F05/F08 T-checkpoint counter boundaries are explicitly classified; per-cycle C counters and global write streams remain exact.
- E2-03-AC001 title lifecycle follow-up passed in the clean 2026-11-26 run at source revision dbf210e2b33b13ff472dbbc1e808e063ed7ebd18: 130/130 direct Pascal sessions and 56/56 differentials. Original GameTitleLoop P and R routes each matched three checkpoints (10,242 P fields; 10,287 R fields), including one real paused gameplay cycle and return-to-title. R consumed the exact 1,649-byte Pascal-generated .SAV. F01-F10 remain 10/10 at 238 checkpoints / 824,821 fields / 169 logical cycles. AC001 remains partial: refusal/cancel/retry, quit/abort, and the remaining successful/refused transition matrix are open.
- E2-03-AC001 title restore refusal passed in the clean 2026-11-26 run at source revision 9b7c24568b6d083ee38376ab78058bb2dd0f6c66: 131/131 direct Pascal sessions and 57/57 configured differentials. Original GameTitleLoop R refused an unsupported-version save; 3,385/3,386 comparable fields matched, and the shared restore path now preserves the source-defined title player cell. F01-F10 remain 10/10 at 238 checkpoints / 824,821 fields / 169 cycles. AC001 remains partial: cancellation, retry, quit/abort, remaining save/return routes, and the consistent transition matrix are open.
- E2-03-AC001 clean rerun on source commit b79bf3dd28ced020d66635191d987dc784b8b08b: direct Pascal title restore cancellation followed by retrying R matched production at four checkpoints / 13,716 state fields using the same Pascal-generated .SAV. Full suite passed 134 direct sessions, 58/58 configured differentials, F01-F10 (238 checkpoints / 824,821 fields / 169 logical cycles), and the runtime suite; AC001 remains partial because quit/abort and the full transition matrix are still open.
- E2-03-AC001 player-abort/title-quit decision follow-up passed in the clean 2026-11-26 run on source revision 8722ef11788369a7e53fe86dd28340205712bd2a: direct Pascal GamePromptEndPlay Yes/No/Escape outcomes at both pause states plus the health-zero path matched shared engine results 7/7; SidebarPromptYesNo title quit Yes/No/Escape matched 3/3. Full runner passed 136 direct sessions, 59/59 configured differentials, F01-F10 (238 checkpoints / 824,821 fields / 169 logical cycles), runtime suite, and first-divergence negative control. AC001 remains partial; E2-10 remains the only closed blocker.
- E2-03-AC001 missing-world reload preservation passed in the clean 2026-11-26 run at source commit de38335ae97cf1eee83c3ebedf9d4a84d4e0b3ac: direct compiled Pascal WorldLoad returned false, shared zoo_world_reload returned ZOO_ERROR_INVAL (-2), and 18 preserved world/board fields matched. Full runner passed 138 direct Pascal sessions and 60 direct differential invocations (59 existing comparisons plus this explicit comparator), F01-F10, runtime checks, and first-divergence negative control. AC001 remains partial because remaining save/return outcomes and the consistent successful/refused transition matrix remain mandatory.
- E2-03 missing backing-world title-P path was rerun in the clean 2026-11-26 suite on source commit 58c01427d7095ec94ecefaec9948cbe42dda1774. The direct Pascal WorldLoad capture returned false; production zoo_world_play returned ZOO_ERROR_INVAL (-2) before play startup; all 18 preserved world/board fields matched. Full run passed 138 direct sessions, 60 direct differentials, F01-F10 (238 checkpoints / 824,821 fields / 169 cycles), runtime checks, and first-divergence negative control. AC001 remains partial; other save/return routes and the consistent success/refusal transition matrix remain mandatory.
- E2-03 successful title-P backing-world reload passed in the clean 2026-11-26 runner: direct Pascal GameTitleLoop P loaded DEMO.ZZT after a title-only setup, and production zoo_world_play reloaded the same bytes; three checkpoints / 10,360 state fields matched through one real paused cycle and return-to-title. Full run passed 139 direct Pascal sessions (54 standard, 85 standalone), 61/61 direct differentials, F01-F10 (238 checkpoints / 824,821 fields / 169 cycles), runtime checks, and the first-divergence negative control. AC001 remains partial because other save/return outcomes and the broader successful/refused transition matrix remain mandatory.
- E2-03-AC001 empty-file refusal passed in the clean 2026-11-26 runner on source revision 4a10f5b33963108128b6b11dae5d1646e0d09979: direct original GameTitleLoop R refusal against an existing zero-byte RESTORE.SAV matched 3,384/3,386 comparable fields; field 2 private board-buffer length and field 16 frontend-consumed InputKeyPressed are excluded. Production returned ZOO_ERROR_INVAL (-2). Full run passed 140 direct sessions, 62/62 differentials, F01-F10, runtime suite, and first-divergence negative control; AC001 remains partial.
- After the clean 140-session Pascal/production run, Android CP437/key verification and debug plus Android-test APK builds passed for arm64-v8a and x86_64; Windows Release x64 build and CTest passed 3/3 after shared-engine commit 4a10f5b33963108128b6b11dae5d1646e0d09979. No Android device test was performed.
- E2-02 AC002: direct Pascal and production byte differentials passed for nine .BRD short-string, raw-length, embedded NUL/CP437, and stale-tail cases; acceptance remains partial.
- E2-02 AC002: direct Pascal and production comparisons passed for raw .BRD Boolean bytes 0/1/2/255 and all 16 Board.Info reserved bytes; acceptance remains partial.
- E2-02 AC002 .SAV Boolean/reserved boundaries passed on b4d6b8c9b3c7769d7b6be52ce61b6393a0b1eac5: the existing compiled-Pascal WORLDSAV session emitted four WorldSave files with raw values 0, 1, 2, and 255 in all seven Keys bytes and IsSave plus a 14-byte reserved pattern. Production read/round-trip matched all 26,465 bytes in each file. Clean suite: 148 direct Pascal sessions, 70/70 direct comparisons, F01-F10 at 238 checkpoints / 824,821 fields / 169 cycles; AC002 remains partial and no acceptance case was added. Evidence: tools/compatibility/evidence/2026-11-27-e2-02-pascal-sav-boolean-reserved.md.
- E2-02 AC002 chained .BRD DataLen alias passed in the clean 2026-11-27 Turbo Pascal 5.5/DOSBox-X run: BoardClose selected the latest earlier shared stat (stat 4 -> stat 3, wire DataLen -3) after the existing stat 3 -> stat 2 (-2) case; both full 2,025-byte records matched production (4,050 bytes total). The frozen 54-case inventory and AC002 partial status are unchanged.
- E2-02 AC002 chained .BRD load topology passed in the clean 2026-11-27 suite: original Pascal BoardOpen and the shared production parser both resolved stats 2/3/4 to one 98-byte script allocation after wire references -2/-3; both complete records matched (4,050 bytes total). Clean runner exited 0 with 149 Pascal sessions, 74/74 comparisons, and F01-F10; the frozen 54-case inventory is unchanged.
- E2-02 short-read matrix passed in the clean 2026-11-27 run on published source commit 07cbb562b392ac53361575210386c80098407062: direct Pascal captured empty/one-byte length reads and declared four-byte payloads with 0-3 bytes present; six original EditorTransferBoard cases passed D/DP state comparisons. Full runner: 149 direct Pascal sessions, 74/74 configured comparisons, F01-F10 at 238 checkpoints / 824,821 fields / 169 cycles, exit 0. The frozen 54-case inventory is unchanged; E2-02 remains partial. Evidence: tools/compatibility/evidence/2026-11-27-e2-02-pascal-brd-truncation-matrix.md.
- E2-02 .SAV header truncation follow-up passed in the clean 2026-11-27 run: direct compiled Pascal GameTitleLoop R rejected a 511-byte RESTORE.SAV; production returned ZOO_ERROR_INVAL (-2), 3,384/3,386 comparable fields matched, and there were zero unexplained differences. The new comparator is the 75th configured differential. The 54-case inventory is unchanged and E2-02 remains partial. Evidence: tools/compatibility/evidence/2026-11-27-e2-02-pascal-sav-short-header.md.
- E2-02 direct .ZZT partial board-length D/DP comparison passed in the clean 2026-11-27 Turbo Pascal 5.5/DOSBox-X run on source commit b617c48eb25969a03add95f887ae0aca1a115b76: SHORTLEN.PAS and shared zoo_world_load matched all six captured values (load=1, BoardCount=15, CurrentBoard=0, IsSave=0, BoardLen[1]=0x0110, data present) using the exact 1,650-byte PARTLEN.ZZT (SHA-256 76ec912c33de4d742133a6f6016270f106295ad86033c9235f029dbdfde6ac5f). Full run: 150 sessions, 75/75 configured comparisons, F01-F10, exit 0. Existing 54-case inventory unchanged; E2-02 remains partial. Evidence: tools/compatibility/evidence/2026-11-27-e2-02-pascal-zzt-partial-length.md.
- E2-02 full .ZZT WorldLoad short-payload D/DP case passed in the clean 2026-11-27 run on published commit ec49c6a17f46cc4c43c7124d7e90ec5c7019abf7: SHORTRD.PAS and shared zoo_world_load matched ten deterministic values using PARTIAL.ZZT (1655 bytes; SHA-256 e682eccedf1bb6dbd4c13a5d53eaf710dd0fb5c19be3eb747f444c32e2f083eb). The allocator-dependent unread tail was excluded. Full runner: 150 direct sessions, 75/75 configured comparisons, F01-F10 (238 checkpoints / 824,821 fields / 169 cycles), exit 0. Existing E2-02-AC001/AC002 only; no blocker or fixture-corpus completion credit. Evidence: tools/compatibility/evidence/2026-11-27-e2-02-pascal-zzt-short-payload.md.
- E2-07: the existing F07 compiled-Pascal replay now directly verifies the GamePlayLoop Random(100) callers at GAME.PAS:1515 and :1564 (CurrentTick 17 and 59) against shared production state. Full clean verification passed on local commit c5618476a04efd47040073cd075521fa108f6bde (published mirror c5d838c06c46bea9685f15b94dfef55a79a39f51): 156 sessions, 81/81 comparisons, F01-F10 / 238 checkpoints / 824,821 state fields / 169 cycles, zero unexplained differences. Direct RNG caller coverage is 28/29; GAME.PAS:1699 and DOS-time Randomize remain open. Evidence: tools/compatibility/evidence/2026-11-28-e2-07-gameplay-rng-callers.md.

Generated by `python tools/compatibility/generate_progress.py`. Do not edit this report manually.
