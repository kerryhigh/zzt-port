# Engine 2.0 compatibility progress

**Milestone status:** in progress  
**Mandatory blockers closed:** 2/11  
**Most recent focused verification:** 2026-12-01 — `OopFindLabel targeted RESTART special case and recipient lock`; source `25956ffa005152d464d66220fb0920ece069b4be`  
**Last full clean-suite verification:** 2026-11-29 — source `c785d2a46b359879cbfacc6fda45af4d128beb6d`  
**Frozen inventory:** revision `engine-2.0-initial-freeze-correction-1` (acceptance scope frozen 2026-11-24; source-row correction 2026-11-30)  
**Reference source hashes:** [`reference_source_hashes.sha256`](tools/compatibility/reference_source_hashes.sha256)

Counts below are generated from the frozen checklist inventory and the latest recorded verification run. Checklist completion markers do not close a release blocker until the blocker pass gate and clean rerun pass.

## Blocker status

| Blocker | Status | Complete / total acceptance cases | Partial | Pending | Checklist coverage |
|---|---:|---:|---:|---:|---:|
| E2-01 | partial | 1/5 | 1 | 3 | 20.0% |
| E2-02 | partial | 0/5 | 5 | 0 | 0.0% |
| E2-03 | partial | 2/4 | 1 | 1 | 50.0% |
| E2-04 | partial | 0/5 | 3 | 2 | 0.0% |
| E2-05 | partial | 2/5 | 3 | 0 | 40.0% |
| E2-06 | open | 0/5 | 0 | 5 | 0.0% |
| E2-07 | closed | 5/5 | 0 | 0 | 100.0% |
| E2-08 | partial | 2/5 | 2 | 1 | 40.0% |
| E2-09 | partial | 1/5 | 3 | 1 | 20.0% |
| E2-10 | closed | 5/5 | 0 | 0 | 100.0% |
| E2-11 | open | 0/5 | 0 | 5 | 0.0% |

A percentage is shown only for a finite checklist-case denominator. Source enumeration counts are reported separately and are not folded into these percentages.

## Acceptance case status

- Passing/complete: **18**; partial: **18**; pending: **18**; failing: **0**.
- Required evidence classes mapped: **54/54**; D: 42, S: 15, P: 11, DP: 49, I: 10 cases (categories can overlap; required evidence is not a passing result).
- Acceptance cases missing or invalid required evidence classes: **0**; IDs: none.
- Acceptance cases without an evidence classification: **18**; IDs: E2-01-AC003, E2-01-AC004, E2-01-AC005, E2-03-AC004, E2-04-AC004, E2-04-AC005, E2-06-AC001, E2-06-AC002, E2-06-AC003, E2-06-AC004, E2-06-AC005, E2-08-AC005, E2-09-AC001, E2-11-AC001, E2-11-AC002, E2-11-AC003, E2-11-AC004, E2-11-AC005.
- Unclassified source inventory entries: **831**; explicitly excluded adapter/presentation entries: **76**.
- Evidence totals remain separate: D counts compiled-Pascal sessions; DP counts configured direct comparisons; S counts source-derived model rows; P counts recorded production-only regressions; I counts only completed full integrated fixtures.

## Evidence inventory

- Direct compiled-Pascal probe sessions in the last completed full suite: **167** (64 standard programs; 103 standalone sessions).
- Supplemental missing-board `BoardOpen` evidence: **5/5** direct Pascal runs returned under controlled heap fills; the separate Pascal/production control comparison matched **2/2** defined outcomes. Both are outside clean-suite totals; out-of-record heap bytes are excluded, with no acceptance closure.
- Supplemental missing-trailing-board title route: **10278/10278** state fields matched across 3 title/play/return checkpoints; 0 differences. This route starts on complete board 0. The earlier focused capture used DOSBox-X file version 2022.09.0; the same route is included in the latest clean suite as one direct session and one comparison. It adds no E2-10 fixture or acceptance closure. See [`2026-11-28-e2-02-missing-trailing-title-route.md`](tools/compatibility/evidence/2026-11-28-e2-02-missing-trailing-title-route.md).
- Supplemental missing-current-board title route: **36/36** defined fields matched across 3 P/C/T checkpoints; 0 differences. It selects absent CurrentBoard=1, opens the zero-length record, plays one paused cycle, and returns to title. The clean suite includes one direct session and one comparison. Pascal's stale board-name bytes and all out-of-record state are excluded as allocator-dependent. No E2-10 fixture or acceptance status is closed. See [`2026-11-28-e2-02-missing-current-board-title-route.md`](tools/compatibility/evidence/2026-11-28-e2-02-missing-current-board-title-route.md).
- Direct Pascal-to-production differential invocations in the last completed full suite: **87/87** passed; failed: **0**; last complete result: **87/87 configured direct Pascal-to-production comparison invocations passed on local source commit c785d2a46b359879cbfacc6fda45af4d128beb6d (tree 721abc67c9a72ab61b63a7417ff33090bd38416f); includes the ten E2-10 integrated fixtures at 238 checkpoints / 824,821 state fields / 169 logical cycles. Supplemental focused child runs are not double-counted. No unexplained comparable mismatch**.
- Direct Player tick/cell-write differential for E2-08-AC004: **144/144** fields across 18 routes; phase residues **14/14**; result: passed (D+DP; included in the direct suite totals and not counted as an E2-10 fixture). See [`2026-11-28-e2-08-player-tick-draw.md`](tools/compatibility/evidence/2026-11-28-e2-08-player-tick-draw.md).
- E2-08-AC001 capture boundary: scope_classified_not_engine_mismatch; exploratory x<80 trace 145 writes (136 at x>=60), first widened-count divergence 35 versus 5 at T1. Classified as sidebar presentation scope and explicitly excluded from clean-suite totals, acceptance pass counts, and unexplained mismatches. See [`2026-11-28-e2-08-platform-neutral-cell-capture.md`](tools/compatibility/evidence/2026-11-28-e2-08-platform-neutral-cell-capture.md).
- Direct `.HI` Pascal-to-shared-engine byte comparisons: **1606/1606** passed (1 save, 1598 load/reset, 7 insertion cases); source-model rows: **256**.
- Direct `.HI` incomplete-prefix sweep: **1590/1590** lengths (0–1589); **2528100/2528100** table bytes matched; matrix SHA-256 `B084CD783C682E52904A78249DA5C7BD79337303CAB91BC0968BDDB44EF48983`.
- Direct input-buffer differential for E2-07-AC001: **256/256** lengths; **512/512** transitions / 3584 fields; differences: 0; wrapped ring result: passed; `INPUTMAT.OUT` SHA-256 `e295f5a2e375916e174f22b1a8263b934f5410d0c0790a68e339a0474dfc0185` (D+DP; included in existing probe/comparison counts).
- Direct simultaneous-key ordering differential for E2-07-AC005: **5/5** scenarios; **10/10** update checkpoints; **50/50** fields; pre-fix first divergence `delta_y` was resolved (passed; D/DP; no new acceptance IDs).
- Direct player-action differential for E2-07-AC002: **350/350** fields across 16 player-tick cases, 10 prompt cases, and 3 abort-loop paths; differences: 0; F07 support: 13/13 checkpoints and 5/5 cycles (D+DP; focused comparisons are included in direct suite totals, F07 remains counted only in E2-10).
- Direct Turbo Pascal seeded RNG primitive vector for E2-07-AC003: **224/224** draws and **1344/1344** numeric fields matched; call sites source-mapped **29/29**, directly verified **29/29**, with integrated-only **I** support for **0/29** additional sites (credited only under E2-10); pending direct caller evidence **0** (none); `GenerateTransitionTable` directly matched 1500/1500 coordinates plus 2/2 seed words; vector output SHA-256 `300DFDD9F8C62887731B5D5E9DB88FB51F2D3C068CF643CD0FA98D7488B2C980`; acceptance status: complete.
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
- Production-only regression cases: **5**; these remain separate from direct Pascal probes and differentials.
- Integrated replay fixtures: **10/10** complete from [`integrated_replay_fixture_manifest.json`](tools/compatibility/integrated_replay_fixture_manifest.json). Prototype comparisons: 41726 fields across 12 checkpoints; per-cycle checkpoints: present.
- Integrated generated save: **565/565** deterministic byte positions match; 396 positions are classified as uninitialized Pascal padding or process-specific pointers; differing classified values: 327; production result: 0.
- Integrated save reload: compiled Pascal WorldLoad=True; production zoo_world_load=0; round-trip save preserved 949/949 bytes; 12 process-pointer positions classified.
- Serializer suite: Passed in the clean Turbo Pascal runner on published source commit ec49c6a17f46cc4c43c7124d7e90ec5c7019abf7 (local 759c6691db7a2208704cf36e382301ecc8d96e3d); tools/serializer-compat/verify.ps1 exited 0. Exhaustive codec check covered all 65,536 signed words and 256 packed signed bytes; existing .ZZT/.SAV/.BRD fixtures, all 16 DEMO boards, malformed reads, RLE, stale strings, raw Boolean/reserved bytes, stat aliasing, partial board-length reads, and full WorldLoad partial payloads passed. The SHORTRD.PAS comparison matched ten deterministic values; the unread allocator tail is excluded. Full per-field/error-boundary matrix remains open.
- Runtime compatibility suite: Focused production runtime compatibility suite passed on 2026-12-01 during targeted OopFindLabel RESTART D/DP verification; tools/runtime-compat/verify.ps1 exited 0 on source revision 25956ffa005152d464d66220fb0920ece069b4be. This is not a full clean Pascal suite or E2-10 fixture rerun.
- Android CP437/key bridge: Passed after shared-source revision 29522c73662c1e8b029fff23ba29d5fc01297769; powershell -NoProfile -ExecutionPolicy Bypass -File tools/android-compat/verify.ps1 exited 0; all 256 CP437 bytes, colors, blink phases, monochrome mapping, and DOS keyboard mapping passed.
- Android build: Passed on source commit 05d15023eed608a0c4598fcb65456294ce821203; gradlew.bat --gradle-user-home build/gradle-home --no-daemon --offline :app:assembleDebug; exit 0; 38 actionable tasks (7 executed, 31 up-to-date); CMake built arm64-v8a and x86_64. No device test. Non-fatal sandbox metrics-settings permission and Android SDK XML-version warnings did not prevent the build.
- Windows build/CTest: Passed on source commit 05d15023eed608a0c4598fcb65456294ce821203; powershell -NoProfile -ExecutionPolicy Bypass -File windows/build.ps1; exit 0; Release x64 targets built; CTest 3/3 passed: Win32 engine I/O/80x25, sharp-bilinear integer/fractional scaling, and Pascal drum timing.

## Frozen source inventory

| Inventory | Cases | Classified with D/S/P/DP/I | Explicitly excluded | Unclassified |
|---|---:|---:|---:|---:|
| Pascal routines | 223 | 62 | 5 | 156 |
| Element callback routines | 58 | 58 | 0 | 0 |
| Pascal branch sites | 991 | 378 | 47 | 566 |
| OOP words and aliases | 122 | 110 | 12 | 0 |
| OOP parser error paths | 9 | 9 | 0 | 0 |
| Serialized fields | 87 | 0 | 0 | 87 |
| RNG call sites | 29 | 29 | 0 | 0 |
| Editor routines requiring scope/mutation mapping | 27 | 3 | 2 | 22 |
| Input paths requiring core/adapter mapping | 11 | 1 | 10 | 0 |

Total unclassified source inventory entries: **831**; explicitly excluded: **76**. Source locations, routine-to-production candidates, callback branches, parser words, serialized fields, RNG sites, editor procedures, and input routines are kept as explicit acceptance records; an empty test mapping is not treated as coverage.
- E2-05 finite OOP token/error inventory: 122 token rows include 42 normalized element names, 12 explicit empty-name element exclusions, 7 colors, and 3 special #BIND selectors. All 9 OopError call sites are enumerated; 0 still lack both direct Pascal and direct production-comparison evidence. #BIND SELF is S+D+DP+P; direct differential passed (1/1 SELF cases, 3/3 fields). This correction adds no acceptance case or blocker. See [inventory evidence](tools/compatibility/evidence/2026-11-30-e2-05-oop-dynamic-token-inventory.md).
- E2-05 OOP subinventory evidence (overlapping D/S/P/DP/I classes): 122/122 token rows have both D and DP; 122/122 have S source mapping; 7/122 have P production-only regression evidence; 6/6 alias groups have both D and DP; 9/9 parser error paths have both D and DP. These source-inventory rows are subinventory counts, not top-level checklist acceptance closures.
- E2-05 OOP executable Pascal branch inventory: **161/178** source branch rows have direct-Pascal plus production-comparison evidence; 17 executable rows still lack D+DP mapping; 7 comment/string rows are excluded. A mapped row records exercised route evidence, not exhaustive truth-table coverage for every compound predicate.
- Pascal branch lexical audit: **954** executable branch lines; **37** frozen non-code branch records excluded (comments: 29; string literals: 8); unclassified: **0**; excluded without a comment/string token: **0**; missing executable records: **0**; duplicate locations: **0**. This is source inventory accounting, not gameplay coverage.

