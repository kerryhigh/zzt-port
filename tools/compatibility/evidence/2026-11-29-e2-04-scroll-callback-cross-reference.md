# E2-04 Scroll tick/touch D/DP cross-reference

**Status:** the complete 8-bit Scroll tick transition set and two Scroll-touch text-window routes match the current production implementation. Remaining callback and integrated coverage is open.

## Verification

The direct compiled-Pascal outputs below were produced during the existing clean run `2026-11-29-c785d2a-clean-suite` (local reference source commit `c785d2a46b359879cbfacc6fda45af4d128beb6d`, tree `721abc67c9a72ab61b63a7417ff33090bd38416f`). All were reused; no Pascal sessions were rerun or added to clean-suite totals.

The existing comparators were run against `build/runtime-compatibility/oop_movement.wasm` (207,058 bytes; SHA-256 `0ee2df9bf172a693e4f0e189555847f8c68eead1206df0a1e5b278aa600e5049`):

```powershell
node tools/pascal-compat/compare-scroll-tick.js build/pascal-compat-verification/SCROLLTK.OUT build/runtime-compatibility/oop_movement.wasm
node tools/pascal-compat/compare-scroll-touch.js build/pascal-compat-verification/SCROLLTH.OUT build/pascal-compat-verification/SCROLLCE.OUT build/pascal-compat-verification/SCROLLSC.OUT build/runtime-compatibility/oop_movement.wasm
```

Both exited 0.

| Callback | Cases and fields | Verified behavior |
|---|---:|---|
| `ElementScrollTick` | 256/256 color-byte inputs; 512/512 numeric fields | Every input color byte from 0 through 255, including the 15-to-9 reset and 255-to-0 wrap. |
| `ElementScrollTouch` | 2/2 title/line cases; 9,782/9,782 ordered cell events (39,128/39,128 event fields); 8,000/8,000 final screen bytes | Default/custom title and two text lines, exact ordered text-window writes, final 80×25 screen restoration, and the consumed Scroll removal draw. |

## Source and output mapping

| Direct Pascal output | Bytes | SHA-256 |
|---|---:|---|
| `SCROLLTK.OUT` | 1,688 | `3e358870c78658965791dc57f5acdff3a98abf96a87f61381a9661ad31c7d8be` |
| `SCROLLTH.OUT` | 313 | `b855e2aec16ebbe9e26ee074e73db4896f62b7e4ecd4a3f6d2e89e994899a31c` |
| `SCROLLCE.OUT` | 212,997 | `ea6e0cf491b95c7025155f09659578721090a15670b188bd48a90a8ddf878df2` |
| `SCROLLSC.OUT` | 29,293 | `d78f8db3a6040a62e14785c95532681cadaa84c17b50fef34a92738835dfeab2` |

- `tools/pascal-compat/SCROLLTK.PAS` / `compare-scroll-tick.js`; the Pascal program invokes `ElementDefs[E_SCROLL].TickProc` for each color byte.
- `tools/pascal-compat/SCROLLTH.PAS` / `compare-scroll-touch.js`; the Pascal program invokes `ElementDefs[E_SCROLL].TouchProc` and captures text-window rows, ordered cell writes, and the final screen.
- Reconstructed callbacks: `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS::ElementScrollTick` at line 1010 and `ElementScrollTouch` at line 1021; the full source SHA-256 is `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Production callbacks: `third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_scroll_tick` at line 1079 and `zoo_e_scroll_touch` at line 1088; the full source SHA-256 is `ae2f714bc522959cac500cb792442eb266a736567fd3ab6e76a727358a73e9da`.
- Capture harness: `tools/runtime-compat/oop_movement.c`, SHA-256 `d25d636d488e7588bcf9adcf95569e7cfdf6a951d57ea0acad9423ce16fd68c8`.

The Scroll touch comparison is focused and does not establish every text-window caller, selection/close path, or integrated gameplay interaction. No acceptance ID or status changes; this cross-reference adds two DP invocations only, with no new direct-Pascal session, clean-suite run, E2-10 fixture, or blocker closure.
