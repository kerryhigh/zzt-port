# E2-04 player drawing and message timer D/DP cross-reference

**Status:** focused callback routes pass; E2-04 remains open.

## Evidence source and commands

The compiled-Pascal outputs below were produced by the existing clean run `2026-11-29-c785d2a-clean-suite` (local source commit `c785d2a46b359879cbfacc6fda45af4d128beb6d`, tree `721abc67c9a72ab61b63a7417ff33090bd38416f`). Both probes are in `tools/pascal-compat/verify.ps1`'s default direct-probe and comparator path. These four outputs were reused; this record adds no Pascal sessions and does not alter clean-suite counts.

Production-side comparators were rerun against `build/runtime-compatibility/oop_movement.wasm` (207,058 bytes; SHA-256 `0ee2df9bf172a693e4f0e189555847f8c68eead1206df0a1e5b278aa600e5049`):

```powershell
node tools/pascal-compat/compare-draw-surroundings-rng.js build/pascal-compat-verification/DRAWRNG.OUT build/pascal-compat-verification/DRAWCEL.OUT build/runtime-compatibility/oop_movement.wasm
node tools/pascal-compat/compare-message-timer.js build/pascal-compat-verification/MSGTIK.OUT build/pascal-compat-verification/MSGCEL.OUT build/runtime-compatibility/oop_movement.wasm
```

Both commands exited 0. Across the two calls, the current cross-reference adds **2 production differential invocations, 14/14 cases, and 8,643/8,643 compared fields**. The shared runtime suite had already exited 0 for the same harness/WASM during the immediately preceding focused callback run; it was not rerun for these comparators.

## Callback results

### `DrawPlayerSurroundings`

Seven direct cases use RNG seeds `0, 1, 2, 3, 4, 5, 7`. The 77 captured RNG fields match. The ordered logical cell writes match for all 1,736 events and 6,958 event fields, including coordinates, attributes, and CP437 bytes. These are captured playfield writes, not raster pixels.

| Output | Bytes | SHA-256 |
|---|---:|---|
| `DRAWRNG.OUT` | 279 | `67d816ab231ac99d29df8ebc467da6b29d2e17cef3d59701c4f700aee85e1005` |
| `DRAWCEL.OUT` | 21,992 | `ab2a9ba4641b9671d9e26a742a300e5c90568c827db0f134640b13c05cdd2f6d` |

The production implementation is `zoo_draw_player_surroundings` in `third_party/libzoo/src/libzoo/zoo_elements.c`, captured by `run_draw_surroundings_rng_caller_checks` in the runtime harness.

### `ElementMessageTimerTick`

Seven direct cases cover `hold`, `expire-current`, `expire-before`, `nonzero-x`, `byte-wrap`, `zero-x-side-y`, and `zero-wrap`. All 966 callback state fields and the ordered bottom-row events match: 157 events and 642 event fields, including event counts, coordinates, attributes, and CP437 bytes.

| Output | Bytes | SHA-256 |
|---|---:|---|
| `MSGTIK.OUT` | 2,491 | `2d27f0a4446267df0c4b5ab9a3fb2a12ed2fd6a7dc4bc4f088e2e2e1f341a4e8` |
| `MSGCEL.OUT` | 2,095 | `b31cd7a34a39c92cf6afce1f62bdc0b67a6b451ee932c96ccf58e243a53a8c63` |

The production implementation is `zoo_e_message_timer_tick` plus `zoo_board_draw_border` in LibZoo. The capture uses `run_message_timer_capture_checks` and `test_message_video_write` in `tools/runtime-compat/oop_movement.c`.

## Provenance and limits

- Reconstructed Pascal source: `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS`, SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Production source: `third_party/libzoo/src/libzoo/zoo_elements.c`, SHA-256 `ae2f714bc522959cac500cb792442eb266a736567fd3ab6e76a727358a73e9da`.
- Capture harness: `tools/runtime-compat/oop_movement.c`, SHA-256 `d25d636d488e7588bcf9adcf95569e7cfdf6a951d57ea0acad9423ce16fd68c8`.
- Tested production/test harness checkpoint: local commit `53986ed22d14bd05818142592dc670d29ab816e2`, tree `009ddc3bc168c31f446f5a2909f3ee06d1182ab6`; published code mirror `665a50902cc661288fb76b51ab10335cc8c61893` has the same tree.

These are focused direct callback paths. They do not cover every caller and branch, all message/sidebar behavior, complete integrated gameplay, or the authentic shipped `ZZT.EXE`. They add no new Pascal session, clean-suite, E2-10 fixture, acceptance-case, or blocker-closure credit.