## Per-cycle integrated replay

- Required fixtures: 10 (fixed by `e2-10-required-fixtures-v1`).
- Completed fixtures: 10/10; completed IDs: E2-10-F01, E2-10-F02, E2-10-F03, E2-10-F04, E2-10-F05, E2-10-F06, E2-10-F07, E2-10-F08, E2-10-F09, E2-10-F10; pending IDs: none.
- Logical-cycle snapshots in the latest verification record: 169/169 matched across 587560 state-field comparisons.
- Prototype: INTEGPRB: six zero-speed cycles with L0/S0/T1/C1-C6/T2-save/T3-reload/F0 checkpoints; same-Pascal-file load and round-trip save; not one of the ten fixtures with 41726 total field comparisons across 12 checkpoints; per-checkpoint counts: variable: 3,476 at L0/S0/T2/T3/F0; 3,478 at T1 and each cycle; this is not counted as a complete E2-10 fixture.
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
- E2-04 through E2-06: close the remaining element, OOP, and allocator/alias cases. E2-08: AC001 capture infrastructure and AC004 Player callback behavior are complete; AC002 broad logical cell/text-window coverage, AC003 the logical sound producer matrix, and AC005 producer inventory/aggregate coverage remain. E2-07 is closed: AC005 completes the frozen input-path accounting and simultaneous keyboard order matrix; all 29/29 RNG call sites and DOS-time Randomize are direct D/DP covered. Integrated-only support remains credited only under E2-10.
- E2-09: complete editor board/property/stat/object/copy-paste mutations and their direct Pascal comparisons; high-score table byte semantics are shared and directly verified.
- E2-11: after E2-01 through E2-10 close, complete the fresh staging run, repeat heap-sensitive cases, and publish the completion record.
- E2-04: compare the repeatable reconstructed-Pascal ColorNames[0] messages against an authentic shipped DOS ZZT.EXE (not yet available), then complete the frozen callback inventory and integrated interaction gate. The direct source/production mismatch is resolved; no E2-04 closure is claimed.

### Non-blocking limitations and optional investigations

- Physical Android device testing, UI rendering, platform audio, and frontend adapters are outside Engine 2.0 scope.
- Allocator reuse, unread destination tails, BIOS time, and physical sound output follow the explicit environment-dependent compatibility contract in ENGINE_2.0_CHECKLIST.md.
- Original DOS joystick port readings and polling latency are hardware/PIT-dependent; only the reconstructed >3 TimerTicks timeout contract is portable. Device calibration, BIOS modifier polling, and DOS blocking input waits are platform input adapters outside the shared-engine requirement.
- Opening an absent zero-length board reads beyond the Pascal serialized allocation. A narrow direct BoardOpen(1)/production zoo_board_open(1) control comparison now matches completion/success and CurrentBoard=1; the five sampled heap values remain outside the portable contract, and the full GameTitleLoop/BoardChange route remains untested.

## Known discrepancies and unresolved questions

- Short-payload .BRD editor import directly reaches BoardCreate and matches eight selected production board/player fields. A controlled SHORTHD.BRD one-byte 03 EditorTransferBoard run now captures the reopened prior board with visible BoardLen 259 and cleared neighbor links; production matches eight selected state fields, board-name bytes, and all four neighbor values. Prior uncontrolled allocator attempts remain recorded but are not counted. Other allocator histories, untouched suffix behavior, and the broader truncation/error boundary matrix remain open; see tools/compatibility/evidence/2026-11-27-e2-02-short-header-controlled-reopen.md.
- Player element metadata representation differs: Pascal mutates ElementDefs[4].Character while LibZoo uses a draw callback. The resulting Player tick glyph and virtual-cell behavior now directly match across 18 routes, all 14 CurrentTick residues, and 144/144 compared fields (E2-08-AC004 complete); broad cell, text-window, and sound coverage remains open under AC002/AC003.
- Editor flood-fill and .HI table semantics are now shared and directly compared; placement/paste/stat mutation side effects and other Editor.PAS state changes remain outside the platform-neutral API.
- F05 and F08 each counted 834 Pascal and 835 production identical-value redraws; that one-count same-value output cadence remains classified under the existing poll/render environment rule. In F05 state-transition T3, the cumulative effective-cell counter is Pascal 6003 versus production 6004 even though the complete ordered 6006-write stream and every logical-cycle counter match; this derived counter is excluded only at intermediate T checkpoints in F05/F08 and remains recorded for E2-03 transition acceptance. Undefined and process-pointer bytes follow the checklist contract.
- Title malformed-restore comparison: Pascal World.BoardLen[0] is 319 while LibZoo’s augmented private board buffer is 327. This implementation-specific internal size is excluded from equality; the refusal result and remaining 3,385 comparable world/board/stat/tile fields match, and external .ZZT/.SAV bytes are checked by the serializer suite.
- E2-02 FULLLOAD.PAS directly observed zero-length GetMem pointer presence of 1/0 for missing boards 1/15 in three matching DOSBox-X sessions, while production stores NULL/NULL. Seven deterministic WorldLoad fields and the complete 1,135-byte current-board record matched. A supplemental D-only MISSOPEN.PAS diagnostic called original BoardOpen(1) in five controlled run-only DOSBox-X 2026.10.01 histories; all returned and set CurrentBoard=1. A separate D/DP control comparator matched only procedure completion/success and CurrentBoard=1 (2/2 outcomes). A W/P replay on the CurrentBoard=0 truncated file matched 10,278 state fields through GameTitleLoop while staying on complete board 0. A second W/P route selected CurrentBoard=1 and opened the missing zero-length board; 36/36 defined world/game fields matched across P/C/T. Its 12-byte stale `Title screen` Pascal board-name tail and all other out-of-record state are allocator-dependent and excluded. The latter route is counted in the latest clean suite, but neither route adds E2-10 credit or closes AC001/AC003/AC004; see tools/compatibility/evidence/2026-11-28-e2-02-missing-current-board-title-route.md.
- The Pascal sidebar is emitted by GAME.PAS::SidebarClearLine as x=60-79 VideoWriteText presentation cells, while LibZoo exposes sidebar state through func_draw_sidebar update flags for the frontend. A temporary widened cell-counter trace therefore compared different capture scopes (T1 count 35 versus 5); it is classified as frontend presentation scope, excluded from clean-suite and unexplained-mismatch totals, and does not demonstrate a shared-engine behavior mismatch. See tools/compatibility/evidence/2026-11-28-e2-08-platform-neutral-cell-capture.md.
- The reconstructed Turbo Pascal 5.5 ColorNames[0] door/key message discrepancy is now reproduced in two fresh DOSBox-X sessions and matches shared production byte-for-byte (17 door branches / 1,054 message fields; two Black-key branches / 126 fields; door callback/sound capture 391/391). The captured 46-byte alias comes from an out-of-range array read and is compiler/link-layout dependent; an authentic shipped ZZT.EXE has not been run, so that original-binary comparison remains an E2-04-AC003 open question, not a current production differential. See tools/compatibility/evidence/2026-11-29-e2-04-black-colorname-alias.md.
- Malformed OOP #CHANGE error paths can continue with uninitialized Pascal local tile bytes after OopParseTile rejects a tile name; observed tile mutations can therefore depend on stack/allocation history. Production initializes these locals to EMPTY to avoid C undefined reads, while preserving earlier successful parses within an execution. The focused 2026-11-30 comparison excludes those mutation values and PIT cursor/duration; stable error/message/timer/script/queued-sound fields match. This is an environment-dependent limitation, not an unexplained comparable mismatch. See tools/compatibility/evidence/2026-11-30-e2-05-oop-errors-differential.md.

## Latest verification record

