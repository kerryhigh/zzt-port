# E2-04 TigerTick current production capture recheck

## Result

The current production capture matches the existing compiled-Pascal TigerTick output in **2/2 routes and 46/46 fields**. This reruns the production comparator against the latest shared callback build and reuses the direct Pascal output from the 2026-11-29 clean suite; it adds no Pascal session, clean-suite credit, integrated fixture, acceptance closure, or blocker closure.

## Differential

The Pascal probe invokes `ElementDefs[E_TIGER].TickProc(1)`. The current production comparator invokes LibZoo's `zoo_e_tiger_tick` callback and compares RNG state/draws, tile state, and projectile fields.

```powershell
node tools/pascal-compat/compare-tiger-tick.js build/pascal-compat-verification/TIGER.OUT build/runtime-compatibility/oop_movement.wasm
```

Exit code: **0**. Output: “blocked-shot fallback, random draw order, tile state, and Star projectile fields match across two cases.” The existing production runtime compatibility suite had already passed in the same focused build that produced this WebAssembly capture; it was not rerun for this comparator-only recheck.

| Case | Controlled inputs and observed path |
| --- | --- |
| `blocked-vertical` | Tiger at (10,10), Player at (11,13), `P2=0`; the chance draw is 0, the vertical shot is blocked by Solid, the horizontal fallback is considered, then rejected by the Y-distance condition. |
| `star-horizontal` | Tiger at (10,10), Player at (13,10), `P2=$80`; the chance draw is 0, vertical alignment is rejected, and the horizontal fallback creates a Star projectile. |

## Source-mapped branch outcomes

`D` reuses the direct compiled-Pascal output from the clean run; `DP` is the current production comparison above; `S` maps each controlled route to the documented Pascal condition. The branch booleans themselves are not instrumented.

| Frozen inventory ID | Pascal condition | True route(s) | False route(s) |
| --- | --- | --- | --- |
| `E2-04-BR-ELEMENTS-0110` | `P2 >= $80` selects Star | `star-horizontal` | `blocked-vertical` |
| `E2-04-BR-ELEMENTS-0113` | `(Random(10) * 3) <= (P2 mod $80)` | `blocked-vertical`, `star-horizontal` | No false route; both captured chance draws are 0 and both low-seven-bit thresholds are 0. |
| `E2-04-BR-ELEMENTS-0114` | horizontal distance to Player is at most 2 | `blocked-vertical` | `star-horizontal` |
| `E2-04-BR-ELEMENTS-0120` | `not shot` enters the horizontal fallback | `blocked-vertical`, `star-horizontal` | No false route; the vertical shot is blocked in the first case and the out-of-range path sets `shot := false` in the second. |
| `E2-04-BR-ELEMENTS-0121` | vertical distance to Player is at most 2 | `star-horizontal` | `blocked-vertical` |

The five rows now have fixture-to-predicate mappings, but the random threshold's false outcome and the `not shot` false outcome remain uncovered. This is selected callback evidence, not full Tiger behavior or integrated gameplay completion.

## Reproducibility

- Reused direct Pascal output: `build/pascal-compat-verification/TIGER.OUT`, 236 bytes, SHA-256 `1d5fc0b04b50f58895f29ec8ad0ecb89fdbccda1cc5616811726d9b0e23a7181`; produced by `2026-11-29-c785d2a-clean-suite` from reconstructed Pascal source.
- Current production capture: `build/runtime-compatibility/oop_movement.wasm`, 220,899 bytes, SHA-256 `7bdb4c2b6e9c6d71c6375cf7ad2c55fe7a54d452b1f3d2692879ff3b301a8e87`.
- Current tested engine/harness source commit/tree: local `ff2ecef7663d84cee403f4d29b021734ef1ab6a0` / `4e64111ffea8955d254ccf5d062990dc911ec011`; published source mirror `45848243232bb9daba6bf2a97f9ce8ae91d7c9a1` has the same tree.
- Reconstructed `ELEMENTS.PAS` SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`; production `zoo_elements.c` SHA-256 `4eefe794f77c28219ebe4090e39b2ba61173b514808351df88b465e5d3894747`.
- Probe `TIGRPRB.PAS` SHA-256 `44b9463f36084743e6ccdf7acaa0be0889257bacde467283a23aa429d9806fc8`; comparator SHA-256 `a9050e2d4148b6b70d29a74c6ae1193894d5b2b0ed320863947e3e1ff6961380`; runtime harness SHA-256 `da62137748ff118c9ea2feea2569027301635be0d4efe905c180b60c75013607`.
- Toolchain for the current comparator: Node `v22.19.0`. The recheck does not invoke Turbo Pascal or DOSBox-X because it reuses the pinned clean-run output.

No Engine 2.0 acceptance case, blocker, or E2-10 fixture is closed by this focused recheck. Integrated Tiger gameplay and the authentic shipped `ZZT.EXE` comparison remain open.
