# E2-04 Blink Wall tick D/DP cross-reference

**Status:** the two existing Blink Wall tick routes match the current production callback. Full callback and integrated interaction coverage remain open.

## Verification

`BLINKPRB.OUT` was produced by the existing clean run `2026-11-29-c785d2a-clean-suite` (local reference source commit `c785d2a46b359879cbfacc6fda45af4d128beb6d`, tree `721abc67c9a72ab61b63a7417ff33090bd38416f`). This direct compiled-Pascal output was reused; no Pascal session was rerun or added to clean-suite totals.

The production comparator was run against `build/runtime-compatibility/oop_movement.wasm` (207,058 bytes; SHA-256 `0ee2df9bf172a693e4f0e189555847f8c68eead1206df0a1e5b278aa600e5049`):

```powershell
node tools/pascal-compat/compare-blink-wall-tick.js build/pascal-compat-verification/BLINKPRB.OUT build/runtime-compatibility/oop_movement.wasm
```

Exit code: 0. Both cases and **42/42 captured numeric fields** match. The routes exercise a right-empty and left-empty opening, player damage/message state, Blink Wall phase/timer state, tile colors and under-tile state, and the original left-check/right-move quirk.

| Direct Pascal output | Cases | Fields | Bytes | SHA-256 |
|---|---:|---:|---:|---|
| `BLINKPRB.OUT` | 2/2 | 42/42 | 253 | `278e02c2c58852d592cce8f62183d2881d6998af606529e52f8a58a03ea6e4c5` |

## Source mapping and limits

- Probe: `tools/pascal-compat/BLINKPRB.PAS`, SHA-256 `61f1afbcabae13090b35d4d9a680b0dd06051d5465e5f63f496447257e23953e`.
- Comparator: `tools/pascal-compat/compare-blink-wall-tick.js`, SHA-256 `3badf548f084f768cc00aedd2e9a03c90cfa61e6358ee5f7cb578fece110fa15`.
- Reconstructed callback: `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS::ElementBlinkWallTick` at line 802; source SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Production callback: `third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_blink_wall_tick` at line 841; source SHA-256 `ae2f714bc522959cac500cb792442eb266a736567fd3ab6e76a727358a73e9da`.
- Capture: `tools/runtime-compat/oop_movement.c::run_blink_wall_tick_capture_checks`; harness SHA-256 `d25d636d488e7588bcf9adcf95569e7cfdf6a951d57ea0acad9423ce16fd68c8`.
- Production capture WASM: 207,058 bytes; SHA-256 `0ee2df9bf172a693e4f0e189555847f8c68eead1206df0a1e5b278aa600e5049`.

This focused comparison does not cover all Blink Wall phases, ray colors and lengths, board edges, all collision outcomes, sound-state changes, or integrated gameplay. It adds one DP comparison and source-inventory mapping only: no new Pascal session, clean-suite run, E2-10 fixture, acceptance ID, or blocker-closure credit.
