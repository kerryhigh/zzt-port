# E2-04 LionTick current production D/DP recheck

## Result

The current production capture matches the existing direct compiled-Pascal LionTick output in **5/5 cases and 155/155 fields** (150 behavior fields and five case identifiers). This reruns the production comparator against the current shared-engine capture and reuses the direct Pascal output recorded by the 2026-11-29 clean suite. It adds no Pascal session, runtime-suite rerun, clean-suite credit, integrated fixture, acceptance completion, or blocker closure.

## Differential

The Pascal probe invokes ElementDefs[E_LION].TickProc(1). The production comparator invokes LibZoo's zoo_e_lion_tick callback through the current runtime capture.

Command: node tools/pascal-compat/compare-lion-tick.js build/pascal-compat-verification/LION.OUT build/runtime-compatibility/oop_movement.wasm

Exit code: **0**. Output: “Turbo Pascal versus production Lion tick: 5/5 cases and 155/155 fields match, including walkable movement, blocked movement, and player attack.” The focused runtime suite had already passed for the same production WebAssembly build during 2026-11-30-e2-04-pusher-step-y-predicate; it was not rerun for this comparator-only check.

## Source-mapped branch outcomes

The branch booleans are not instrumented. S maps each fixture's controlled setup and captured Random sequence to the reconstructed Pascal source order. The nested Player-equality branch is counted only for cases that first take the non-walkable path.

| Frozen inventory ID | Pascal condition | True route(s) | False route(s) |
| --- | --- | --- | --- |
| E2-04-BR-ELEMENTS-0090 | P1 < Random(10) selects random direction | random_horizontal_empty, random_vertical_empty, random_solid_block | seek_horizontal_empty, seek_player_attack |
| E2-04-BR-ELEMENTS-0095 | target element is Walkable | random_horizontal_empty, random_vertical_empty, seek_horizontal_empty | random_solid_block, seek_player_attack |
| E2-04-BR-ELEMENTS-0097 | non-walkable target is Player | seek_player_attack | random_solid_block |

The cases are: 1 random_horizontal_empty, 2 random_vertical_empty, 3 seek_horizontal_empty, 4 random_solid_block, and 5 seek_player_attack. The output captures each Random request/result and final seed, but does not directly capture predicate booleans.

## Reproducibility

- Reused compiled-Pascal output: build/pascal-compat-verification/LION.OUT, 429 bytes, SHA-256 76ff7c707f21e87779c4bcc3924b11689b270d58f3424445110f47cfc4f9bbec.
- Current production capture: build/runtime-compatibility/oop_movement.wasm, 220,899 bytes, SHA-256 7bdb4c2b6e9c6d71c6375cf7ad2c55fe7a54d452b1f3d2692879ff3b301a8e87.
- Tested shared-engine source commit/tree: local ff2ecef7663d84cee403f4d29b021734ef1ab6a0 / 4e64111ffea8955d254ccf5d062990dc911ec011; the published source mirror 45848243232bb9daba6bf2a97f9ce8ae91d7c9a1 has the same tree.
- Reconstructed ELEMENTS.PAS SHA-256 9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71; production zoo_elements.c SHA-256 4eefe794f77c28219ebe4090e39b2ba61173b514808351df88b465e5d3894747.
- Probe LIONPRB.PAS SHA-256 b958cf52a3ac845846cb577b8f9aed64a7ec7d27cfbd60f10dfb762950398bbd; comparator SHA-256 8dc1104dc5ec02e1cd38e9db97e85c1be3724399b8af98d17d6a73f3821fd435; runtime harness SHA-256 da62137748ff118c9ea2feea2569027301635be0d4efe905c180b60c75013607.
- Toolchain for this comparator-only recheck: Node v22.19.0; no Turbo Pascal or DOSBox-X invocation.

Sound queue capture in this callback, lethal damage, broader element-pair interactions, integrated gameplay, and the authentic shipped ZZT.EXE comparison remain open. No Engine 2.0 acceptance ID or blocker is closed by this evidence.
