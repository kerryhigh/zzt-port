# E2-04 Slime, Star, Tiger, Conveyor, Pusher, and Duplicator D/DP cross-reference

**Status:** the listed focused callback routes match the current production implementation. These probes are partial callback evidence; they do not close E2-04 or any acceptance requirement.

## Evidence and verification

The direct compiled-Pascal outputs were produced in the existing clean run `2026-11-29-c785d2a-clean-suite` (local reference checkout commit `c785d2a46b359879cbfacc6fda45af4d128beb6d`, tree `721abc67c9a72ab61b63a7417ff33090bd38416f`). They were reused here. No Pascal sessions were rerun or added to the clean-suite totals.

The existing production comparators were run against `build/runtime-compatibility/oop_movement.wasm` (207,058 bytes; SHA-256 `0ee2df9bf172a693e4f0e189555847f8c68eead1206df0a1e5b278aa600e5049`). Each exited 0:

```powershell
node tools/pascal-compat/compare-slime-tick.js build/pascal-compat-verification/SLIMEPRB.OUT build/runtime-compatibility/oop_movement.wasm
node tools/pascal-compat/compare-star-tick.js build/pascal-compat-verification/STARPRB.OUT build/runtime-compatibility/oop_movement.wasm
node tools/pascal-compat/compare-tiger-tick.js build/pascal-compat-verification/TIGER.OUT build/runtime-compatibility/oop_movement.wasm
node tools/pascal-compat/compare-conveyor-tick.js build/pascal-compat-verification/CONVPRB.OUT build/runtime-compatibility/oop_movement.wasm
node tools/pascal-compat/compare-pusher-duplicator-tick.js build/pascal-compat-verification/PUSHDUP.OUT build/runtime-compatibility/oop_movement.wasm
```

| Callback route | Direct Pascal probe/output | Cases | Fields | Verified state and routes |
|---|---|---:|---:|---|
| `ElementSlimeTick` | `SLIMEPRB.PAS` / `SLIMEPRB.OUT` | 5/5 | 200/200 | Growth delay, four-neighbor scan/spread order, one opening, trapped removal, and child P2 interval inheritance. |
| `ElementStarTick` | `STARPRB.PAS` / `STARPRB.OUT` | 4/4 | 52/52 | Odd/even cadence, water movement, color/under-tile state, and expiration. |
| `ElementTigerTick` | `TIGRPRB.PAS` / `TIGER.OUT` | 2/2 | 46/46 | Blocked vertical shot fallback and horizontal Star projectile route, including captured RNG draws and resulting projectile/tile state. |
| `ElementConveyorCWTick` and `ElementConveyorTick` clockwise path | `CONVPRB.PAS` / `CONVPRB.OUT` case 1 | 1/1 | 22/22 | Clockwise ring movement, boulder color, and tile state. |
| `ElementConveyorCCWTick` and `ElementConveyorTick` counterclockwise path | `CONVPRB.PAS` / `CONVPRB.OUT` case 2 | 1/1 | 22/22 | Counterclockwise ring movement, boulder color, and tile state. |
| `ElementDuplicatorTick` | `PUSHDUP.PAS` / `PUSHDUP.OUT` cases 1–5 | 5/5 | 305/305 | Cooldown, Object stat cloning, non-stat Boulder copy, and stat-limit boundaries. |
| `ElementPusherTick` | `PUSHDUP.PAS` / `PUSHDUP.OUT` cases 1–2 | 2/2 | 122/122 | Recursive Pusher chain and blocked-chain behavior. |
| **Total** | **5 existing direct probes** | **20/20** | **769/769** | **All captured fields match.** |

The cases exercised the Pascal element callback table directly; they are not substitutes for the integrated game-loop replays. `PUSHDUP` also captures sound buffer state, but these checks do not establish host audio-output equivalence.

## Source and artifact mapping

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| `SLIMEPRB.OUT` | 557 | `ec6ce0fac5793ea8605ec23e57baa7387e7e896534cdd950a0ecdc21c52440de` |
| `STARPRB.OUT` | 266 | `d021d8f7ffc66f05d5dd9a39191ddd9259fc544325ff3007cd5a7e6a7902bf6d` |
| `TIGER.OUT` | 236 | `1d5fc0b04b50f58895f29ec8ad0ecb89fdbccda1cc5616811726d9b0e23a7181` |
| `CONVPRB.OUT` | 156 | `11a5fdbc051fecdf2cc6bcebbb24404dbada387b9698cc92b07418111b589c0c` |
| `PUSHDUP.OUT` | 1,199 | `4eaf53f954f3bf49be7934d70e2066766f0de1e60d83a805084d8280996eb2c5` |
| `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS` | 61,379 | `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71` |
| `third_party/libzoo/src/libzoo/zoo_elements.c` | 57,538 | `ae2f714bc522959cac500cb792442eb266a736567fd3ab6e76a727358a73e9da` |
| `tools/runtime-compat/oop_movement.c` | 351,022 | `d25d636d488e7588bcf9adcf95569e7cfdf6a951d57ea0acad9423ce16fd68c8` |
| Current production capture `oop_movement.wasm` | 207,058 | `0ee2df9bf172a693e4f0e189555847f8c68eead1206df0a1e5b278aa600e5049` |

Production callback mappings are `zoo_e_slime_tick`, `zoo_e_star_tick`, `zoo_e_tiger_tick`, `zoo_e_conveyor_cw_tick`, `zoo_e_conveyor_ccw_tick`, shared `zoo_conveyor_tick`, `zoo_e_duplicator_tick`, and `zoo_e_pusher_tick` in `third_party/libzoo/src/libzoo/zoo_elements.c`. The callback capture entry points are in `tools/runtime-compat/oop_movement.c` and are called by the existing comparator scripts.

## Coverage limits and milestone accounting

These comparisons verify only the listed fixture states and branches. They do not exhaust board edges, all element interactions, all stat-list permutations, allocator-sensitive cases, complete tick timing, or integrated gameplay. Further D/DP and I evidence remains required by the frozen E2-04 inventory.

This cross-reference reuses five existing direct Pascal outputs and adds five production comparisons. It adds no Pascal sessions, clean-suite run, E2-10 fixture completion, acceptance IDs, or blocker-closure credit. The latest clean suite remains `2026-11-29-c785d2a-clean-suite`; this focused work did not rerun it.
