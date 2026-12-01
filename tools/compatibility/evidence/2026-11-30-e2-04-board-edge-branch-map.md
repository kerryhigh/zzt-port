# E2-04 `ElementBoardEdgeTouch` route and branch cross-reference

**Status:** six retained direct-Pascal routes were re-compared against current production at both the callback boundary and through the actual board-change path. The seven frozen branch rows now have source-derived route mappings, but `NeighborBoards[neighborId] = 0` is not in this six-route matrix; its false outcome remains mandatory outstanding work. E2-04-AC001 stays partial.

## Current production recheck

```powershell
node tools/pascal-compat/compare-board-edge.js build/pascal-compat-verification/BOARDENT.OUT build/runtime-compatibility/board_edge.wasm build/runtime-compatibility/integrated_gameplay.wasm
```

Exit code: 0. The six routes matched **60/60 fields** at the callback boundary with controlled service stubs and **60/60 fields** through the actual production transition path. This uses one DP comparator invocation and reuses the direct compiled-Pascal output from clean run `2026-11-29-c785d2a-clean-suite`; no Pascal session was rerun. The full transition capture executes actual `BoardChange`, serialized `BoardClose`/`BoardOpen`, `TOUCH_FUNC` call-stack continuation, stat movement, transition drawing, and `BoardEnter`. These are focused integrated callback routes, not one of the ten E2-10 fixtures, and receive no E2-10 fixture credit.

## Frozen branch route map

Probe cases: `edge-north`, `edge-south`, `edge-west`, `edge-east`, `edge-blocked`, and `edge-existing-player`. Internal predicate values are not emitted, so route assignment is S-derived from controlled deltas/board setup, the source's else-if order, and compared resulting state.

| Branch | True routes | False routes | Not reached |
|---|---|---|---|
| `E2-04-BR-ELEMENTS-1222` deltaY = -1 | north, blocked-north, existing-player-north | south, west, east | none |
| `E2-04-BR-ELEMENTS-1225` deltaY = 1 | south | west, east | north, blocked-north, existing-player-north (the preceding north branch short-circuits) |
| `E2-04-BR-ELEMENTS-1228` deltaX = -1 | west | east (the final else selects east) | north, blocked-north, south, existing-player-north (an earlier direction arm matched) |
| `E2-04-BR-ELEMENTS-1236` selected neighbor board is nonzero | all six routes | none observed | none |
| `E2-04-BR-ELEMENTS-1239` destination is not E_PLAYER | north, south, west, east, blocked | existing-player | none |
| `E2-04-BR-ELEMENTS-1244` destination is Walkable or E_PLAYER | north, south, west, east, existing-player | blocked (Solid) | none |
| `E2-04-BR-ELEMENTS-1247` destination is not E_PLAYER | north, south, west, east | existing-player | blocked (1244 is false, so this site is skipped) |

The probe configures all four `NeighborBoards` entries to nonzero board IDs, so line 1236 has true-route evidence only. A missing-neighbor route must still exercise and compare the false arm before that branch is complete.

## Provenance and limits

- Reused `BOARDENT.OUT`: 474 bytes, SHA-256 `debe775c8bca090eba0ced94e3846aaf2c39a834419598036110c7c0ab87c84`; the 6-row direct output comes from the cited clean verification run.
- Probe `tools/pascal-compat/BOARDENT.PAS`: SHA-256 `a7c04fdbb5935493334767ddd9fb26f5ad578c7b170a2b5a922ed56de6976a5e`. Reconstructed `ELEMENTS.PAS`: SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Current callback WASM: `build/runtime-compatibility/board_edge.wasm`, 8,377 bytes, SHA-256 `5b5a181493f7e864ec5e883981a1214b8e953905e89a6379bae1e92bb0d402bb`.
- Current full-transition WASM: `build/runtime-compatibility/integrated_gameplay.wasm`, 149,966 bytes, SHA-256 `85a97c00b29e2944a9fd56ae02d6970c18f85d29abf06d0ceb90c75d249831b2`. Production implementation sources include `zoo_elements.c` SHA-256 `4eefe794f77c28219ebe4090e39b2ba61173b514808351df88b465e5d3894747`, `zoo_game.c` SHA-256 `17757078359757b6de4335da04758d66bd36760e5f4f52e1d82df33cc91275a6`, and `zoo_game_io.c` SHA-256 `95394f82d31869cc5fa764fef440ab25683d50e816864dffa8d5039b4b193c4d`.
- Current root source revision `cb6707cf8debafe4e8081985445c4748469e98d3`, tree `6f4842b356a4d26b7b9f9ce3b7931433a70e8fa2`. No Pascal or production gameplay semantics were changed.

No acceptance ID, E2-10 fixture, clean-suite result, or blocker closure is added. The no-neighbor branch, broader touch interactions, and full Engine 2.0 gate remain open.
