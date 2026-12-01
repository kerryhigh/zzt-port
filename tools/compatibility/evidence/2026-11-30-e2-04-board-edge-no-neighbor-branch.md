# E2-04 `ElementBoardEdgeTouch` zero-neighbor branch differential

**Result:** the frozen `E2-04-BR-ELEMENTS-1236` false outcome is now exercised and compared. Seven directly compiled-Pascal routes match the production callback boundary (70/70 fields) and the production BoardChange transition replay (70/70 fields). E2-04-AC001 remains partial because the full element/callback inventory is still open.

## Verification command and result

```powershell
.\tools\pascal-compat\verify.ps1 -BoardEdgeOnly -DosboxExecutable 'C:\Users\Kerry\Downloads\MallVR_v0.13.2_Loader\MallVR_v0.13.2_Loader\engine\dosbox-x.exe'
```

Exit code: **0**. The focused mode compiled and ran `BOARDENT.PAS` against the clean reconstructed Pascal units, rebuilt the runtime compatibility suite, and compared the direct output against both production captures. Runtime compatibility suite exit code: **0**. The focused comparator passed one invocation with two scopes: seven callback-boundary routes (70/70 fields) and seven routes through actual production board transition code (70/70 fields).

The direct Pascal output is `build/pascal-compat-board-edge/BOARDENT.OUT`: 558 bytes, SHA-256 `073d3f1b2674d201bf9d174294bb717a7536b8c7a4d63e990c3f0d51e6f90e52`. Its added row is:

```text
edge-no-neighbor board 0 player 30 1 tile 4 delta 0 -1 start 30 1 time 42 paused 0
```

For this route the setup assigns `Board.Info.NeighborBoards[0] := 0`. The observed state preserves board 0, the north-edge player position, movement delta, start position, and board time. Production call counters confirm that this route queues no transition, calls no BoardChange or BoardEnter, and does not draw a transition. The other six rows retain north/south/east/west traversal, blocked rollback, and destination-already-player behavior.

## Evidence classification and interventions

- **D:** one direct Turbo Pascal 5.5 compile/run session on the reconstructed source.
- **DP:** one comparator invocation against two production captures; the 7x10 callback-boundary output and the 7x10 full-transition output each matched all 70 fields.
- **S:** branch identity is assigned by reading the unchanged Pascal condition and controlled probe inputs. The probe does not print an internal predicate bit. The false result is therefore source-routed, while its before/after fields are directly emitted by compiled Pascal and compared to production.
- The Pascal setup explicitly creates deterministic source/destination boards, pins the selected northern neighbor to zero for the new route, sets board time to 42, and invokes the existing Pascal touch callback. `VideoWriteText` is replaced with a no-op only to suppress irrelevant display output. No gameplay routine in the reference engine is modified.
- At the callback boundary the production test controls board-transition services and checks their call counts. The separate full-transition capture uses the actual production BoardChange/BoardClose/BoardOpen/call-stack/stat movement/transition draw/BoardEnter implementation for the routes that request a transition. The no-neighbor route correctly stops before those routines.

## Reproducibility and source provenance

- Turbo Pascal 5.5 `TPC.EXE`: SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`.
- DOSBox-X 2026.10.01: SHA-256 `b8d6a5d0fb7c6c3bb4ce18bb3e306eed77f0865b898e262322ac94c7d11971d3`.
- Reconstructed `ELEMENTS.PAS`: SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Probe `BOARDENT.PAS`: SHA-256 `f10bdebcbe41d7e9a68fc461b374a5faf45bdf6574b02db7cb3f96fa592cd35e`.
- Callback WASM: `build/runtime-compatibility/board_edge.wasm`, 8,636 bytes, SHA-256 `13e1e7dbcf29f76113ce9cf2627ee992b028d2ca1d8f130f962dd542fa418174`.
- Actual-transition WASM: `build/runtime-compatibility/integrated_gameplay.wasm`, 150,056 bytes, SHA-256 `90845fdb140077ca2d3f358520dbd1c11d8b6d18d0385dfe899c908730fc469c`.
- Production source hashes remain unchanged: `zoo_elements.c` `4eefe794f77c28219ebe4090e39b2ba61173b514808351df88b465e5d3894747`; `zoo_game.c` `17757078359757b6de4335da04758d66bd36760e5f4f52e1d82df33cc91275a6`; `zoo_game_io.c` `95394f82d31869cc5fa764fef440ab25683d50e816864dffa8d5039b4b193c4d`.
- Engine production source revision: `bdf4e3eaad6fe8e8c37d88b249343feefe46692e` (tree `4ce175179a1bb7e88854d7fb2db8f8f409a00818`). Probe and harness edits for this run were in the working tree; their file hashes are recorded in `latest_verification.json`'s focused record after publication.

No acceptance ID was added, no clean-suite or E2-10 fixture credit is claimed, and no release blocker is closed by this focused result. The unrelated Android/Windows frontends and shared engine gameplay implementation were not changed.
