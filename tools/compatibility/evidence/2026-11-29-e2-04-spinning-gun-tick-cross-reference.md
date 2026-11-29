# E2-04 Spinning Gun tick D/DP cross-reference

**Status:** all six existing Spinning Gun tick traces match the current production callback. Draw behavior and broader interaction coverage remain open.

## Verification

The direct compiled-Pascal output `SPINGUN.OUT` was produced by the existing clean run `2026-11-29-c785d2a-clean-suite` (local reference source commit `c785d2a46b359879cbfacc6fda45af4d128beb6d`, tree `721abc67c9a72ab61b63a7417ff33090bd38416f`). It was reused; no Pascal session was rerun or added to the clean-suite totals.

The production comparator was run against `build/runtime-compatibility/spinning_gun.wasm`:

```powershell
node tools/pascal-compat/compare-spinning-gun.js build/pascal-compat-verification/SPINGUN.OUT build/runtime-compatibility/spinning_gun.wasm
```

Exit code: 0. All **6/6 complete trace rows and 72/72 captured values** match, including player and gun positions, stat count, projectile/shot state, and signed RNG state.

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| `SPINGUN.OUT` | 645 | `0634f1258fbe015d94a4e2df0dbdf6dc8088c02dd5708b77f50ac2b92a065765` |
| Production capture `spinning_gun.wasm` | 2,614 | `e50543f071347b836b9386bdf8ae370e87a5994bd580c035d77f081800ec7311` |
| `tools/pascal-compat/SPINGUN.PAS` | 1,908 | `3789152365a15f189d2c2b5683d994f574c2494fb29c9cd2b66678e7449f450c` |
| `tools/pascal-compat/compare-spinning-gun.js` | 2,595 | `fa40a52ca02fdad89d2b0ca770c33642022d734233ff107625843e84089cfbb9` |
| `tools/runtime-compat/spinning_gun.c` | 4,948 | `8eac782194640f9290154c87ed142f0041334e56df82dad4fba86a98837a7781` |

## Source mapping and limits

- Reconstructed callback: `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS::ElementSpinningGunTick` at line 413; source SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Production callback: `third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_spinning_gun_tick` at line 457; source SHA-256 `ae2f714bc522959cac500cb792442eb266a736567fd3ab6e76a727358a73e9da`.
- The default `tools/pascal-compat/verify.ps1` path compiles `SPINGUN.PAS`, pins `SPINGUN.OUT`, and invokes this comparator.

The six traces do not cover the separate `ElementSpinningGunDraw` callback, every board edge, all target arrangements, or integrated gameplay. This adds one DP comparison and partial callback mapping only: no new Pascal session, clean-suite run, E2-10 fixture, acceptance ID, or blocker-closure credit.
