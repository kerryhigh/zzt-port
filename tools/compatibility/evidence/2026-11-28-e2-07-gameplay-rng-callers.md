# E2-07: GamePlayLoop start and resume RNG callers

This evidence closes the two existing frozen source-call rows `E2-07-RNG-GAME-1515` and `E2-07-RNG-GAME-1564`. It does not add acceptance cases or close E2-07.

## Reference and production sites

- `GAME.PAS:1515`, inside `GamePlayLoop`: `CurrentTick := Random(100);` when the play loop starts. The shared production implementation is `zoo_game_start` at `third_party/libzoo/src/libzoo/zoo_game.c:1007`.
- `GAME.PAS:1564`, inside the paused-player movement/resume path of `GamePlayLoop`: the same `Random(100)` call. The shared production implementation is `zoo_game_tick` at `third_party/libzoo/src/libzoo/zoo_game.c:1206`.
- Untouched reconstructed oracle source: `third_party/reconstruction-of-zzt/SRC/GAME.PAS`, SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.

## Direct compiled-Pascal result

`PAUSEIN.PAS` calls the original compiled `GamePlayLoop` with `RandSeed := 0`, the original `GenerateTransitionTable`, and normalized input tape `RPNNRNNN`. The verifier's staged copy captures full `L0` (before loop start), `S0` (after start), transition, and cycle snapshots. The probe does not replace either `Random` call or alter gameplay semantics.

| Caller | Pascal output point | Seed before | `CurrentTick` | Seed after | Result |
|---|---|---:|---:|---:|---|
| `GAME.PAS:1515` | `L0` → `S0` | 604,981,188 (`18372:9231`) | 17 | 4,084,037,333 (`30421:62317`) | One TP 5.5 `Random(100)` step matched |
| `GAME.PAS:1564` | resume transition `T3` (first `T3` record) | 2,433,820,202 (`9770:37137`), recovered by reversing the captured post-call LCG state | 59 | 777,217,747 (`26323:11859`) | One TP 5.5 `Random(100)` step matched |

The start caller's pre-seed is captured directly at `L0`. The resume caller's immediate pre-seed is not separately sampled; it is derived by inverting the 32-bit multiplier `134775813` from the direct post-call `RandSeed` in the resume `T3` checkpoint. The checker then recomputes the TP 5.5 high-word-modulo-100 result and requires it to equal the compiled Pascal `CurrentTick`. The production differential compares the same `CurrentTick` and both seed words at every checkpoint, including `S0` and the resume `T3`.

Focused rerun output: `build/pascal-compat-verification/INTEGPR.OUT`, 93,098 bytes, SHA-256 `1D06EF50758B805FAD6A15D53E5EAD6A10C559032C235B95A4E154F1D2372006`. It is generated verification output and is not committed.

## Integrated production comparison

F07 ran the actual production game loop and matched the compiled Pascal replay at 13 checkpoints / 44,226 state fields, five logical cycles, four effective cell writes / 16 cell-event fields, and the generated and restored `.SAV` stable bytes. State, cell, and stable-save differences were zero. The direct caller assertions run after the full snapshot differential; the start/resume `CurrentTick` and RNG words therefore match both the compiled Pascal values and shared production engine.

The full clean run passed 156 direct Turbo Pascal 5.5 sessions (59 standard and 97 standalone), 81/81 configured Pascal-to-production comparisons, and F01–F10 (238 checkpoints, 824,821 state fields, 169 logical cycles), with zero unexplained comparable mismatches and runner exit code 0. A focused post-suite F07 rerun also passed, DOSBox-X exited 0, and reported the same caller results 17 and 59; that rerun is not counted as another full-suite comparison.

Evidence classification: **D+DP+I+S**. The full run and focused rerun use Turbo Pascal 5.5 and DOSBox-X 2026.10.01. The comparator is `tools/pascal-compat/compare-integrated-gameplay.js`; the F07 fixture is `tools/pascal-compat/PAUSEIN.PAS`.

## Remaining E2-07 work

Direct caller evidence now covers 28 of the frozen 29 RNG call sites. `GAME.PAS:1699` (`GamePrintRegisterMessage`, `Random(4)`) still has no mapped production implementation or direct differential. DOS-time `Randomize` seeding remains a separate pending requirement. These open items keep E2-07 partial.

Tested source commit: `c5618476a04efd47040073cd075521fa108f6bde`, tree `b5b5c3f17f17fb678d0942412eca9fca4547e254`. Published mirror: `c5d838c06c46bea9685f15b94dfef55a79a39f51`, same tree.