- Last completed full Pascal-runner record: exit code 0; clean full Pascal/production suite passed.
- Latest integrated Pascal differential `E2-10-F10`: exit 0; 24015 snapshot fields, 0 logical sound events, 29 ordered playfield cell writes, 610/610 generated-save stable bytes, and 858/858 loaded-file round-trip stable bytes matched.
- Toolchain: Borland Turbo Pascal 5.5 (TPC.EXE and TURBO.TPL; excluded from repository); DOSBox-X 2026.10.01; executable SHA-256 B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3; external tool, not redistributed.
- Platform build toolchains: Windows: Visual Studio 2022 MSBuild 17.14.19, Windows SDK 10.0.26100.0, x64; CTest 3/3 passed on current shared-engine source; Android: Gradle 8.11.1 offline; Android NDK 27.2.12479018; arm64-v8a and x86_64.
- Source revision: LibZoo baseline `7fb3e89a8467e66a4b8cbc290c708b9fa5290886`; local LibZoo overlay `e5d2fe7`; Pascal source hashes in the manifest; tested local root revision: `87f4e0fd321018fc5b9747a3f00cef3a22707953`; published GitHub mirror: [`1f19859cfe0275afaffb0644ed67b7e50c9b1f7f`](https://github.com/kerryhigh/zzt-port/commit/1f19859cfe0275afaffb0644ed67b7e50c9b1f7f).
- Last completed full Pascal suite exit code: 0; command recorded: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'; exit 0`.
- Run record: [`latest_verification.json`](tools/compatibility/latest_verification.json).

### Current development attempt

- Focused `ElementStarTick` D/DP comparison: 10/10 routes and 226/226 fields matched.
- Five frozen branch rows have D/DP output plus S route mappings (5/5); internal predicate and push-call values are not emitted. No top-level acceptance IDs changed.
- Direct Pascal sessions 2/2 passed; runtime suite exit 0; focused differential exit 0. No clean-suite, integrated-fixture, or blocker-closure credit.
- Toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2022.09.0; executable SHA-256 b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6; NDK/Clang 27.2.12479018; Android Clang 18.0.3 (runtime harness build); Node v22.19.0; Python 3.13.7.
- Evidence: [`tools/compatibility/evidence/2026-11-30-e2-04-star-tick-branch-matrix.md`](tools/compatibility/evidence/2026-11-30-e2-04-star-tick-branch-matrix.md).

### E2-04 focused callback refresh

- Current shared-build refresh: 9 callbacks, 31/31 focused cases, and 1163/1163 compared fields. Direct Pascal sessions: 18; D/DP comparable comparisons passed: 16/16 (19 invocations, 2 fixture-setup and 1 harness failures); focused runtime-suite runs passed: 17/18. Unexplained engine differences: 0.
| Callback | Focused cases | Compared fields |
| --- | ---: | ---: |
| `ElementBombTouch` | 3/3 | 84/84 |
| `ElementBombTick` | 6/6 | 138/138 |
| `ElementBulletTick` | 11/11 | 352/352 |
| `ElementTorchTouch` | 2/2 | 35/35 |
| `ElementEnergizerTouch` | 3/3 | 484/484 |
| `ElementInvisibleTouch` | 1/1 | 15/15 |
| `ElementForestTouch` | 2/2 | 23/23 |
| `ElementFakeTouch` | 2/2 | 19/19 |
| `ElementWaterTouch` | 1/1 | 13/13 |
- 19 existing callback branch rows received evidence; the newly covered BulletTick rows are `E2-04-BR-ELEMENTS-0349, E2-04-BR-ELEMENTS-0352, E2-04-BR-ELEMENTS-0382, E2-04-BR-ELEMENTS-0384`. Remaining partial callback routes: `Energizer duplicator and board-edge call chains are not separately replayed by the direct callback fixture; source review shows sourceStatId/deltas are ignored and source call paths supply zero, while E2-10-F06 covers a player-origin Energizer route.`.
- Preliminary runtime harness failures: 1; Expanded BulletTick score-path setup left state.func_draw_sidebar null; runtime test harness failed before D/DP comparison. The harness now assigns test_sidebar_update. This is a corrected test fixture setup issue, not an engine mismatch. Initial-state comparison setup failures: 2; Two comparison attempts stopped on fixture setup: the earlier BombTouch destination color differed before callback, and the first Energizer broadcast attempt cleared stat 0 before the message-timer case. Both fixtures were corrected; comparable runs pass. Differential-harness wiring failures: 1; The first expanded Energizer comparator invocation stopped before comparing because energizer_touch_message_output_ptr was missing from test WASM exports. Added that export; both later comparisons pass, including the post-commit run. Latest committed focused run: 3/3 cases, 484/484 fields; runtime exit 0.
- Focused toolchain: Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; Node v22.19.0; Python 3.13.7.
- Tested source `735692f5ad1287416f42009a6266ee360936d7f9` (tree `f4f329d970b76609e81747a3fd23e68e799af9e0`); the equivalent published source tree was available at [`ac15218a23df24517084741d9288842ef90d0f8c`](https://github.com/kerryhigh/zzt-port/commit/ac15218a23df24517084741d9288842ef90d0f8c).
- The focused rerun does not add acceptance IDs, clean-suite credit, integrated replay credit, or blocker closure. See [`2026-11-29-e2-04-touch-producer-refresh.md`](tools/compatibility/evidence/2026-11-29-e2-04-touch-producer-refresh.md) and [`tools/compatibility/evidence/2026-11-29-e2-04-energizer-broadcast.md`](tools/compatibility/evidence/2026-11-29-e2-04-energizer-broadcast.md).

### Supplemental E2-04-AC003 Bear tick differential

- Focused D/DP comparison: 6/6 cases and 86/86 captured integers (80 behavior fields plus 6 route identifiers); direct Pascal sessions 1, D/DP comparisons 1, unexplained differences 0. Runtime P suite exit: 0.
- Tested source revision: `9988aeed21269d229eb49ae0f7cafb6f4d1458d7` (tree `9e58d693f877ea6698885e7c59dd9bb580ba06aa`). Result: passed on committed tested source revision 9988aeed21269d229eb49ae0f7cafb6f4d1458d7. Direct Bear branches still open: none among the six captured routes; remaining coverage: integrated Bear interactions in the E2-10 replay corpus, lethal player attack through this Bear callback path, authentic shipped ZZT.EXE comparison. This probe adds no acceptance ID, clean-suite credit, E2-10 fixture credit, or blocker closure.
- Toolchain: Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X executable FileVersion/ProductVersion 2022.09.0; SHA-256 B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6; Node v22.19.0; Python 3.13.7; Android NDK clang 18.0.3; SHA-256 DCDDC0336730B1053998E305CC41B93614C62209ACB96B4875D44FC3A2B2D522. Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BearTickOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'`.
- Evidence: [`tools/compatibility/evidence/2026-11-29-e2-04-bear-attack-branches.md`](tools/compatibility/evidence/2026-11-29-e2-04-bear-attack-branches.md).

### Supplemental E2-08-AC003 SoundQueue matrix

- Focused direct Pascal/production differential (2026-11-29): 12/12 queue-state cases; 634/634 fields; 538/538 active buffer bytes. Result: passed (D+DP); direct Pascal sessions 1, runtime exit 0, differential exit 0; AC003 remains partial and no E2-10 credit is claimed.
- Tested source commit `b497d1901d005b0a19ce76c2ee933537bdbcc352` (tree `5febea2df4747dcc53eae16f5e8ca769473372a3`); published mirror [`02a211f2447b08002d07a403c9dc186427982d5a`](https://github.com/kerryhigh/zzt-port/commit/02a211f2447b08002d07a403c9dc186427982d5a) (tree `5febea2df4747dcc53eae16f5e8ca769473372a3`).
- Toolchain: Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; Node v22.19.0; Android NDK Clang 18.0.3.
- Evidence: [`tools/compatibility/evidence/2026-11-29-e2-08-sound-queue-matrix.md`](tools/compatibility/evidence/2026-11-29-e2-08-sound-queue-matrix.md).

### Supplemental E2-08-AC003 OOP PLAY producer

- Direct compiled-Pascal/production comparison (2026-11-29): 5/5 producer cases; 50/50 state fields; 22/22 active queue bytes; 72/72 total fields. Result: passed (D+DP); direct Pascal sessions 1, runtime exit 0, differential exit 0. AC003 remains partial and no E2-10 credit is claimed.
- Tested source commit `5a6db5192119397a4c860c99204de53a672ce109` (tree `58da8607345381dea314f0bc175d30f79c5f227a`); published mirror [`383af6e6101ebf81ad95f136e07af5454f662da2`](https://github.com/kerryhigh/zzt-port/commit/383af6e6101ebf81ad95f136e07af5454f662da2) (tree `58da8607345381dea314f0bc175d30f79c5f227a`).
- Toolchain: Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; Node v22.19.0; Android NDK Clang 18.0.3.
- Evidence: [`tools/compatibility/evidence/2026-11-29-e2-08-oop-play-producer.md`](tools/compatibility/evidence/2026-11-29-e2-08-oop-play-producer.md).

### Supplemental E2-08-AC003 OOP SHOOT producer

- Direct compiled-Pascal/production comparison (2026-11-29): 2/2 success/blocked cases; 24/24 state and active-queue fields, including 4 success-cue bytes. Result: passed (D+DP); direct Pascal sessions 1, runtime exit 0, differential exit 0. AC003 remains partial and no E2-10 credit is claimed.
- Tested source commit `7cf16e1a13cdd84badf1d57a5fecc5b7e7bca269` (tree `0c01a84c6a110c177f01fe2f18f4a749bd085709`); published mirror [`81a5dd1abc1a17cb32dd9a6ca8911d8e0c3891c7`](https://github.com/kerryhigh/zzt-port/commit/81a5dd1abc1a17cb32dd9a6ca8911d8e0c3891c7) (tree `0c01a84c6a110c177f01fe2f18f4a749bd085709`).
- Toolchain: Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; Node v22.19.0; Android NDK Clang 18.0.3.
- Evidence: [`tools/compatibility/evidence/2026-11-29-e2-08-oop-shoot-producer.md`](tools/compatibility/evidence/2026-11-29-e2-08-oop-shoot-producer.md).

### Supplemental E2-08-AC003 Bomb-touch producer

- Direct compiled-Pascal/production comparison (2026-11-29): 1/1 activation cases; 22/22 state and sound fields. Result: passed (D+DP); direct Pascal sessions 1, runtime exit 0, differential exit 0. AC003 remains partial and no E2-10 credit is claimed.
- Tested source commit `9d4eb3d7cb7d477051d424ca6d0494fddfe0ffe2` (tree `6d211e29b95e3e745b62347d9e4cf29ae0278b84`); published mirror [`c20c3569b9ecd643b9669cadc25a884ad67161c0`](https://github.com/kerryhigh/zzt-port/commit/c20c3569b9ecd643b9669cadc25a884ad67161c0) (tree `6d211e29b95e3e745b62347d9e4cf29ae0278b84`).
- Toolchain: Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; Node v22.19.0; Python 3.13.7.
- Evidence: [`tools/compatibility/evidence/2026-11-29-e2-08-bomb-touch-producer.md`](tools/compatibility/evidence/2026-11-29-e2-08-bomb-touch-producer.md).

### Supplemental E2-08-AC003 Torch-touch producer

- Direct compiled-Pascal/production comparison (2026-11-29): 2/2 first-use/repeat cases; 35/35 state and sound fields. Result: passed (D+DP); direct Pascal sessions 1, runtime exit 0, differential exit 0. AC003 remains partial and no E2-10 credit is claimed.
- Tested source commit `80674b39221adce318d5fb535ca49b4ff680ce76` (tree `5d2351c6f66287f8c55a4f802c21c4be82d3647d`); published mirror [`60c26cedf3bf72d4a128b3483572c473da449a35`](https://github.com/kerryhigh/zzt-port/commit/60c26cedf3bf72d4a128b3483572c473da449a35) (tree `5d2351c6f66287f8c55a4f802c21c4be82d3647d`).
- Toolchain: Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; Node v22.19.0; Python 3.13.7.
- Evidence: [`tools/compatibility/evidence/2026-11-29-e2-08-torch-touch-producer.md`](tools/compatibility/evidence/2026-11-29-e2-08-torch-touch-producer.md).

### Supplemental E2-08-AC003 Energizer-touch producer

- Direct compiled-Pascal/production comparison (2026-11-29): 3/3 broadcast/first/repeat pickup routes; 484/484 state, message, and sound fields, including 336 logical sound bytes. Result: passed; broadcast, first, and repeat pickup routes match; one earlier export and one fixture reset issue are disclosed (D+DP); direct Pascal sessions 6, runtime exit 0, differential exit 0. This D/DP run is cross-listed under E2-04-AC003 and is not added again to aggregate run totals. AC003 remains partial and no E2-10 credit is claimed.
- Tested source commit `735692f5ad1287416f42009a6266ee360936d7f9` (tree `f4f329d970b76609e81747a3fd23e68e799af9e0`); published mirror [`ac15218a23df24517084741d9288842ef90d0f8c`](https://github.com/kerryhigh/zzt-port/commit/ac15218a23df24517084741d9288842ef90d0f8c) (tree `f4f329d970b76609e81747a3fd23e68e799af9e0`).
- Toolchain: Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; Node v22.19.0; Python 3.13.7.
- First-use evidence: [original probe record](tools/compatibility/evidence/2026-11-29-e2-08-energizer-touch-producer.md); first/repeat differential: [`tools/compatibility/evidence/2026-11-29-e2-04-energizer-broadcast.md`](tools/compatibility/evidence/2026-11-29-e2-04-energizer-broadcast.md).

### Supplemental E2-08-AC003 terrain-touch producers

- Direct compiled-Pascal/production comparison (2026-11-29): 6/6 Invisible/Forest/Fake/Water cases; 70/70 state and sound fields. Result: passed (D+DP); direct Pascal sessions 1, runtime exit 0, differential exit 0. AC003 remains partial and no E2-10 credit is claimed.
- Tested source commit `41ecb7373dfecc2e600a578f48b397511240743e` (tree `07ec66967e92fbafe68fdb5f10f467eef8b76cb0`); published mirror [`7df3cb1c79b466a6d30c3ab2d969347700b339c1`](https://github.com/kerryhigh/zzt-port/commit/7df3cb1c79b466a6d30c3ab2d969347700b339c1) (tree `07ec66967e92fbafe68fdb5f10f467eef8b76cb0`).
- Toolchain: Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; Node v22.19.0; Python 3.13.7.
- Evidence: [`tools/compatibility/evidence/2026-11-29-e2-08-terrain-touch-producers.md`](tools/compatibility/evidence/2026-11-29-e2-08-terrain-touch-producers.md).

### Supplemental E2-08-AC003 bullet-tick sound producer

- Direct compiled-Pascal/production comparison (2026-11-29): 6/6 bullet paths; 132/132 state and sound fields. The three ricochet branches match priority-1 cue bytes [249, 1]; movement, water, and blocked paths stay silent. Result: passed (D+DP); direct Pascal sessions 1, runtime exit 0, differential exit 0. AC003 remains partial and no E2-10 credit is claimed.
- Tested source commit `dc42e3ef4df433dda92e7aba8349149c379c499a` (tree `b235c83ae87b1a8661237777c5e591f35e4ec619`); published mirror [`11da7ae58b371c54fa2959d44708e087a9f620d2`](https://github.com/kerryhigh/zzt-port/commit/11da7ae58b371c54fa2959d44708e087a9f620d2) (tree `b235c83ae87b1a8661237777c5e591f35e4ec619`).
- Toolchain: Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; Node v22.19.0; Python 3.13.7.
- Evidence: [`tools/compatibility/evidence/2026-11-29-e2-08-bullet-tick-sound.md`](tools/compatibility/evidence/2026-11-29-e2-08-bullet-tick-sound.md).

### Supplemental E2-08-AC003 Bomb-tick sound producer

- Direct compiled-Pascal/production comparison (2026-11-29): 6/6 Bomb tick cases; 138/138 captured state and sound fields. Both countdown parity paths match the priority-1 cues [245,1] (odd) and [248,1] (even); the negative byte input wraps to 254 and queues the even-count cue. The isolated warning tick queues the complete six-note priority-1 melody [96,1,80,1,64,1,48,1,32,1,16,1]. Result: passed (D+DP); direct Pascal sessions 2, runtime exit 0, differential exit 0. AC003 remains partial and no E2-10 credit is claimed.
- Tested source commit `cfacfade4072a1f867a810ddcc96a1a235317b8e` (tree `1689d3e14a7fb6ce0655c0e97270888808ff83d2`); published mirror [`0444aabd778189f5d9087130240fb5ff78c8dd5f`](https://github.com/kerryhigh/zzt-port/commit/0444aabd778189f5d9087130240fb5ff78c8dd5f) (tree `1689d3e14a7fb6ce0655c0e97270888808ff83d2`).
- Toolchain: Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; Node v22.19.0; Python 3.13.7.
- Evidence: [`tools/compatibility/evidence/2026-11-29-e2-04-bomb-tick-odd-beep.md`](tools/compatibility/evidence/2026-11-29-e2-04-bomb-tick-odd-beep.md).

### Supplemental E2-08-AC003 door-touch sound producer

- Direct compiled-Pascal/production comparison (2026-11-29): 17/17 colored locked/open door routes; 272/272 sound fields; full door callback 391/391 fields. Result: passed_sound_and_full_door_callback_capture (D+DP); runtime exit 0, differential exit 0. E2-08-AC003 remains partial; no E2-10 credit.
- The E2-04 message follow-up matches 1054/1054 door-message fields and 126/126 Black-key-message fields. Its repeatable compiled-Pascal alias is not yet verified against an authentic shipped DOS executable.
- Tested source commit `eafe64c619953a6fafd4fd39b5bfd5ff694158f8` (tree `ed7e7272a4cac272e2c76286d13bf4fef3ef9149`); published mirror [`e95c8bc217ffaa06046b80eb0995d0c4f67fac54`](https://github.com/kerryhigh/zzt-port/commit/e95c8bc217ffaa06046b80eb0995d0c4f67fac54) (tree `ed7e7272a4cac272e2c76286d13bf4fef3ef9149`).
- Toolchain: Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; Node v22.19.0; Python 3.13.7.
- Evidence: [`tools/compatibility/evidence/2026-11-29-e2-08-door-touch-sound.md`](tools/compatibility/evidence/2026-11-29-e2-08-door-touch-sound.md).

## Recent progress (latest 8 recorded entries)

- 2026-12-01 E2-05: fresh direct Pascal/production direction rerun passed 28/28 cases and 420/420 fields; mapped 15 OopParseDirection source branch rows. OOP branch inventory is 16/185 D+DP with 162 executable rows still unclassified. Runtime suite exit 0; no new acceptance ID, integrated fixture, or blocker closure.
- 2026-12-01 E2-05 OOP parser: two focused direct-Pascal runs passed 2/2 and three comparison invocations passed 3/3 for the 2,837-case parser corpus; the pinned-output guard passed on the final run and the production runtime suite exited 0. Mapped 12 existing parser branch rows, reusing direct THEN and direction/error probes for two adjacent sites. OOP branch rows with D+DP are 28/185 (28/178 executable; 150 executable rows still lack D+DP). No acceptance IDs, integrated fixture, clean-suite credit, or blocker closure. Published tree 37aea240138a862e88afac2216a1689d7c2934d1 to kerryhigh/zzt-port; GitHub integration fetch confirmed the report and pinned oracle output blobs.
- 2026-12-01 E2-05: mapped 49 frozen OOP command-dispatch and internal branch rows to already-passing direct Pascal/production evidence. 77/178 executable OOP branch rows now have D+DP route evidence; 101 remain without it. This metadata-only cross-reference added zero probe sessions, differential invocations, integrated fixtures, acceptance cases, or blocker closures. E2-05 remains open. Published as GitHub mirror 8a1cc0261c3175465d66c089103abde101010d24 in kerryhigh/zzt-port; fetch verified all five changed blobs and the exact local tree.
- 2026-12-01 E2-05: mapped 68 frozen OOP subroutine and interpreter branch rows from prior direct Pascal/production evidence; 145/178 executable OOP branch rows now have D+DP route evidence and 33 remain without it. Pinned OOPANY and BINDPROBE direct outputs. No Pascal sessions, differential invocations, integrated fixtures, acceptance closures, or clean-suite credit. E2-05 remains open. Published exact-tree mirror 9846ed52cc1d5cd4b5c04efc7461b4c2dadc311b on kerryhigh/zzt-port main; fetched all eight changed blobs through the GitHub integration.
- 2026-12-01 E2-05: mapped six additional OOP color-search and interpreter entry branches from existing direct Pascal/production evidence. The branch-map note now covers 74 frozen rows; cumulative OOP branch D+DP route evidence is 151/178, with 27 pending. No probes, differential invocations, fixtures, acceptance closures, or clean-suite credit. Published exact-tree mirror 8234528b39bef4d44128f210b612cffd38dcbf02 on kerryhigh/zzt-port main; GitHub connector confirmed five changed blobs.
- 2026-12-01 E2-05: mapped five more OopExecute routes from existing OOPCHAR and OOPFLOW direct Pascal/production outputs. The shared branch-map note now has 79 rows; cumulative D+DP route evidence is 156/178 OOP branches, with 22 pending. No new probe, comparison, fixture, acceptance closure, or clean-suite credit. Published exact-tree mirror 1f19859cfe0275afaffb0644ed67b7e50c9b1f7f on kerryhigh/zzt-port main; all five changed blobs fetched and SHA-verified through the GitHub integration.
- 2026-12-01 E2-05 OopPlaceTile: one fresh direct Turbo Pascal probe and one production differential passed, matching 261/261 cases and 2,088/2,088 fields. Mapped four frozen OOP branch rows; executable branch D+DP routes are now 160/178, with 18 pending. Runtime suite exited 0. No top-level acceptance case, E2-10 fixture, clean-suite, or blocker closure credit; E2-05 remains open.
- 2026-12-01 E2-05 OopFindLabel targeted RESTART: a fresh direct Turbo Pascal probe and real production zoo_oop_send capture matched 2/2 cases and 12/12 fields for unlocked and locked target outcomes. Mapped frozen branch E2-05-BR-OOP-0289; executable branch routes with D+DP are now 161/178, with 17 pending. Runtime suite exited 0. No new acceptance case, integrated fixture, clean-suite, or blocker closure; E2-05 remains open.

## Latest E2-04 focused follow-ups

- `ElementDoorTouch` branch `E2-04-BR-ELEMENTS-1103`: true routes `black-door-gems-257, black-door-gems-513, color-door-key-1-match, color-door-key-2-match, color-door-key-3-match, color-door-key-4-match, color-door-key-5-match, color-door-key-6-match, color-door-key-7-match`; false routes `black-door-gems-1, color-door-key-1-wrong, color-door-key-2-wrong, color-door-key-3-wrong, color-door-key-4-wrong, color-door-key-5-wrong, color-door-key-6-wrong, color-door-key-7-wrong`; no not-reached cases.
- Current production recheck: 1054/1054 message fields, 272/272 sound fields, and 391/391 full callback fields matched across 17/17 routes.
- Direct Pascal output reused from two fresh sessions; two DP comparators passed. AC002 is partial; other touch handlers/interactions remain open. No new acceptance case, clean-suite, integrated-fixture, or blocker-closure credit.
- Evidence: [`tools/compatibility/evidence/2026-11-30-e2-04-door-touch-key-branch.md`](tools/compatibility/evidence/2026-11-30-e2-04-door-touch-key-branch.md).
- `ElementSlimeTick`: five frozen branch rows mapped; the reused direct-Pascal matrix and current production callback match 5/5 cases and 200/200 fields.
- One DP comparator invocation passed; no Pascal session was rerun. Predicate values and loop iterations remain S-derived from controlled cases/source. AC001 remains partial; no new acceptance case, clean-suite, integrated-fixture, or blocker-closure credit. [Evidence](tools/compatibility/evidence/2026-11-30-e2-04-slime-tick-branch-map.md).
- `ElementScrollTick` branch `E2-04-BR-ELEMENTS-1014`: current production matched 256/256 color inputs and 512/512 printed values; source routes cover inputs 0-255.
- One DP comparator invocation passed using reused direct Pascal output; no Pascal session was rerun. Branch outcomes are S-derived, and the capture does not compare BoardDrawTile writes. AC001 remains partial; no new acceptance case, clean-suite, integrated-fixture, or blocker-closure credit. [Evidence](tools/compatibility/evidence/2026-11-30-e2-04-scroll-tick-branch-map.md).
- `ElementBoardEdgeTouch`: seven directly compiled-Pascal routes matched 70/70 callback fields and 70/70 fields through the production board-change path.
- The `NeighborBoards[neighborId] = 0` false route is now included; direct Pascal state plus production call counters match the no-transition result. Branch route assignment remains source-derived. One focused D session and 1 DP invocation passed; runtime suite exit 0. No E2-10 fixture credit; AC001 remains partial. [Evidence](tools/compatibility/evidence/2026-11-30-e2-04-board-edge-no-neighbor-branch.md).
- `ElementMonitorTick` branch `E2-04-BR-ELEMENTS-1499` maps true across 20 key cases and false across 8 cases, including one sticky preexisting exit request; no route is not reached.
- D/DP output was reused (28/28 cases, 84/84 fields); no new Pascal session or differential invocation was run. Predicate-to-route assignment is S-derived, and the current production runtime suite exit was 0. AC001 remains partial with no E2-10 credit. [Evidence](tools/compatibility/evidence/2026-11-30-e2-04-monitor-tick-branch-map.md).
- `ElementStarDraw` branch `E2-04-BR-ELEMENTS-0673`: source routes true `star-15 phase 0, star-14 phase 1`, false `star-15 phase 1, star-15 phase 2, star-15 phase 3, star-14 phase 0, star-14 phase 2, star-14 phase 3, star-255 phase 0`, not reached `none`; current draw matrix 166/166 rows and 512/512 production values matched.
- One DP comparator invocation passed; direct Pascal output reused (0 new Pascal sessions). No unique acceptance cases, clean-suite, integrated-fixture, or blocker-closure credit. [Evidence](tools/compatibility/evidence/2026-11-30-e2-04-star-draw-color-wrap-branch.md).

## Supplemental focused direct runs

- 2026-11-29 E2-04 `[ElementSharkTick]`: D+DP; 1/1 sessions passed; direct differential invocations 1/1 passed; 4/4 cases and 124/124 fields matched; runtime suite exit 0; source `5cf33ddfa86891bffa761311f989b89688b59184`; toolchain: TP 5.5; TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; clang 18.0.3; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-shark-tick-branches.md).
- 2026-11-29 E2-04 `[ElementLionTick]`: D+DP; 1/1 sessions passed; direct differential invocations 1/1 passed; 5/5 cases and 155/155 fields matched; runtime suite exit 0; source `6c3524047df0c0b25e84612684ac4d2e1b4f9a7d`; toolchain: TP 5.5; TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; clang 18.0.3; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-lion-tick-branches.md).
- 2026-11-29 E2-04 `[ElementRuffianTick]`: D+DP; 1/1 sessions passed; direct differential invocations 1/1 passed; 8/8 cases and 272/272 fields matched; runtime suite exit 0; source `4bd17a71d74dae48359bdee4d2d090fcad32c71c`; toolchain: TP 5.5; TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; clang 18.0.3; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-ruffian-tick-branches.md).
- 2026-11-29 E2-04 `[ElementAmmoTouch and ElementGemTouch]`: D+DP; 1/1 sessions passed; direct differential invocations 1/1 passed; 4/4 cases and 76/76 fields matched; runtime suite exit 0; source `9447abca7c045c2cde928433ec8a3fe10895639b`; toolchain: TP 5.5; TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; clang 18.0.3; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-ammo-gem-touch.md).
- 2026-11-29 E2-04 `[ElementAmmoTouch and ElementGemTouch first-use messages]`: D+DP; 2/2 sessions passed; direct differential invocations 2/2 passed; 6/6 cases and 182/182 fields matched; runtime suite exit 0; source `130d6c7e06f133d9cf263ffe804fbfda7bad442b`; toolchain: TP 5.5; TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; clang 18.0.3; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-ammo-gem-touch.md).
- 2026-11-29 E2-04 `[ElementAmmoTouch and ElementGemTouch first-use and repeated pickups]`: D+DP; 2/2 sessions passed; direct differential invocations 2/2 passed; 8/8 cases and 288/288 fields matched; runtime suite exit 0; source `aed8ac06ac6d2eba84d0b346f3c4fdc60786b2ec`; toolchain: TP 5.5; TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; clang 18.0.3; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-ammo-gem-touch.md).
- 2026-11-29 E2-04 `[ElementPlayerTick MaxShots/ammo/Torch message branches]`: D+DP; 1/1 sessions passed; direct differential invocations 1/1 passed; 9/9 cases and 738/738 fields matched; runtime suite exit 0; source `83aca2a6ef94449be9f7fd53a48a2458108684ce`; toolchain: TP 5.5; TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; clang 18.0.3; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-player-message-branches.md).
- 2026-11-29 E2-04 `[ElementPlayerTick movement sound gates]`: D+DP; 1/1 sessions passed; direct differential invocations 1/1 passed; 3/3 cases and 66/66 fields matched; runtime suite exit 0; source `37076e0af8ba1fd70e9a81dd20ced65996f740b4`; toolchain: TP 5.5; TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; clang 18.0.3; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-player-movement-sound.md).
- 2026-11-29 E2-04 `[ElementDefaultTick, ElementDefaultTouch, ElementDefaultDraw]`: D+DP; 1/1 sessions passed; direct differential invocations 1/1 passed; 1/1 cases and 13/13 fields matched; runtime suite exit 0; source `53986ed22d14bd05818142592dc670d29ab816e2`; published [`665a50902cc661288fb76b51ab10335cc8c61893`](https://github.com/kerryhigh/zzt-port/commit/665a50902cc661288fb76b51ab10335cc8c61893); toolchain: TP 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2026.10.01; executable SHA-256 B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3; NDK/Clang 27.2.12479018; clang 18.0.3; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-default-element-callbacks.md).
- 2026-11-29 E2-04 `[ElementObjectTick, ElementObjectTouch (reused D output; fresh DP comparisons)]`: D+DP; no new session; prior oracle use not recorded; direct differential invocations 2/2 passed; 8/8 cases and 68/68 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `53986ed22d14bd05818142592dc670d29ab816e2`; toolchain: TP not recorded; DOSBox-X not recorded; NDK/Clang not recorded; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-object-callback-cross-reference.md).
- 2026-11-29 E2-04 `[DrawPlayerSurroundings, ElementMessageTimerTick (reused D outputs; fresh DP comparisons)]`: D+DP; no new session; prior oracle use not recorded; direct differential invocations 2/2 passed; 14/14 cases and 8643/8643 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `53986ed22d14bd05818142592dc670d29ab816e2`; toolchain: TP not recorded; DOSBox-X not recorded; NDK/Clang not recorded; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-player-draw-message-cross-reference.md).
- 2026-11-29 E2-04 `[ElementCentipedeHeadTick aligned-axis routes (reused D output; fresh DP comparison)]`: D+DP; no new session; prior oracle use not recorded; direct differential invocations 1/1 passed; 2/2 cases and 34/34 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `53986ed22d14bd05818142592dc670d29ab816e2`; toolchain: TP not recorded; DOSBox-X not recorded; NDK/Clang not recorded; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-centipede-head-cross-reference.md).
- 2026-11-29 E2-04 `[ElementCentipedeHeadTick and ElementCentipedeSegmentTick (reused D output; fresh DP comparison)]`: D+DP; no new session; prior oracle use not recorded; direct differential invocations 1/1 passed; 4/4 cases and 152/152 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `53986ed22d14bd05818142592dc670d29ab816e2`; toolchain: TP not recorded; DOSBox-X not recorded; NDK/Clang not recorded; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-centipede-tick-cross-reference.md).
- 2026-11-29 E2-04 `[ElementStarDraw, ElementTransporterDraw, ElementTransporterTick (reused D output; fresh DP comparison)]`: D+DP; no new session; prior oracle use not recorded; direct differential invocations 1/1 passed; 59/59 cases and 290/290 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `53986ed22d14bd05818142592dc670d29ab816e2`; toolchain: TP not recorded; DOSBox-X not recorded; NDK/Clang not recorded; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-star-transporter-draw-cross-reference.md).
- 2026-11-29 E2-04 `[ElementSlimeTick, ElementStarTick, ElementTigerTick, both Conveyor directions/shared tick, ElementDuplicatorTick, ElementPusherTick (reused D outputs; fresh DP comparisons)]`: D+DP; no new session; prior oracle use not recorded; direct differential invocations 5/5 passed; 20/20 cases and 769/769 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `53986ed22d14bd05818142592dc670d29ab816e2`; toolchain: TP 5.5 (output reused from clean run); DOSBox-X 2026.10.01 (output reused from clean run); NDK/Clang not used for this differential; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-slime-star-tiger-conveyor-pusher-duplicator-cross-reference.md).
- 2026-11-29 E2-04 `[ElementBlinkWallTick (reused D output; fresh DP comparison)]`: D+DP; no new session; prior oracle use not recorded; direct differential invocations 1/1 passed; 2/2 cases and 42/42 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `53986ed22d14bd05818142592dc670d29ab816e2`; toolchain: TP 5.5 (output reused from clean run); DOSBox-X 2026.10.01 (output reused from clean run); NDK/Clang not used for this differential; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-blink-wall-tick-cross-reference.md).
- 2026-11-29 E2-04 `[ElementScrollTick (reused D output; fresh DP comparison)]`: D+DP; no new session; prior oracle use not recorded; direct differential invocations 1/1 passed; 256/256 cases and 512/512 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `53986ed22d14bd05818142592dc670d29ab816e2`; toolchain: TP 5.5 (output reused from clean run); DOSBox-X 2026.10.01 (output reused from clean run); NDK/Clang not used for this differential; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-scroll-callback-cross-reference.md).
- 2026-11-29 E2-04 `[ElementScrollTouch (reused D output; fresh DP comparison)]`: D+DP; no new session; prior oracle use not recorded; direct differential invocations 1/1 passed; 2/2 cases and 39128/39128 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `53986ed22d14bd05818142592dc670d29ab816e2`; toolchain: TP 5.5 (output reused from clean run); DOSBox-X 2026.10.01 (output reused from clean run); NDK/Clang not used for this differential; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-scroll-callback-cross-reference.md).
- 2026-11-29 E2-04 `[ElementSpinningGunTick (reused D output; fresh DP comparison)]`: D+DP; no new session; prior oracle use not recorded; direct differential invocations 1/1 passed; 6/6 cases and 72/72 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `53986ed22d14bd05818142592dc670d29ab816e2`; toolchain: TP 5.5 (output reused from clean run); DOSBox-X 2026.10.01 (output reused from clean run); NDK/Clang not used for this differential; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-spinning-gun-tick-cross-reference.md).
- 2026-11-29 E2-04 `[ElementSlimeTouch (DAMAGE.OUT reused; fresh DP comparison)]`: D+DP+P; no new session; prior oracle use not recorded; direct differential invocations 1/1 passed; 1/1 cases and 19/19 fields matched; runtime suite exit 0; source `b29841e8b62962be86e2222d25a5d6402df6f88e`; toolchain: TP 5.5 (direct output reused from clean run); DOSBox-X 2026.10.01 (direct output reused from clean run); NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-slime-touch-differential.md).
- 2026-11-29 E2-04 `[ElementDamagingTouch via E_BEAR mapping (DAMAGE.OUT freshly compiled)]`: D+DP+P; 1/1 sessions passed; direct differential invocations 1/1 passed; 1/1 cases and 20/20 fields matched; runtime suite exit 0; source `cff3f4124016cdb172a56d639f02187121182114`; published [`b40e4170757d3f84dbe5ce761b8775b1635fcf21`](https://github.com/kerryhigh/zzt-port/commit/b40e4170757d3f84dbe5ce761b8775b1635fcf21); toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2022.09.0; executable SHA-256 b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-damaging-touch-differential.md).
- 2026-11-29 E2-04 `[ElementPassageTouch (PASSAGE.OUT freshly compiled)]`: D+DP+P; 1/1 sessions passed; direct differential invocations 1/1 passed; 1/1 cases and 47/47 fields matched; runtime suite exit 0; source `64ac66cf1659967887b60984de06f9ba62372df5`; published [`e0e874944814e508a3d621fe2df846c71fc6e285`](https://github.com/kerryhigh/zzt-port/commit/e0e874944814e508a3d621fe2df846c71fc6e285); toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2022.09.0; executable SHA-256 b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-passage-touch-direct-differential.md).
- 2026-11-29 E2-04 `[ElementTransporterTouch / ElementTransporterMove (TRANSPRT.OUT freshly compiled)]`: D+DP+P+S; 1/1 sessions passed; direct differential invocations 1/1 passed; 4/4 cases and 56/56 fields matched; runtime suite exit 0; source `e6718104e9babfc09abcef1413cbb0a6127a3691`; published [`3258ada05bc63ebe8512e23a84c05c3a9fa1d74f`](https://github.com/kerryhigh/zzt-port/commit/3258ada05bc63ebe8512e23a84c05c3a9fa1d74f); toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2022.09.0; executable SHA-256 b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-transporter-touch-direct-differential.md).
- 2026-11-29 E2-04 `[ElementPushableTouch / ElementPushablePush (PUSHTCH.OUT freshly compiled)]`: D+DP+P; 1/1 sessions passed; direct differential invocations 1/1 passed; 3/3 cases and 123/123 fields matched; runtime suite exit 0; source `1c5a6ab2cb17545c0d88e10f6e4922e9a4907105`; published [`dcd373ae8d206b145f4f8f24ced2705503e8a926`](https://github.com/kerryhigh/zzt-port/commit/dcd373ae8d206b145f4f8f24ced2705503e8a926); toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2022.09.0; executable SHA-256 b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-pushable-touch-direct-differential.md).
- 2026-11-29 E2-04 `[ElementPushableTouch / ElementPushablePush (PUSHTCH.OUT freshly compiled)]`: D+DP+P; 1/1 sessions passed; direct differential invocations 1/1 passed; 7/7 cases and 301/301 fields matched; runtime suite exit 0; source `86162b51916cc12324b4cc638223aab19df7db1a`; published [`57784613fc7761951035910e012c6aa38ea2e717`](https://github.com/kerryhigh/zzt-port/commit/57784613fc7761951035910e012c6aa38ea2e717); toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2022.09.0; executable SHA-256 b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-pushable-slider-axis-differential.md).
- 2026-11-29 E2-04 `[ElementPushablePush -> ElementTransporterMove via Boulder TouchProc (PUSHTCH.OUT freshly compiled)]`: D+DP+P; 1/1 sessions passed; direct differential invocations 1/1 passed; 8/8 cases and 448/448 fields matched; runtime suite exit 0; source `bb2be7167acca2bf84bf9e0ca27191cd3b945e00`; published [`eda27f3c46f3d174979da8d86a74770575365410`](https://github.com/kerryhigh/zzt-port/commit/eda27f3c46f3d174979da8d86a74770575365410); toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2022.09.0; executable SHA-256 b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-pushable-transporter-branch-differential.md).
- 2026-11-29 E2-04 `[ElementPusherDraw (DRAWPRB.OUT freshly compiled)]`: D+DP+P; 1/1 sessions passed; direct differential invocations 1/1 passed; 4/4 cases and 8/8 fields matched; runtime suite exit 0; source `26550f27cdfa1e5cf28f0bae69e741724584e207`; published [`46740605004df663f3467a74ad7ea8eb90844eb1`](https://github.com/kerryhigh/zzt-port/commit/46740605004df663f3467a74ad7ea8eb90844eb1); toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2022.09.0; executable SHA-256 b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-pusher-draw-branches.md).
- 2026-11-29 E2-04 `[ElementDuplicatorDraw (DRAWPRB.OUT freshly compiled)]`: D+DP+P; 1/1 sessions passed; direct differential invocations 1/1 passed; 6/6 cases and 12/12 fields matched; runtime suite exit 0; source `a736e96f7a6384e6e422363403c675f14566707d`; published [`5dc4960f7b75289e44e4031e4c08a26897cfab78`](https://github.com/kerryhigh/zzt-port/commit/5dc4960f7b75289e44e4031e4c08a26897cfab78); toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2022.09.0; executable SHA-256 b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-duplicator-draw-cases.md).
- 2026-11-29 E2-04 `[ElementObjectDraw (DRAWPRB.OUT freshly compiled)]`: D+DP+P; 1/1 sessions passed; direct differential invocations 1/1 passed; 7/7 cases and 14/14 fields matched; runtime suite exit 0; source `ca0358929577ea0c215ad9de9b86baccb84b4881`; published [`3291bc37c2fdf70febe8a992d9a851f5b200fa68`](https://github.com/kerryhigh/zzt-port/commit/3291bc37c2fdf70febe8a992d9a851f5b200fa68); toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2022.09.0; executable SHA-256 b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-object-draw-byte-mapping.md).
- 2026-11-29 E2-04 `[ElementLineDraw (DRAWPRB.OUT freshly compiled)]`: D+DP+P; 1/1 sessions passed; direct differential invocations 1/1 passed; 16/16 cases and 32/32 fields matched; runtime suite exit 0; source `2a06529a13bd05726f1245adabe193ec7703803d`; published [`d90001c7729b06c76ab61777732fb40575100c54`](https://github.com/kerryhigh/zzt-port/commit/d90001c7729b06c76ab61777732fb40575100c54); toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2022.09.0; executable SHA-256 b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-line-draw-masks.md).
- 2026-11-29 E2-04 `[ElementBombDraw (DRAWPRB.OUT freshly compiled)]`: D+DP+P; 1/1 sessions passed; direct differential invocations 1/1 passed; 9/9 cases and 27/27 fields matched; runtime suite exit 0; source `1902cb2c8f2f402e59b68e7064aa597d7ce302f6`; published [`3f0625d204e5308f08b62d7488e194925d73faca`](https://github.com/kerryhigh/zzt-port/commit/3f0625d204e5308f08b62d7488e194925d73faca); toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2022.09.0; executable SHA-256 b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-bomb-draw-byte-boundaries.md).
- 2026-11-29 E2-04 `[ElementSpinningGunDraw and ElementBlinkWallDraw (DRAWPRB.OUT freshly compiled)]`: D+DP+P; 1/1 sessions passed; direct differential invocations 1/1 passed; 17/17 cases and 33/33 fields matched; runtime suite exit 0; source `1a202cee288429799b0e2ce9789b6041d19ba8f9`; published [`0546ccc6e3f2c719aad9cd40aa10d1b1dc20cec5`](https://github.com/kerryhigh/zzt-port/commit/0546ccc6e3f2c719aad9cd40aa10d1b1dc20cec5); toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2022.09.0; executable SHA-256 b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-spinning-blink-draw.md).
- 2026-11-29 E2-04 `[ElementConveyorCWDraw and ElementConveyorCCWDraw (DRAWPRB.OUT freshly compiled)]`: D+DP+P; 1/1 sessions passed; direct differential invocations 1/1 passed; 48/48 cases and 96/96 fields matched; runtime suite exit 0; source `df8731f7bbcca11b65b0cc6c03b9e0add794f75c`; published [`9ecee3c1c2d9af3f52de6f3b44fd7bdcf014869a`](https://github.com/kerryhigh/zzt-port/commit/9ecee3c1c2d9af3f52de6f3b44fd7bdcf014869a); toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2022.09.0; executable SHA-256 b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-29-e2-04-conveyor-draw-cycle-matrix.md).
- 2026-11-30 E2-04 `[ElementMonitorTick (MONPRB.OUT reused from clean direct-Pascal run)]`: D+DP+P; no new session; prior oracle use not recorded; direct differential invocations 1/1 passed; 28/28 cases and 84/84 fields matched; runtime suite exit 0; source `20ff0a3a500c646cd48773449dafbab518272284`; published [`da5ada336045b2c9294542add19bf7f64aa137da`](https://github.com/kerryhigh/zzt-port/commit/da5ada336045b2c9294542add19bf7f64aa137da); toolchain: TP Borland Turbo Pascal 5.5; direct output reused from clean run; DOSBox-X 2026.10.01; direct output reused from clean run; NDK/Clang 27.2.12479018 (Clang runtime harness); Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-monitor-tick-matrix.md).
- 2026-11-30 E2-04 `[ElementBlinkWallTick (BLINKPRB.OUT freshly compiled)]`: D+DP; 1/1 sessions passed; direct differential invocations 1/1 passed; 15/15 cases and 600/600 fields matched; runtime suite exit 0; source `d1f37f58a9b5a61977b2b913a3337c3dbf3af726`; published [`f853710496fc277663f098443a9b4ba2cc2e4f2b`](https://github.com/kerryhigh/zzt-port/commit/f853710496fc277663f098443a9b4ba2cc2e4f2b); toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; Clang 18.0.3 WASM runtime harness; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-blink-wall-tick-matrix.md).
- 2026-11-30 E2-04 `[ElementSpinningGunTick (SPINGUN.OUT freshly compiled)]`: D+DP; 1/1 sessions passed; direct differential invocations 1/1 passed; 7/7 cases and 84/84 fields matched; runtime suite exit 0; source `baf6ffdca247645a2353a8c9342c5b163e469fc0`; toolchain: TP not recorded; DOSBox-X not recorded; NDK/Clang not recorded; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](not recorded).
- 2026-11-30 E2-04 `[ElementCentipedeSegmentTick (CENTIP.OUT freshly compiled)]`: D+DP+S; 1/1 sessions passed; direct differential invocations 1/1 passed; 5/5 cases and 190/190 fields matched; runtime suite exit 0; source `0dfbd35f8ccc33a67c36f0e652a93be31b0caaae`; toolchain: TP Borland Turbo Pascal 5.5; DOSBox-X 2026.10.01; NDK/Clang not recorded; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-centipede-segment-linked.md).
- 2026-11-30 E2-04 `[ElementCentipedeHeadTick player attacks (CENTIA1.OUT/CENTIA2.OUT freshly compiled)]`: D+DP+S; 1/1 sessions passed; direct differential invocations 1/1 passed; 7/7 cases and 356/356 fields matched; runtime suite exit 0; source `9cf767e0d40603af19c30436e84ae1e01fc5de06`; published [`70af9fe38924e9359c8e856d123f030c6d654938`](https://github.com/kerryhigh/zzt-port/commit/70af9fe38924e9359c8e856d123f030c6d654938); toolchain: TP Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; NDK/Clang not used; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-centipede-player-attack.md).
- 2026-11-30 E2-04 `[ElementCentipedeHead P2 random-direction route (CENTIA3.OUT freshly compiled)]`: D+DP+S; 1/1 sessions passed; direct differential invocations 1/1 passed; 8/8 cases and 451/451 fields matched; runtime suite exit 0; source `9f2f1b80c25607ffc14b676014485cd04de5383c`; published [`bab372534c2e26bc91fd9bb9951e92f4a27c50cf`](https://github.com/kerryhigh/zzt-port/commit/bab372534c2e26bc91fd9bb9951e92f4a27c50cf); toolchain: TP Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-centipede-deviance-random.md).
- 2026-11-30 E2-04 `[ElementCentipedeHeadTick]`: D+DP+S; 1/1 sessions passed; direct differential invocations 1/1 passed; 10/10 cases and 541/541 fields matched; runtime suite exit 0; source `56a77d1070ae2e969c434851e9d01e004cf6fc0c`; published [`ecb367a8649814455a113182e302d2805d7ed4c9`](https://github.com/kerryhigh/zzt-port/commit/ecb367a8649814455a113182e302d2805d7ed4c9); toolchain: TP Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-centipede-perpendicular-choices.md).
- 2026-11-30 E2-04 `[ElementCentipedeHeadTick]`: D+DP+S; 1/1 sessions passed; direct differential invocations 1/1 passed; 11/11 cases and 581/581 fields matched; runtime suite exit 0; source `1efaea740fe276bba044ce896481ce7c13281201`; published [`8f943604a2ff90c275b8bc61f8a85adf3e733997`](https://github.com/kerryhigh/zzt-port/commit/8f943604a2ff90c275b8bc61f8a85adf3e733997); toolchain: TP Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-centipede-prior-tile-fallback.md).
- 2026-11-30 E2-04 `[ElementCentipedeHeadTick]`: D+DP+S; 1/1 sessions passed; direct differential invocations 1/1 passed; 12/12 cases and 621/621 fields matched; runtime suite exit 0; source `fc82cc213313a9680635a5deeb21dd9fcb8dbc21`; published [`a9cfc3543a64f0649defeceb8b3b9c84eed88ffa`](https://github.com/kerryhigh/zzt-port/commit/a9cfc3543a64f0649defeceb8b3b9c84eed88ffa); toolchain: TP Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-centipede-detached-tail.md).
- 2026-11-30 E2-04 `[ElementCentipedeHeadTick]`: D+DP+S; 1/1 sessions passed; direct differential invocations 1/1 passed; 14/14 cases and 701/701 fields matched; runtime suite exit 0; source `3c1362ccc8ae7a08d38bb7b34af613e762cae6f7`; published [`7cf0e30f2fe1a7a96010463f045d2e8356eb693c`](https://github.com/kerryhigh/zzt-port/commit/7cf0e30f2fe1a7a96010463f045d2e8356eb693c); toolchain: TP Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-centipede-detached-neighbor-order.md).
- 2026-11-30 E2-04 `[ElementCentipedeHeadTick + ElementCentipedeSegmentTick]`: D+DP; 1/1 sessions passed; direct differential invocations 1/1 passed; 14/14 cases and 701/701 fields matched; runtime suite exit 0; source `4dc5c968b805698e92ec53d55c4182a526c53f6f`; published [`896f414da19d2df34a73e6fdf53d4bedfc09010f`](https://github.com/kerryhigh/zzt-port/commit/896f414da19d2df34a73e6fdf53d4bedfc09010f); toolchain: TP Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-centipede-ordered-video-writes.md).
- 2026-11-30 E2-04 `[ElementConveyorTick + ElementConveyorCWTick + ElementConveyorCCWTick]`: D+DP+S; 1/1 sessions passed; direct differential invocations 1/1 passed; 7/7 cases and 1015/1015 fields matched; runtime suite exit 0; source `cb184f17ac64a0e15686fd51af3008f59b19d8d8`; published [`0c513bdb170ade10b843a384e6deaf1bedc534a2`](https://github.com/kerryhigh/zzt-port/commit/0c513bdb170ade10b843a384e6deaf1bedc534a2); toolchain: TP Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-conveyor-branch-matrix.md).
- 2026-11-30 E2-04 `[ElementDuplicatorTick + ElementPusherTick]`: D+DP+S; 1/1 sessions passed; direct differential invocations 1/1 passed; 10/10 cases and 610/610 fields matched; runtime suite exit 0; source `55c504815585dee5d598ceafb29e7c53660ca281`; published [`885aad3c4e92c7ae388aa547063d70e700f49f7a`](https://github.com/kerryhigh/zzt-port/commit/885aad3c4e92c7ae388aa547063d70e700f49f7a); toolchain: TP Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-duplicator-branch-matrix.md).
- 2026-11-30 E2-04 `[ElementDuplicatorTick + ElementPusherTick]`: D+DP+S; 1/1 sessions passed; direct differential invocations 1/1 passed; 11/11 cases and 671/671 fields matched; runtime suite exit 0; source `c8d6c4d9210394ed5ebfff21e53a9d790b2d44d4`; published [`7ff7f54851f0ced96243b70e51ffb937e457c310`](https://github.com/kerryhigh/zzt-port/commit/7ff7f54851f0ced96243b70e51ffb937e457c310); toolchain: TP Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-duplicator-branch-matrix.md).
- 2026-11-30 E2-04 `[ElementDuplicatorTick + ElementPusherTick]`: D+DP+S; 1/1 sessions passed; direct differential invocations 1/1 passed; 12/12 cases and 732/732 fields matched; runtime suite exit 0; source `ff2ecef7663d84cee403f4d29b021734ef1ab6a0`; published [`45848243232bb9daba6bf2a97f9ce8ae91d7c9a1`](https://github.com/kerryhigh/zzt-port/commit/45848243232bb9daba6bf2a97f9ce8ae91d7c9a1); toolchain: TP Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-duplicator-branch-matrix.md).
- 2026-11-30 E2-04 `[ElementTigerTick]`: D+DP+S; no new session; direct output reused from 2026-11-29-c785d2a-clean-suite; direct differential invocations 1/1 passed; 2/2 cases and 46/46 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ff2ecef7663d84cee403f4d29b021734ef1ab6a0`; published [`45848243232bb9daba6bf2a97f9ce8ae91d7c9a1`](https://github.com/kerryhigh/zzt-port/commit/45848243232bb9daba6bf2a97f9ce8ae91d7c9a1); toolchain: TP not invoked; compiled-Pascal output reused; DOSBox-X not invoked; compiled-Pascal output reused; NDK/Clang 27.2.12479018 / Clang 18.0.3; production capture reused; Node v22.19.0; Python 3.13.7; manifest/report generation only; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-tiger-current-production-recheck.md).
- 2026-11-30 E2-04 `[ElementLionTick]`: D+DP+S; no new session; direct output reused from 2026-11-29-c785d2a-clean-suite; direct differential invocations 1/1 passed; 5/5 cases and 155/155 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ff2ecef7663d84cee403f4d29b021734ef1ab6a0`; published [`45848243232bb9daba6bf2a97f9ce8ae91d7c9a1`](https://github.com/kerryhigh/zzt-port/commit/45848243232bb9daba6bf2a97f9ce8ae91d7c9a1); toolchain: TP not invoked; compiled-Pascal output reused; DOSBox-X not invoked; compiled-Pascal output reused; NDK/Clang 27.2.12479018 / Clang 18.0.3; production capture reused; Node v22.19.0; Python 3.13.7; manifest/report generation only; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-lion-current-production-recheck.md).
- 2026-11-30 E2-04 `[ElementMessageTimerTick]`: D+DP+S; no new session; direct output reused from 2026-11-29-c785d2a-clean-suite; direct differential invocations 1/1 passed; 7/7 cases and 1608/1608 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ff2ecef7663d84cee403f4d29b021734ef1ab6a0`; published [`45848243232bb9daba6bf2a97f9ce8ae91d7c9a1`](https://github.com/kerryhigh/zzt-port/commit/45848243232bb9daba6bf2a97f9ce8ae91d7c9a1); toolchain: TP 5.5; compiled output reused (not invoked); DOSBox-X 2026.10.01; compiled output reused (not invoked); NDK/Clang 27.2.12479018 / Clang 18.0.3; production capture reused; Node v22.19.0; Python 3.13.7; manifest/report generation only; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-message-timer-current-production-recheck.md).
- 2026-11-30 E2-04 `[DrawPlayerSurroundings]`: D+DP+S; no new session; direct output reused from 2026-11-29-c785d2a-clean-suite; direct differential invocations 1/1 passed; 7/7 cases and 7035/7035 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ff2ecef7663d84cee403f4d29b021734ef1ab6a0`; published [`45848243232bb9daba6bf2a97f9ce8ae91d7c9a1`](https://github.com/kerryhigh/zzt-port/commit/45848243232bb9daba6bf2a97f9ce8ae91d7c9a1); toolchain: TP 5.5; compiled output reused (not invoked); DOSBox-X 2026.10.01; compiled output reused (not invoked); NDK/Clang 27.2.12479018 / Clang 18.0.3; production capture reused; Node v22.19.0; Python 3.13.7; manifest/report generation only; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-draw-surroundings-current-production-recheck.md).
- 2026-11-30 E2-04 `[ElementBearTick]`: D+DP+S; no new session; prior oracle use not recorded; direct differential invocations 1/1 passed; 6/6 cases and 86/86 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ff2ecef7663d84cee403f4d29b021734ef1ab6a0`; published [`45848243232bb9daba6bf2a97f9ce8ae91d7c9a1`](https://github.com/kerryhigh/zzt-port/commit/45848243232bb9daba6bf2a97f9ce8ae91d7c9a1); toolchain: TP 5.5; compiled output reused, not invoked; DOSBox-X 2022.09.0; compiled output reused, not invoked; NDK/Clang 27.2.12479018 / Clang 18.0.3; production capture reused; Node v22.19.0; Python 3.13.7; manifest/report generation only; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-bear-current-production-recheck.md).
- 2026-11-30 E2-04 `[ElementSharkTick]`: D+DP+S; no new session; prior oracle use not recorded; direct differential invocations 1/1 passed; 4/4 cases and 124/124 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ff2ecef7663d84cee403f4d29b021734ef1ab6a0`; published [`45848243232bb9daba6bf2a97f9ce8ae91d7c9a1`](https://github.com/kerryhigh/zzt-port/commit/45848243232bb9daba6bf2a97f9ce8ae91d7c9a1); toolchain: TP 5.5; compiled output reused, not invoked; DOSBox-X 2022.09.0; compiled output reused, not invoked; NDK/Clang 27.2.12479018 / Clang 18.0.3; production capture reused; Node v22.19.0; Python 3.13.7; manifest/report generation only; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-shark-current-production-recheck.md).
- 2026-11-30 E2-08 `[SoundClearQueue]`: D+DP; 1/1 sessions passed; direct differential invocations 1/1 passed; 4/4 cases and 32/32 fields matched; runtime suite exit 0; source `e5d2fe7301828a360e467e20ffd88b6c759db5f5`; toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; Android Clang 18.0.3; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-08-sound-clear-queue.md).
- 2026-11-30 E2-08 `[SoundParse]`: D+DP; 1/1 sessions passed; direct differential invocations 1/1 passed; 27/27 cases and 409/409 fields matched; runtime suite exit 0; source `e5d2fe7301828a360e467e20ffd88b6c759db5f5`; published [`310192a37ea76316cc5f548c5cb4bc398b4f862d`](https://github.com/kerryhigh/zzt-port/commit/310192a37ea76316cc5f548c5cb4bc398b4f862d); toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; Android Clang 18.0.3; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-08-sound-parse.md).
- 2026-11-30 E2-04 `[ElementTransporterTouch / ElementTransporterMove]`: D+DP+S; 1/1 sessions passed; direct differential invocations 1/1 passed; 5/5 cases and 62/62 fields matched; runtime suite exit 0; source `e5d2fe7301828a360e467e20ffd88b6c759db5f5`; toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2022.09.0; NDK/Clang 27.2.12479018; Android Clang 18.0.3; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-transporter-same-direction.md).
- 2026-11-30 E2-04 `[ElementStarTick]`: D+DP+S; 2/2 sessions passed; direct differential invocations 1/1 passed; 10/10 cases and 226/226 fields matched; runtime suite exit 0; source `e5d2fe7301828a360e467e20ffd88b6c759db5f5`; toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2022.09.0; executable SHA-256 b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6; NDK/Clang 27.2.12479018; Android Clang 18.0.3 (runtime harness build); Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-04-star-tick-branch-matrix.md).
- 2026-11-30 E2-05 `[OopCheckCondition / zoo_oop_check_condition]`: D+DP+S; no new session; prior oracle use not recorded; direct differential invocations 1/1 passed; 55/55 cases and 55/55 fields matched; runtime suite exit not recorded (reused from prior same-build run; not rerun); source `f1893c5a50c9b35dddf3537d8e8e8eacba6ed5cf`; published [`0b72cd25ddc65394dcbd1cc8c78cff7575f2e114`](https://github.com/kerryhigh/zzt-port/commit/0b72cd25ddc65394dcbd1cc8c78cff7575f2e114); toolchain: TP 5.5 direct oracle reused; no TPC session in this focused recheck; DOSBox-X not recorded; NDK/Clang not recorded; Node v22.19.0; Python not recorded; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-05-oop-condition-word-cross-reference.md).
- 2026-11-30 E2-05 `[OopParseTile / OOP #IF ANY element names]`: D+DP+S; no new session; direct output reused from 2026-11-29-c785d2a-clean-suite; direct differential invocations 1/1 passed; 42/42 cases and 84/84 fields matched; runtime suite exit not recorded (reused from prior same-build run; not rerun); source `f1893c5a50c9b35dddf3537d8e8e8eacba6ed5cf`; toolchain: TP not invoked; direct output reused; DOSBox-X not invoked; direct output reused; NDK/Clang not recorded; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-05-oop-dynamic-token-inventory.md).
- 2026-11-30 E2-05 `[OopIterateStat / OOP #BIND selectors]`: D+DP+S; no new session; direct output reused from 2026-11-29-c785d2a-clean-suite; direct differential invocations 1/1 passed; 5/5 cases and 25/25 fields matched; runtime suite exit not recorded (reused from prior same-build run; not rerun); source `f1893c5a50c9b35dddf3537d8e8e8eacba6ed5cf`; toolchain: TP not invoked; direct output reused; DOSBox-X not invoked; direct output reused; NDK/Clang not recorded; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-05-oop-dynamic-token-inventory.md).
- 2026-11-30 E2-05 `[OopIterateStat / OOP #BIND SELF]`: D+DP+P+S; no new session; direct output reused from 2026-11-29-c785d2a-clean-suite; direct differential invocations 1/1 passed; 2/2 cases and 6/6 fields matched; runtime suite exit 0; source `f3aad350354ad9b59be6de439cb2b626f1eaeb4f`; toolchain: TP not invoked; direct output reused; DOSBox-X not invoked; direct output reused; NDK/Clang 27.2.12479018; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-05-oop-dynamic-token-inventory.md).
- 2026-11-30 E2-05 `[Nine OopError call sites]`: D+DP+S; 2/2 sessions passed; direct differential invocations 1/1 passed; 9/9 cases and 144/144 fields matched; runtime suite exit 0; source `70f4cd3c9bea7a111bce56b99e29bc1c33385f11`; published [`1dae3a650d40ba651a4a84f60e2faed97283384d`](https://github.com/kerryhigh/zzt-port/commit/1dae3a650d40ba651a4a84f60e2faed97283384d); toolchain: TP 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2026.10.01; SHA-256 B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3; NDK/Clang 27.2.12479018; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-05-oop-errors-differential.md).
- 2026-11-30 E2-05 `[OopParseDirection / #WALK direction token dispatch]`: D+DP+S; 2/2 sessions passed; direct differential invocations 1/1 passed; 28/28 cases and 420/420 fields matched; runtime suite exit 0; source `ee2c24537676f906924c4cc7e3ba49effebdec23`; published [`f8fe0bf0743da5c45e19f4a29579f9ae81d61fe7`](https://github.com/kerryhigh/zzt-port/commit/f8fe0bf0743da5c45e19f4a29579f9ae81d61fe7); toolchain: TP 5.5; TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909; DOSBox-X 2026.10.01; SHA-256 B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3; NDK/Clang 27.2.12479018; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-05-oop-directions.md).
- 2026-12-01 E2-05 `[OopExecute / #GIVE, #TAKE, and six counter tokens]`: D+DP+S; no new session; direct output reused from 2026-11-29-c785d2a-clean-suite; direct differential invocations 1/1 passed; 24/24 cases and 72/72 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ee2c24537676f906924c4cc7e3ba49effebdec23`; published [`a165d40fa9f6598076c92bd8d92627e856cad9ed`](https://github.com/kerryhigh/zzt-port/commit/a165d40fa9f6598076c92bd8d92627e856cad9ed); toolchain: TP 5.5 direct output reused; not invoked for this recheck; DOSBox-X not recorded; NDK/Clang not recorded; Node v22.19.0; Python not recorded; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-give-take-counter-cross-reference.md).
- 2026-12-01 E2-05 `[OopExecute / #SET, #CLEAR, #END and flag lookup]`: D+DP+S; no new session; direct output reused from 2026-11-29-c785d2a-clean-suite; direct differential invocations 1/1 passed; 2/2 cases and 427/427 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ee2c24537676f906924c4cc7e3ba49effebdec23`; published [`e6335e01326013b3a0c442a24128d1d1bf009170`](https://github.com/kerryhigh/zzt-port/commit/e6335e01326013b3a0c442a24128d1d1bf009170); toolchain: TP 5.5 direct output reused; not invoked for this recheck; DOSBox-X not recorded; NDK/Clang not recorded; Node v22.19.0; Python not recorded; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-flags-cross-reference.md).
- 2026-12-01 E2-05 `[OopExecute / #CHAR value and same-line cursor behavior]`: D+DP+S; no new session; direct output reused from 2026-11-29-c785d2a-clean-suite; direct differential invocations 1/1 passed; 8/8 cases and 32/32 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ee2c24537676f906924c4cc7e3ba49effebdec23`; published [`6004738e23c8455b3568c5e5e7302b5acd853121`](https://github.com/kerryhigh/zzt-port/commit/6004738e23c8455b3568c5e5e7302b5acd853121); toolchain: TP 5.5 direct output reused; not invoked for this recheck; DOSBox-X 2026.10.01 direct output reused; not invoked for this recheck; NDK/Clang not recorded; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-command-cross-reference.md).
- 2026-12-01 E2-05 `[OopExecute / flow and movement command dispatch]`: D+DP+S; no new session; direct output reused from 2026-11-29-c785d2a-clean-suite; direct differential invocations 1/1 passed; 11/11 cases and 121/121 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ee2c24537676f906924c4cc7e3ba49effebdec23`; published [`6004738e23c8455b3568c5e5e7302b5acd853121`](https://github.com/kerryhigh/zzt-port/commit/6004738e23c8455b3568c5e5e7302b5acd853121); toolchain: TP 5.5 direct output reused; not invoked for this recheck; DOSBox-X 2026.10.01 direct output reused; not invoked for this recheck; NDK/Clang not recorded; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-command-cross-reference.md).
- 2026-12-01 E2-05 `[OopExecute / #CHANGE board-wide tile mutation]`: D+DP+S; no new session; direct output reused from 2026-11-29-c785d2a-clean-suite; direct differential invocations 1/1 passed; 1/1 cases and 3172/3172 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ee2c24537676f906924c4cc7e3ba49effebdec23`; published [`6004738e23c8455b3568c5e5e7302b5acd853121`](https://github.com/kerryhigh/zzt-port/commit/6004738e23c8455b3568c5e5e7302b5acd853121); toolchain: TP 5.5 direct output reused; not invoked for this recheck; DOSBox-X 2026.10.01 direct output reused; not invoked for this recheck; NDK/Clang not recorded; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-command-cross-reference.md).
- 2026-12-01 E2-05 `[OopExecute / invalid #BECOME tile dispatch via OopError matrix]`: D+DP+S; no new session; direct output reused from 2026-11-30-e2-05-oop-error-path-differential; direct differential invocations 1/1 passed; 9/9 cases and 144/144 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ee2c24537676f906924c4cc7e3ba49effebdec23`; published [`b7e0499a7606fe27c1a0a8ca21462f11413f6da6`](https://github.com/kerryhigh/zzt-port/commit/b7e0499a7606fe27c1a0a8ca21462f11413f6da6); toolchain: TP not invoked; direct output reused; DOSBox-X not invoked; direct output reused; NDK/Clang not recorded; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-existing-command-cross-reference.md).
- 2026-12-01 E2-05 `[OopExecute / #BIND selector dispatch]`: D+DP+S; no new session; direct output reused from 2026-11-29-c785d2a-clean-suite; direct differential invocations 1/1 passed; 5/5 cases and 25/25 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ee2c24537676f906924c4cc7e3ba49effebdec23`; published [`b7e0499a7606fe27c1a0a8ca21462f11413f6da6`](https://github.com/kerryhigh/zzt-port/commit/b7e0499a7606fe27c1a0a8ca21462f11413f6da6); toolchain: TP not invoked; direct output reused; DOSBox-X not invoked; direct output reused; NDK/Clang not recorded; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-existing-command-cross-reference.md).
- 2026-12-01 E2-05 `[OopExecute / #IF command dispatch]`: D+DP+S; no new session; direct output reused from 2026-11-29-c785d2a-clean-suite; direct differential invocations 1/1 passed; 55/55 cases and 55/55 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ee2c24537676f906924c4cc7e3ba49effebdec23`; published [`b7e0499a7606fe27c1a0a8ca21462f11413f6da6`](https://github.com/kerryhigh/zzt-port/commit/b7e0499a7606fe27c1a0a8ca21462f11413f6da6); toolchain: TP not invoked; direct output reused; DOSBox-X not invoked; direct output reused; NDK/Clang not recorded; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-existing-command-cross-reference.md).
- 2026-12-01 E2-05 `[OopExecute / #PLAY sound queue dispatch]`: D+DP+S; no new session; direct output reused from 2026-11-29-e2-08-oop-play-sound-differential; direct differential invocations 1/1 passed; 5/5 cases and 72/72 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ee2c24537676f906924c4cc7e3ba49effebdec23`; published [`b7e0499a7606fe27c1a0a8ca21462f11413f6da6`](https://github.com/kerryhigh/zzt-port/commit/b7e0499a7606fe27c1a0a8ca21462f11413f6da6); toolchain: TP not invoked; direct output reused; DOSBox-X not invoked; direct output reused; NDK/Clang not recorded; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-existing-command-cross-reference.md).
- 2026-12-01 E2-05 `[OopExecute / #PUT tile placement dispatch]`: D+DP+S; no new session; direct output reused from 2026-11-29-c785d2a-clean-suite; direct differential invocations 1/1 passed; 8/8 cases and 80/80 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ee2c24537676f906924c4cc7e3ba49effebdec23`; published [`b7e0499a7606fe27c1a0a8ca21462f11413f6da6`](https://github.com/kerryhigh/zzt-port/commit/b7e0499a7606fe27c1a0a8ca21462f11413f6da6); toolchain: TP not invoked; direct output reused; DOSBox-X not invoked; direct output reused; NDK/Clang not recorded; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-existing-command-cross-reference.md).
- 2026-12-01 E2-05 `[OopExecute / #SEND label/event dispatch]`: D+DP+S; no new session; direct output reused from 2026-11-29-c785d2a-clean-suite; direct differential invocations 1/1 passed; 5/5 cases and 13/13 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ee2c24537676f906924c4cc7e3ba49effebdec23`; published [`b7e0499a7606fe27c1a0a8ca21462f11413f6da6`](https://github.com/kerryhigh/zzt-port/commit/b7e0499a7606fe27c1a0a8ca21462f11413f6da6); toolchain: TP not invoked; direct output reused; DOSBox-X not invoked; direct output reused; NDK/Clang not recorded; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-existing-command-cross-reference.md).
- 2026-12-01 E2-05 `[OopExecute / #SHOOT sound branch dispatch]`: D+DP+S; no new session; direct output reused from 2026-11-29-e2-08-oop-shoot-sound-differential; direct differential invocations 1/1 passed; 2/2 cases and 24/24 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ee2c24537676f906924c4cc7e3ba49effebdec23`; published [`b7e0499a7606fe27c1a0a8ca21462f11413f6da6`](https://github.com/kerryhigh/zzt-port/commit/b7e0499a7606fe27c1a0a8ca21462f11413f6da6); toolchain: TP not invoked; direct output reused; DOSBox-X not invoked; direct output reused; NDK/Clang not recorded; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-existing-command-cross-reference.md).
- 2026-12-01 E2-05 `[OopExecute / #WALK direction and seeded random branches]`: D+DP+S; no new session; direct output reused from 2026-11-29-c785d2a-clean-suite; direct differential invocations 2/2 passed; 34/34 cases and 486/486 fields matched; runtime suite exit 0 (reused from prior same-build run; not rerun); source `ee2c24537676f906924c4cc7e3ba49effebdec23`; published [`b7e0499a7606fe27c1a0a8ca21462f11413f6da6`](https://github.com/kerryhigh/zzt-port/commit/b7e0499a7606fe27c1a0a8ca21462f11413f6da6); toolchain: TP not invoked; direct output reused; DOSBox-X not invoked; direct output reused; NDK/Clang not recorded; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-existing-command-cross-reference.md).
- 2026-12-01 E2-05 `[OopExecute / literal #IF THEN separator]`: D+DP+S+P; 1/1 sessions passed; direct differential invocations 1/1 passed; 2/2 cases and 14/14 fields matched; runtime suite exit 0; source `95e0200dc9e16575fab62580a555ea8b410a775e`; published [`91ed0b825da1da7b6a10a98527e5d6da2bd7f234`](https://github.com/kerryhigh/zzt-port/commit/91ed0b825da1da7b6a10a98527e5d6da2bd7f234); toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X 2026.10.01; executable SHA-256 B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3; NDK/Clang not recorded; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-then-and-production-command-cross-reference.md).
- 2026-12-01 E2-05 `[OopExecute / successful #BECOME and #DIE after production stat removal]`: D+DP+S+P; 1/1 sessions passed; direct differential invocations 1/1 passed; 2/2 cases and 14/14 fields matched; runtime suite exit 0; source `922aca8bbbc9e1ea757c98774481ce44af62de3b`; toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X 2026.10.01; executable SHA-256 B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3; NDK/Clang not recorded; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-become-die-and-stat-removal.md).
- 2026-12-01 E2-05 `[OopExecute / #ZAP and #RESTORE marker mutation checkpoints]`: D+DP+S+P; 1/1 sessions passed; direct differential invocations 1/1 passed; 2/2 cases and 116/116 fields matched; runtime suite exit 0; source `55327f8e8d002141e2f5659c6f93a48cd876951e`; published [`4286868a634d2b67b11d234f1cec7e5013962051`](https://github.com/kerryhigh/zzt-port/commit/4286868a634d2b67b11d234f1cec7e5013962051); toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X DOSBox-X 2026.10.01; SHA-256 B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3; NDK/Clang Android NDK 27.2.12479018 Clang 18.0.3; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-zap-restore-differential.md).
- 2026-12-01 E2-05 `[OopExecute / #THROWSTAR FLOW through production BoardShoot]`: D+DP+S+P; 1/1 sessions passed; direct differential invocations 1/1 passed; 3/3 cases and 63/63 fields matched; runtime suite exit 0; source `377a5f3d00096df5abf8268c916830d0410c9976`; toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X DOSBox-X 2026.10.01; SHA-256 B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3; NDK/Clang Android NDK 27.2.12479018 Clang 18.0.3; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-throwstar-differential.md).
- 2026-12-01 E2-05 `[OopParseDirection / direct branch recheck and 15-row source mapping]`: D+DP+S; 1/1 sessions passed; direct differential invocations 1/1 passed; 28/28 cases and 420/420 fields matched; runtime suite exit 0; source `8f1534dcd58943040c4c858da8ce5a5229391f93`; published [`44a75b471b109d37f84456596d498035be4d6694`](https://github.com/kerryhigh/zzt-port/commit/44a75b471b109d37f84456596d498035be4d6694); toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X DOSBox-X 2026.10.01; SHA-256 B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3; NDK/Clang Android NDK 27.2.12479018; Clang 18.0.3; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-11-30-e2-05-oop-directions.md).
- 2026-12-01 E2-05 `[OOP parser/line-reader branch evidence map (2,837 input cases)]`: S+D+DP; 2/2 sessions passed; direct differential invocations 3/3 passed; 2837/2837 cases and field-level totals not emitted by this comparator; runtime suite exit 0; source `aa9142d9664c9ab7d980173f8cf3c4d4994c12d3`; published [`37aea240138a862e88afac2216a1689d7c2934d1`](https://github.com/kerryhigh/zzt-port/commit/37aea240138a862e88afac2216a1689d7c2934d1); toolchain: TP Borland Turbo Pascal 5.5; DOSBox-X DOSBox-X 2026.10.01; NDK/Clang Android NDK 27.2.12479018; Clang 18.0.3; Node v22.19.0; Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-parser-branch-map.md).
- 2026-12-01 E2-05 `[OopPlaceTile / 256 inherited color bytes and placement guards]`: D+DP+S; 1/1 sessions passed; direct differential invocations 1/1 passed; 261/261 cases and 2088/2088 fields matched; runtime suite exit 0; source `b22b26eb75123eeb15237783cee5590a7dcf1226`; toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X 2026.10.01; executable SHA-256 B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3; NDK/Clang not recorded; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-place-tile-differential.md).
- 2026-12-01 E2-05 `[OopFindLabel targeted RESTART special case and recipient lock]`: D+DP+S; 1/1 sessions passed; direct differential invocations 1/1 passed; 2/2 cases and 12/12 fields matched; runtime suite exit 0; source `25956ffa005152d464d66220fb0920ece069b4be`; toolchain: TP Borland Turbo Pascal 5.5; TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X DOSBox-X 2026.10.01; executable SHA-256 B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3; NDK/Clang Android NDK 27.2.12479018; Clang 18.0.3; Node v22.19.0; Python Python 3.13.7; no new acceptance case, integrated fixture, or blocker closure. [evidence](tools/compatibility/evidence/2026-12-01-e2-05-oop-restart-label-differential.md).

Generated by `python tools/compatibility/generate_progress.py`. Do not edit this report manually.
