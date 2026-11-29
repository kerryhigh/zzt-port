# E2-04 Star and Transporter draw D/DP cross-reference

**Status:** selected Star and Transporter draw/tick routes pass; full callback coverage remains open.

## Verification

The direct Pascal output `DRAWPRB.OUT` was produced by the existing clean run `2026-11-29-c785d2a-clean-suite` (local source commit `c785d2a46b359879cbfacc6fda45af4d128beb6d`, tree `721abc67c9a72ab61b63a7417ff33090bd38416f`). The default verifier includes the probe output pin and production comparator. No Pascal session was rerun or added to clean-suite totals.

The production comparison was rerun against `build/runtime-compatibility/oop_movement.wasm` (207,058 bytes; SHA-256 `0ee2df9bf172a693e4f0e189555847f8c68eead1206df0a1e5b278aa600e5049`):

```powershell
node tools/pascal-compat/compare-element-draw.js build/pascal-compat-verification/DRAWPRB.OUT build/runtime-compatibility/oop_movement.wasm
```

Exit code: 0. The comparator matched **59 output cases and 290 numeric fields** across Star draws, Transporter draws/ticks, and Player phase paths. The D output is 1,702 bytes, SHA-256 `63e3664e6e6927296612723f1d4250646e506e440bf658afa58b76b0cba82895`.

The source-inventory rows updated here are limited to:

| Callback | Cases | Fields | Coverage |
|---|---:|---:|---|
| `ElementStarDraw` | 9 | 18 | Four character phases at colors 14 and 15, plus color-byte wrap from 255 |
| `ElementTransporterDraw` | 16 | 16 | Four directions across four character phases |
| `ElementTransporterTick` | 16 | 112 | Four directions across four phases with captured tick state and glyph |

The other 18 rows and 144 fields exercise Player tick/draw paths and are covered by the existing Player-specific inventory evidence; they are included in the comparator's total but do not add another Player routine classification here.

## Provenance and limits

- Probe: `tools/pascal-compat/DRAWPRB.PAS`; comparator: `tools/pascal-compat/compare-element-draw.js`.
- Production capture: `tools/runtime-compat/oop_movement.c::run_element_draw_capture_checks`.
- Production callbacks: `third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_star_draw`, `zoo_e_transporter_draw`, and `zoo_e_transporter_tick`.
- Reconstructed Pascal source: `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS`, SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Production source: `third_party/libzoo/src/libzoo/zoo_elements.c`, SHA-256 `ae2f714bc522959cac500cb792442eb266a736567fd3ab6e76a727358a73e9da`.
- Capture harness: `tools/runtime-compat/oop_movement.c`, SHA-256 `d25d636d488e7588bcf9adcf95569e7cfdf6a951d57ea0acad9423ce16fd68c8`.
- Tested production/test harness checkpoint: local `53986ed22d14bd05818142592dc670d29ab816e2`, tree `009ddc3bc168c31f446f5a2909f3ee06d1182ab6`, published source mirror `665a50902cc661288fb76b51ab10335cc8`.

This evidence checks logical glyph, color, and callback state values. It does not compare raster pixels or prove every draw caller/interaction. It adds one DP comparison only: no new Pascal session, clean-suite, E2-10 fixture, acceptance-case, or blocker-closure credit.
