# E2-04 Star tick branch matrix (partial)

This focused checkpoint extends the existing `ElementStarTick` differential with three additional destination routes. It adds no acceptance IDs, does not close E2-04, and adds no clean-suite or integrated-fixture credit.

## Verification

- **Evidence:** D + DP + S. Direct compiled Turbo Pascal 5.5 produced the Star tick and branch snapshots; the production callback comparator matched them; branch predicate outcomes are mapped from controlled inputs and reconstructed Pascal source. The probe does not instrument internal Pascal Boolean values or the `ElementPushablePush` call count.
- **Command:** `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -StarTickOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'` (exit 0).
- The two direct probes yielded 10/10 total cases and 226/226 compared production fields: the existing four-case `STARPRB.OUT` matrix (52 fields) plus six `STARBPRB.OUT` destination routes (174 fields). The runner compares the direct `STARBPRB.OUT` byte-for-byte by line with pinned `STARBPRB.EXPECTED`, then compares all production fields. The production runtime compatibility suite also exited 0.
- The branch probe compiles against rebuilt Pascal units and runs in its own fresh DOSBox-X process. Each route starts from `WorldCreate`/`BoardCreate`, resets Player/Star/target state, `RandSeed`, health/score, and logical sound state, then invokes the real `ElementDefs[E_STAR].TickProc`. Destinations cover Empty, Breakable, Solid, Player, a Boulder with open space, and a Boulder blocked by Solid. No reference gameplay source was changed or hooked.
- Player-hit handling creates the Pascal message-timer stat at `(0,0)`, where `BoardCreate` places a `BoardEdge` tile. The production test harness initially left that tile empty and differed only in the message-timer stat's under-tile element. Seeding `(0,0)` with Pascal's `TileBoardEdge` in the controlled production setup removed that setup-only differential; production gameplay code did not change.
- The production harness invokes the real `zoo_element_defs[ZOO_E_STAR].tick_func`, controls `Random(2)` to return zero, and captures state and logical sound bytes. It asserts one RNG call per route. The Pascal golden pins `RandSeed`; the production field comparison excludes that host RNG state and compares the controlled call count/value instead. No audio hardware output is compared.

## Frozen branch-site mapping

| Branch ID | Source-derived outcome mapping |
| --- | --- |
| `E2-04-BR-ELEMENTS-0681` | `P2 <= 0`: true for legacy `tick4` after decrement to zero; false for `tick1`–`tick3` and all six branch routes. |
| `E2-04-BR-ELEMENTS-0683` | Even post-decrement `P2`: true for legacy `tick2` and all six branch routes; false for legacy `tick1` and `tick3`. `tick4` returns through the expiry branch first. |
| `E2-04-BR-ELEMENTS-0686` | Player-or-Breakable: true for `branch-breakable` and `branch-player`; false for `tick2` (Water), `branch-empty`, `branch-wall`, and both Boulder routes. |
| `E2-04-BR-ELEMENTS-0689` | Destination is not walkable: true for `tick2` (Water), `branch-wall` (Solid), and both Boulder routes; false for `branch-empty`. Player/Breakable routes bypass this test. The probe compares resulting state but does not instrument the push-call count. |
| `E2-04-BR-ELEMENTS-0692` | Destination is walkable or Water: true for `tick2` (Water), `branch-empty`, and `branch-push-open` after the Boulder is pushed; false for `branch-wall` and `branch-push-blocked`. Player/Breakable routes bypass this test. |

`branch-empty` moves the Star to `(11,10)`. `branch-breakable` exercises `BoardAttack`, removes the Star stat, clears the Breakable tile, and queues the eight-byte priority-3 cue. `branch-wall` leaves the Star at `(10,10)` and Solid intact. `branch-player` takes the Player-hit path and captures the health decrease, message-timer stat, and sound bytes. `branch-push-open` moves the Boulder from `(11,10)` to `(12,10)` before moving the Star into `(11,10)`; `branch-push-blocked` leaves the Boulder and Star in place against Solid. Compared rows include stat/under-tile state, three tile attributes, stat count, sound state/bytes, health, and score; direct Pascal output is pinned and checked against production.

## Artifacts and provenance

- Reconstructed Pascal `ELEMENTS.PAS`: SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Production `zoo_elements.c`: SHA-256 `4eefe794f77c28219ebe4090e39b2ba61173b514808351df88b465e5d3894747`.
- `STARPRB.OUT`: 266 bytes; SHA-256 `d021d8f7ffc66f05d5dd9a39191ddd9259fc544325ff3007cd5a7e6a7902bf6d`.
- `STARBPRB.OUT`: 544 bytes; SHA-256 `bd3c0c32a2a755b19b532cb5f82f4a5007b297cb29752e8b6117266d61907cb7`.
- Production capture `oop_movement.wasm`: 222,907 bytes; SHA-256 `e674c34b37f77e858088062369cf241e29d21945f32a50090cdc92913dd9137e`.
- Turbo Pascal 5.5 `TPC.EXE`: SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`. DOSBox-X 2022.09.0 executable: SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`. Node `v22.19.0`; Python `3.13.7`.
- Root parent for this checkpoint: `71c0c9391cc5cf39c8faaa5fda720b4c1700a0f6`, tree `9436ec003cc0dc2189f3574f18ec59c33e9ade43`. LibZoo source revision `e5d2fe7301828a360e467e20ffd88b6c759db5f5` preserves upstream parent `7fb3e89a8467e66a4b8cbc290c708b9fa5290886`. The focused change modifies probes/verifiers only; production engine source remains unchanged.

This remains callback-branch evidence only. Other Star edge cases, all-element interactions, full-cycle integration, clean-staging verification, and authentic shipped `ZZT.EXE` comparison remain open. No acceptance ID, integrated fixture, clean-suite credit, or blocker closure was added.
