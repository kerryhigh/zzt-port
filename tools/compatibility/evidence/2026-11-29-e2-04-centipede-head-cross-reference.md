# E2-04 Centipede head aligned-axis D/DP cross-reference

**Status:** two aligned-axis caller routes pass; the full head callback remains partial.

## Verification

The direct Pascal output was reused from the existing clean run `2026-11-29-c785d2a-clean-suite` (local source commit `c785d2a46b359879cbfacc6fda45af4d128beb6d`, tree `721abc67c9a72ab61b63a7417ff33090bd38416f`). The default verifier includes `CENTIRNG.PAS`, its output pin, and the production comparator. No Pascal session was rerun or added to clean-suite counts.

The production differential was rerun against `build/runtime-compatibility/oop_movement.wasm` (207,058 bytes; SHA-256 `0ee2df9bf172a693e4f0e189555847f8c68eead1206df0a1e5b278aa600e5049`):

```powershell
node tools/pascal-compat/compare-centipede-rng.js build/pascal-compat-verification/CENTIRNG.OUT build/runtime-compatibility/oop_movement.wasm
```

Exit code: 0. Both aligned-axis routes matched **2/2 cases and 34/34 numeric fields**, including the RNG range/value, final seed words, head position/direction, and source/destination tile element/color. The cross-reference adds one DP invocation and no direct Pascal session, clean-suite, E2-10, acceptance-case, or blocker-closure credit.

## Frozen branch rows

- `E2-04-BR-ELEMENTS-0205`, `ELEMENTS.PAS:205`: true in the X-aligned case and false in the Y-aligned case. Both outcomes are directly compared.
- `E2-04-BR-ELEMENTS-0208`, `ELEMENTS.PAS:208`: true in the Y-aligned case. The X-aligned case takes the prior `if` branch and short-circuits this `else if`. The false outcome is now covered separately by the full-tick `CENTIPR follow` route; see [Centipede tick cross-reference](2026-11-29-e2-04-centipede-tick-cross-reference.md).

The probe fixes `RandSeed=0`, initializes explicit player/head stats and tiles, and invokes the original `ElementDefs[E_CENTIPEDE_HEAD].TickProc(1)`. Its seed preview is restored before the callback call. The production harness invokes the shared Centipede callback with a deterministic random hook; it does not substitute a separate gameplay model.

## Provenance and limits

- Probe: `tools/pascal-compat/CENTIRNG.PAS`.
- Oracle output: `build/pascal-compat-verification/CENTIRNG.OUT`, 106 bytes, SHA-256 `C2C32868915988A0BD834E86FF690C5F38309B74CA453A15B19043A60921EC25`.
- Comparator: `tools/pascal-compat/compare-centipede-rng.js`.
- Production capture: `tools/runtime-compat/oop_movement.c::run_centipede_rng_caller_checks`.
- Production implementation: `third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_centipede_head_tick` and `third_party/libzoo/src/libzoo/zoo_random.h::zoo_random_next`.
- Reconstructed Pascal source: `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS`, SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Current production/test harness source checkpoint: local `53986ed22d14bd05818142592dc670d29ab816e2`, tree `009ddc3bc168c31f446f5a2909f3ee06d1182ab6`, published code mirror `665a50902cc661288fb76b51ab10335cc8c61893` with the same tree.
- Earlier direct capture checkpoint: local `9354bbb831a7e667c2cb053d5324f7280219def1`, published as `d7aa1239c1898ae0a78bd92e9240a38d5c4cf359` with the same source tree.

Only the two aligned-axis Random(10) paths are covered by this probe. The separate full-tick Centipede probe adds chain-follow/reversal and segment routes, but remaining movement, blockage, follower, player-interaction, and caller cases remain open under E2-04/E2-07.
