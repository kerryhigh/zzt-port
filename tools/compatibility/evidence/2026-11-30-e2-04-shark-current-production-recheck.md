# E2-04 SharkTick current-production D/DP recheck

## Result

The current shared production callback matches the four existing direct compiled-Pascal cases: **124/124 captured integers** (120 behavior fields plus four case identifiers). The comparator exited 0 with no differences. The direct Pascal output was reused; Turbo Pascal and DOSBox-X were not invoked again.

## Frozen branch routes

Branch booleans are not emitted by the probe. The S mappings below use the controlled fixture values, captured RNG results, Pascal source order, and matching D/DP state fields.

| Inventory ID and condition | True route(s) | False route(s) | Not reached | Source mapping |
| --- | --- | --- | --- | --- |
| `E2-04-BR-ELEMENTS-0785` `P1 < Random(10)` | `random_direction_water` | `seek_water`, `seek_empty_block`, `seek_player_attack` | none | P1 is zero; case 1's first draw is 9, and cases 2-4 draw 0. |
| `E2-04-BR-ELEMENTS-0790` destination is Water | `random_direction_water`, `seek_water` | `seek_empty_block`, `seek_player_attack` | none | The controlled destination is Water in cases 1-2, Empty in case 3, and Player in case 4. |
| `E2-04-BR-ELEMENTS-0792` destination is Player | `seek_player_attack` | `seek_empty_block` | `random_direction_water`, `seek_water` | Case 4 reaches the Player condition after the Water test is false. Cases 1-2 take the Water move before reaching this condition. |

Case IDs remain the existing four: 1 `random_direction_water`, 2 `seek_water`, 3 `seek_empty_block`, and 4 `seek_player_attack`. Random-direction case 1 uses seed 3 and captured draws 9/2; seek routes use seed 0 and captured draws 0/0. `SHARKPRB.PAS` resets the seed before calling the original callback; the production comparator checks the captured final RNG state as well as positions, tiles, colors, health, message, and stat state.

## Reproduction and provenance

- Comparator: `node tools/pascal-compat/compare-shark-tick.js build/pascal-compat-shark-tick/SHARK.OUT build/runtime-compatibility/oop_movement.wasm`; exit code 0.
- Direct Turbo Pascal output reused: `SHARK.OUT`, 331 bytes, SHA-256 `A3BA221D30F7D19431271EB598400504563791B1186B13CBCE9874C2BCE2FA7E`; produced by the existing direct probe recorded in [SharkTick branch evidence](2026-11-29-e2-04-shark-tick-branches.md). Turbo Pascal 5.5 and DOSBox-X 2022.09.0 were not invoked for this recheck.
- Current production capture reused: `oop_movement.wasm`, 220,899 bytes, SHA-256 `7BDB4C2B6E9C6D71C6375CF7AD2C55FE7A54D452B1F3D2692879FF3B301A8E87`; shared-engine source local revision `ff2ecef7663d84cee403f4d29b021734ef1ab6a0`, tree `4e64111ffea8955d254ccf5d062990dc911ec011`; published source mirror `45848243232bb9daba6bf2a97f9ce8ae91d7c9a1` has that same tree.
- Source hashes: `ELEMENTS.PAS` `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; `zoo_elements.c` `4EEFE794F77C28219EBE4090E39B2BA61173B514808351DF88B465E5D3894747`; `SHARKPRB.PAS` `8FCD147B5D4E907B13BD4F63C0A50FEC595B750A04FE7B1FD1B3F1F520695519`; comparator `592D94F9F476172FAA76BC745CFAE2E531DEFF54FF8D57AAD3F6D4E251B1E38C`; production harness `DA62137748FF118C9EA2FEEA2569027301635BE0D4EFE905C180B60C75013607`.
- Comparator toolchain: Node.js `v22.19.0`, Python `3.13.7` (manifest/report generation). The runtime suite passed with exit 0 on this same production capture during the 2026-11-30 Pusher Step-Y predicate check; it was not rerun here.

This is callback-level partial evidence. Integrated Shark gameplay and comparison against an authentic shipped `ZZT.EXE` remain open. No new Pascal session, runtime-suite rerun, clean-suite credit, integrated fixture, acceptance completion, or blocker closure is claimed.
