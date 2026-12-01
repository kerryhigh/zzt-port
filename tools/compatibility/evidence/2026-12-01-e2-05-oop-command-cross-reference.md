# E2-05 OOP command cross-reference: CHAR, flow, and CHANGE

## Scope

This follow-up reuses three direct compiled-Pascal output files from the clean
`2026-11-29-c785d2a-clean-suite` and reruns their existing production
comparators against the current `oop_label.wasm`. It adds no Pascal compile or
run session, acceptance ID, integrated replay fixture, or blocker closure.
The frozen inventory now maps eight previously unclassified command words:
`CHAR`, `CHANGE`, `ENDGAME`, `GO`, `LOCK`, `RESTART`, `TRY`, and `UNLOCK`.
The existing `IDLE` token row also records its `OopExecute` command route;
`END` already had direct evidence from the flag-map cross-reference.

The evidence class is **D+DP+S**: the saved rows came from direct compiled
Pascal, current production comparisons passed, and the mapping from each probe
case to its source dispatch is source-derived. `#CYCLE` is not credited: in
the `#CHAR` fixture its same-line text is skipped, and it is not dispatched.

## Reconstructed Pascal and production provenance

- Reference source: `third_party/reconstruction-of-zzt/SRC/OOP.PAS`, SHA-256
  `d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`.
- The three probe sources match the clean run. SHA-256 values: `OOPCHAR.PAS`
  `4e4f3bbc57e91c417b233fee51ca93a7da053d1c390591eda8add1e89956d584`,
  `OOPFLOW.PAS`
  `8c2b39036b819d371f0a13dcb48b05304048e9634914382a3c03f36cfb690bb7`, and
  `OOPCHG.PAS`
  `7b8e44a90abe3da5d86bc2fdec5905ba0c140a36032ff7d32c119cdf0b9aeaba`.
- Clean-run source revision/tree: `c785d2a46b359879cbfacc6fda45af4d128beb6d`
  / `721abc67c9a72ab61b63a7417ff33090bd38416f`. The direct output was
  generated with Turbo Pascal 5.5 and DOSBox-X 2026.10.01; neither tool was
  invoked during this current-production recheck.
- Production module: `build/runtime-compatibility/oop_label.wasm`, 62,716
  bytes, SHA-256
  `f836eed80d240d9f4f81850ac3ece2050494f23302925c0fbe28256f140593b1`, built
  from source revision `ee2c24537676f906924c4cc7e3ba49effebdec23` and tree
  `2d99996a6a60b2398eb153e4cfd860c5c7962ee8`.
- Current comparison checkout: local revision
  `2b77f5bb5047a881693168e6ab622abc20c13768`, tree
  `83089a7f274d1bb5f4ad20611bd5904dc5858a79`. The production WASM and Pascal
  probe sources are unchanged from their recorded build/source revisions.
- Node.js `v22.19.0` ran the three comparators. The full runtime compatibility
  suite exit code 0 is reused from the same-production-source E2-05 direction
  run; it was not rerun for these comparisons.

## Results

| Probe | Direct Pascal cases and source routes | Current production comparison | Pinned output |
|---|---|---:|---|
| `OOPCHAR` | 8 values: `-32768`, `-1`, `0`, `1`, `127`, `255`, `256`, `32767`; checks glyph retention/replacement and the same-line skip | 8/8 cases, 32/32 fields | 94 bytes; SHA-256 `aaa351ab8e393017e6b12136f8966cf03ee72a974c4e5467ff80c11b41c4d80e` |
| `OOPFLOW` | `#IDLE` (1–2), `#END` (3), `#ENDGAME` (4), `#LOCK/#UNLOCK` (5–6), `#RESTART` (7), blocked/open `#GO` (8–9), blocked/open `#TRY` (10–11) | 11/11 snapshots, 121/121 fields | 306 bytes; SHA-256 `320d7894b4320291ecab70c241e8b0c24b0614c619b903a60f2b2b003b199750` |
| `OOPCHG` | One `#CHANGE EMPTY SOLID` board-map scenario plus `#END`; 61×26 cells | 1,586/1,586 cells, 3,172/3,172 element/color fields; 1,497 changed cells | 20,570 bytes; SHA-256 `d3e013994e1794d49dadc2fde17f0544e8fb7adf628050938a034d0b3d249bd5` |

All three outputs retain DOS CRLF bytes and are stored under this evidence
directory with Git text normalization disabled. Reproduction commands:

```powershell
node tools/pascal-compat/compare-oop-char.js build/pascal-compat-verification/OOPCHAR.OUT build/runtime-compatibility/oop_label.wasm
node tools/pascal-compat/compare-oop-flow.js build/pascal-compat-verification/OOPFLOW.OUT build/runtime-compatibility/oop_label.wasm
node tools/pascal-compat/compare-oop-change.js build/pascal-compat-verification/OOPCHG.OUT build/runtime-compatibility/oop_label.wasm
```

All three commands exited 0 on 2026-12-01. The source inventory audit and
progress report are regenerated separately after the mapped rows are updated.
These focused probes do not establish complete command/parser behavior,
multi-object integrated OOP behavior, or full E2-05 completion. E2-05 remains
open.
