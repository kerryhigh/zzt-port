# E2-04 DrawPlayerSurroundings current production D/DP recheck

## Result

The current production capture matches the seven existing compiled-Pascal cases: 77/77 RNG fields, 1,736/1,736 ordered cell events, and 6,958/6,958 event fields. Each case emits 248 events without overflow. The direct Pascal files are reused from the 2026-11-29 clean suite; this is one current-production comparator invocation, not a new Pascal session or clean run.

## Differential and setup

Command: node tools/pascal-compat/compare-draw-surroundings-rng.js build/pascal-compat-verification/DRAWRNG.OUT build/pascal-compat-verification/DRAWCEL.OUT build/runtime-compatibility/oop_movement.wasm

Exit code: 0. Output: all seven Random(7) outcomes and final tile fields match, and ordered logical cell writes match including coordinates, attribute bytes, and CP437 bytes. The current production capture invokes zoo_draw_player_surroundings through the shared runtime harness.

Each fixture calls DrawPlayerSurroundings(30,12,1), with the player at (30,12), one empty tile at (31,12), and all other board cells Solid. Source constants TORCH_DX=8, TORCH_DY=5, TORCH_DIST_SQR=50 produce the loop rectangle x=21..39 and y=6..18: 19 by 13, or 247 tile visits. All coordinates pass the board-bound checks. The empty target is drawn an extra time when changed to Breakable, yielding 248 cell events per run. The weighted radius contains 107 cells and excludes 140 of the 247 visited cells.

Seeds 0,1,2,3,4,5,7 produced Random(7) values 0,5,4,2,1,6,3 and target colors 9,14,13,11,10,15,12, respectively.

## Source-mapped outcomes and remaining paths

The branch booleans are not instrumented. S maps controlled coordinates, element definitions, and the recorded Random sequence through the reconstructed Pascal source. The source inventory records only selected fixture paths; it does not treat these seven cases as complete callback coverage.

| Frozen inventory ID | Source path observed in these fixtures | Uncovered route or comparison limit |
| --- | --- | --- |
| E2-04-BR-ELEMENTS-1272 | Outer loop iterates x=21..39 and terminates normally; the cell stream matches 247 visits plus the extra empty-cell draw. | Other x centers/bounds are not covered. |
| E2-04-BR-ELEMENTS-1273 | ix bounds are true for every value 21..39. | False lower/upper board bounds are not covered. |
| E2-04-BR-ELEMENTS-1274 | Inner loop iterates y=6..18 for each in-range x and terminates normally. | Other y centers/bounds are not covered. |
| E2-04-BR-ELEMENTS-1275 | iy bounds are true for every value 6..18. | False lower/upper board bounds are not covered. |
| E2-04-BR-ELEMENTS-1277 | With bombPhase=1, the radial test is true for 107 coordinates and false for 140. | bombPhase<=0 is not tested; predicate booleans are source-mapped. |
| E2-04-BR-ELEMENTS-1278 | bombPhase=1 takes the true arm at every in-radius coordinate. | A non-1 positive phase and the false arm are not tested. |
| E2-04-BR-ELEMENTS-1279 | The tested Player, Solid, and Empty definitions have empty ParamTextName, taking the false route. | Text-bearing Object/Scroll definitions and the OOP send are not tested. |
| E2-04-BR-ELEMENTS-1281 | Not reached: the preceding ParamTextName condition is false for every tested element. | GetStatIdAt>0 and OOP-send recipient behavior are not tested. |
| E2-04-BR-ELEMENTS-1285 | Player is destructible, so its center cell takes the true route; Solid and Empty take the false route. | The DRAWRNG output does not compare health, message, stat, or sound side effects from BoardDamageTile on player stat 0. |
| E2-04-BR-ELEMENTS-1288 | Empty at (31,12) takes the true route and becomes Breakable; Player and Solid cells take the false route. | An initially Breakable target is not tested. |
| E2-04-BR-ELEMENTS-1294 | Not reached because all cases use bombPhase=1. | Phase>1 Breakable-to-Empty behavior is not tested. |

The player-damage route is a source-derived observation from the controlled setup and Pascal source: ElementDefs[E_PLAYER].Destructible is true and BoardDamageTile resolves the player to stat 0. The captured D/DP fields do not establish parity for that route's health, message, stat, or sound effects. This remains a specific evidence gap; no mismatch has been observed and no acceptance case or new mandatory case is added.

## Reproducibility

- Reused direct Pascal outputs: DRAWRNG.OUT, 279 bytes, SHA-256 67d816ab231ac99d29df8ebc467da6b29d2e17cef3d59701c4f700aee85e1005; DRAWCEL.OUT, 21,992 bytes, SHA-256 ab2a9ba4641b9671d9e26a742a300e5c90568c827db0f134640b13c05cdd2f6d.
- Current production capture: build/runtime-compatibility/oop_movement.wasm, 220,899 bytes, SHA-256 7bdb4c2b6e9c6d71c6375cf7ad2c55fe7a54d452b1f3d2692879ff3b301a8e87.
- Clean-run Pascal output source: 2026-11-29-c785d2a-clean-suite. Current production source commit/tree: local ff2ecef7663d84cee403f4d29b021734ef1ab6a0 / 4e64111ffea8955d254ccf5d062990dc911ec011; published mirror 45848243232bb9daba6bf2a97f9ce8ae91d7c9a1 has the same tree.
- ELEMENTS.PAS SHA-256 9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71; GAMEVARS.PAS SHA-256 95f0f75261840f15297465e23a40f7c7df592292c810a53a4faa144ac318e1e0; GAME.PAS SHA-256 38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596.
- zoo_elements.c SHA-256 4eefe794f77c28219ebe4090e39b2ba61173b514808351df88b465e5d3894747; zoo_game.c SHA-256 17757078359757b6de4335da04758d66bd36760e5f4f52e1d82df33cc91275a6.
- DRAWRNG.PAS SHA-256 79f9d87c75e657e05df16f740cf51b75d44b046024b6abe3bc6ad971289dbb79; comparator SHA-256 1b1ef1d824759380796e05b7495539341a78e44c62f01b5592ec4b8b74328af9; runtime harness SHA-256 da62137748ff118c9ea2feea2569027301635be0d4efe905c180b60c75013607.
- Comparator toolchain: Node v22.19.0. Turbo Pascal 5.5 and DOSBox-X 2026.10.01 produced the reused clean-run outputs and were not invoked in this recheck; NDK 27.2.12479018 / Clang 18.0.3 production capture was reused.

Other element inputs, off-board bounds, bomb phases 0 and greater than 1, text-bearing OOP targets, full player-damage state, integrated caller behavior, and comparison with the authentic shipped ZZT.EXE remain open. This recheck adds no Pascal session, runtime-suite rerun, clean-suite credit, integrated fixture, acceptance completion, or blocker closure.
