# E2-04 Object callback D/DP cross-reference

**Status:** focused callback routes pass; E2-04 remains open.

## Evidence and verification

The direct Pascal outputs were produced by the existing clean verification run `2026-11-29-c785d2a-clean-suite` (local source commit `c785d2a46b359879cbfacc6fda45af4d128beb6d`, tree `721abc67c9a72ab61b63a7417ff33090bd38416f`). They were reused here; no Pascal session was rerun or added to the clean-suite totals.

| Probe output | Direct Pascal cases | Bytes | SHA-256 |
|---|---:|---:|---|
| `build/pascal-compat-verification/OBJTIK.OUT` | 4 | 93 | `cb1acb548a3d304badb6d95ce64a5beb062cad42309a052c63b50a134ec937e4` |
| `build/pascal-compat-verification/OBJTOUCH.OUT` | 4 | 74 | `cab4b9425e4eb23d40a8d67e7a56cda4ed1749fdc08f2424abae86c7b549e4fc` |

The two existing direct outputs were compared against production WASM `build/runtime-compatibility/oop_movement.wasm` (207,058 bytes; SHA-256 `0ee2df9bf172a693e4f0e189555847f8c68eead1206df0a1e5b278aa600e5049`) using:

```powershell
node tools/pascal-compat/compare-object-tick.js build/pascal-compat-verification/OBJTIK.OUT build/runtime-compatibility/oop_movement.wasm
node tools/pascal-compat/compare-object-touch.js build/pascal-compat-verification/OBJTOUCH.OUT build/runtime-compatibility/oop_movement.wasm
```

Both comparators exited 0. The current cross-reference adds **two direct differential invocations, 8/8 cases, and 68/68 compared fields**. The Pascal sessions are prior clean-run evidence, so this cross-reference adds **zero** direct Pascal sessions and does not change clean-suite totals. The WASM capture calls the production Object callbacks through LibZoo's element definitions. The shared runtime suite had already exited 0 for this same production harness during the immediately preceding focused default-callback run; it was not rerun as part of these two comparator invocations.

## Branch coverage represented

`OBJTIK.PAS` invokes `ElementDefs[E_OBJECT].TickProc(1)` for four controlled script cases. In the captured cases:

- `ELEMENTS.PAS:937`, `DataPos >= 0`: true in cases 1–3; false in case 4 (`DataPos < 0`).
- `ELEMENTS.PAS:940`, nonzero `StepX` or `StepY`: false in case 1; true in cases 2–4.
- `ELEMENTS.PAS:941`, destination walkability: true for the Empty destination in case 2; false for the Solid destination in case 3.
- The cases also exercise script execution, `#WALK`, a blocked move with `THUD`, and movement when `DataPos < 0`.

`OBJTOUCH.PAS` calls `ElementDefs[E_OBJECT].TouchProc` for a found `TOUCH` label, a missing label, a locked target, and a distinct source/target stat pair. The four cases compare both script positions, target cycle and lock state, and both deltas.

## Source and implementation

- Reconstructed Pascal: `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS` SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Production: `third_party/libzoo/src/libzoo/zoo_elements.c` SHA-256 `ae2f714bc522959cac500cb792442eb266a736567fd3ab6e76a727358a73e9da`; callbacks are `zoo_e_object_tick` and `zoo_e_object_touch`.
- Capture harness: `tools/runtime-compat/oop_movement.c` SHA-256 `d25d636d488e7588bcf9adcf95569e7cfdf6a951d57ea0acad9423ce16fd68c8`.
- Direct probes: `tools/pascal-compat/OBJTIK.PAS` and `tools/pascal-compat/OBJTOUCH.PAS`.
- Tested production/test harness checkpoint: local commit `53986ed22d14bd05818142592dc670d29ab816e2`, tree `009ddc3bc168c31f446f5a2909f3ee06d1182ab6`; published code mirror `665a50902cc661288fb76b51ab10335cc8c61893` has the same tree.

## Limits

This cross-reference reuses existing direct Pascal outputs and adds fresh production comparisons. It earns no additional direct-Pascal session, clean-suite, integrated E2-10 fixture, acceptance-case, or blocker-closure credit. It covers only the listed Object callback cases and three tick branches; broader script interactions, Object behavior in integrated gameplay, and the authentic shipped `ZZT.EXE` remain unverified.
