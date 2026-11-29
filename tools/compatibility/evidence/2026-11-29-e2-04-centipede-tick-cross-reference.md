# E2-04 Centipede tick D/DP cross-reference

**Status:** the existing head/segment callback cases pass; full callback and interaction coverage remains partial.

## Verification

The direct Pascal output `CENTIP.OUT` was produced by the existing clean run `2026-11-29-c785d2a-clean-suite` (local source commit `c785d2a46b359879cbfacc6fda45af4d128beb6d`, tree `721abc67c9a72ab61b63a7417ff33090bd38416f`). The default verifier includes `CENTIPR.PAS`, its output pin, and the production comparator. No Pascal session was rerun or added to clean-suite totals.

The production comparator was rerun against `build/runtime-compatibility/oop_movement.wasm` (207,058 bytes; SHA-256 `0ee2df9bf172a693e4f0e189555847f8c68eead1206df0a1e5b278aa600e5049`):

```powershell
node tools/pascal-compat/compare-centipede-tick.js build/pascal-compat-verification/CENTIP.OUT build/runtime-compatibility/oop_movement.wasm
```

Exit code: 0. All four cases and **152/152 numeric fields** match. The captures include chain following, boxed reversal and RNG call order, segment pending state, head conversion, stat links/steps/parameters, and tile elements/colors. Two cases call `ElementCentipedeHeadTick`; two call `ElementCentipedeSegmentTick`.

| Direct Pascal output | Cases | Bytes | SHA-256 |
|---|---:|---:|---|
| `CENTIP.OUT` | 4 | 463 | `1a067b06cbee0cee154bc6d288de22eaac23869c16663f3bcc846cf20c0feaf0` |
| `CENTIRNG.OUT` (existing aligned-axis probe) | 2 | 106 | `C2C32868915988A0BD834E86FF690C5F38309B74CA453A15B19043A60921EC25` |

## Branch cross-reference

The full-tick `CENTIPR` `follow` case starts its head at `(9,10)` and the player at `(2,2)`, so the X-aligned predicate at `ELEMENTS.PAS:205` is false and the Y-aligned `else if` at `:208` is also false. These are production-compared false outcomes.

Together with the previously verified `CENTIRNG` routes, branch `E2-04-BR-ELEMENTS-0205` is true for the X-aligned case and false for Y-aligned / `CENTIPR follow`; branch `E2-04-BR-ELEMENTS-0208` is true for Y-aligned and false for `CENTIPR follow`. The X-aligned `CENTIRNG` case short-circuits the second `else if`, so it is not counted as a branch-0208 outcome.

## Provenance and limits

- Probe: `tools/pascal-compat/CENTIPR.PAS`; comparator: `tools/pascal-compat/compare-centipede-tick.js`.
- Production capture: `tools/runtime-compat/oop_movement.c::run_centipede_tick_capture_checks`.
- Production callbacks: `third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_centipede_head_tick` and `zoo_e_centipede_segment_tick`.
- Reconstructed Pascal source: `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS`, SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Production source: `third_party/libzoo/src/libzoo/zoo_elements.c`, SHA-256 `ae2f714bc522959cac500cb792442eb266a736567fd3ab6e76a727358a73e9da`.
- Capture harness: `tools/runtime-compat/oop_movement.c`, SHA-256 `d25d636d488e7588bcf9adcf95569e7cfdf6a951d57ea0acad9423ce16fd68c8`.
- Tested production/test harness checkpoint: local `53986ed22d14bd05818142592dc670d29ab816e2`, tree `009ddc3bc168c31f446f5a2909f3ee06d1182ab6`, published code mirror `665a50902cc661288fb76b51ab10335cc8`.

The routes are focused and do not exhaust either callback's branch inventory, board-edge behavior, all follower arrangements, or integrated gameplay. This cross-reference adds one DP comparison only: no new Pascal session, clean-suite, E2-10 fixture, acceptance-case, or blocker-closure credit.
