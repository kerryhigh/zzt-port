# E2-04 Star tick branch matrix (partial)

This focused checkpoint extends the existing `ElementStarTick` differential with three destination routes. It adds no acceptance IDs, does not close E2-04, and adds no clean-suite or integrated-fixture credit.

## Verification

- **Evidence:** D + DP + S. Direct compiled Turbo Pascal 5.5 produced the Star tick and branch snapshots; the production callback comparator matched them; branch predicate outcomes are mapped from controlled inputs and the reconstructed Pascal source. The probe does not instrument internal Pascal Boolean values or the `ElementPushablePush` call count.
- **Command:** `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -StarTickOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'` (exit 0).
- The two direct probes yielded 7/7 total cases and 133/133 compared fields: the existing four-case `STARPRB.OUT` matrix (52 fields) plus three `STARBPRB.OUT` routes (81 fields). The focused runner compares `STARBPRB.OUT` byte-for-byte by line with the pinned `STARBPRB.EXPECTED` before running the production differential. The production runtime compatibility suite also exited 0.
- The branch probe compiles against the rebuilt Pascal units, then runs in its own fresh DOSBox-X process. Each route starts from one `WorldCreate`/`BoardCreate` setup, resets the relevant Player/Star/target state, `RandSeed`, health/score, and logical sound queue, and invokes the real `ElementDefs[E_STAR].TickProc`. No reference gameplay source was changed or hooked.
- The production harness uses the real `zoo_element_defs[ZOO_E_STAR].tick_func`, a controlled `Random(2)` result of zero, and captured logical state/sound queue. It asserts one RNG call for each route. No audio hardware output is compared.

## Frozen branch-site mapping

| Branch ID | Source-derived outcome mapping |
| --- | --- |
| `E2-04-BR-ELEMENTS-0681` | `P2 <= 0`: true for legacy `tick4` after decrement to zero; false for `tick1`–`tick3` and all three branch routes. |
| `E2-04-BR-ELEMENTS-0683` | Even post-decrement `P2`: true for legacy `tick2` and all three branch routes; false for legacy `tick1` and `tick3`. `tick4` returns through the expiry branch first. |
| `E2-04-BR-ELEMENTS-0686` | Player-or-Breakable: true for `branch-breakable`; false for `branch-empty`, `branch-wall`, and the existing Water destination route. |
| `E2-04-BR-ELEMENTS-0689` | Destination is not walkable: true for `branch-wall` (Solid) and the Water route; false for `branch-empty`. The probe captures final effects, not the push-call count. |
| `E2-04-BR-ELEMENTS-0692` | Destination is walkable or Water: true for `branch-empty` and the Water route; false for `branch-wall`. |

`branch-empty` moves the Star to `(11,10)`. `branch-breakable` exercises `BoardAttack`, removes the Star stat, clears the Breakable tile, and queues the eight-byte priority-3 cue. `branch-wall` leaves the Star at `(10,10)` and the Solid target intact. The full compared rows, including stat/under-tile state, source/target tile attributes, stat count, sound queue state and bytes, health, and score, are pinned by the verifier's expected output list and checked against the direct oracle on each run.

## Artifacts and provenance

- Reconstructed Pascal `ELEMENTS.PAS`: SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Production `zoo_elements.c`: SHA-256 `4eefe794f77c28219ebe4090e39b2ba61173b514808351df88b465e5d3894747`.
- `STARPRB.OUT`: 266 bytes; SHA-256 `d021d8f7ffc66f05d5dd9a39191ddd9259fc544325ff3007cd5a7e6a7902bf6d`.
- `STARBPRB.OUT`: 250 bytes; SHA-256 `2f456fa801883e717fd37b71fe806bbb5024f7521f23697597830e474d3c6bcc`.
- Production capture `oop_movement.wasm`: 222,551 bytes; SHA-256 `70f180c21c8fc97646967922b16d4a1e98cb5dcff1c06b3ced059ee45b79439e`.
- Turbo Pascal 5.5 `TPC.EXE`: SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`. DOSBox-X 2022.09.0 executable: SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`. Node `v22.19.0`; Python `3.13.7`.
- Local root parent: `1631ff473ad44bb3ff2f2e52fb3dc754ac5a306c`, tree `b2c2e22cade35f996d75698587f99e92720ec745`; LibZoo checkout `e5d2fe7301828a360e467e20ffd88b6c759db5f5`, preserving upstream parent `7fb3e89a8467e66a4b8cbc290c708b9fa5290886`. The checkpoint changes probes/verifiers only; it does not change production engine source.

This is callback-branch evidence only. Other Star conditions, all-element interactions, full-cycle integration, clean-staging verification, and authentic shipped `ZZT.EXE` comparison remain open.
