# E2-04 `ElementStarDraw` color-wrap branch map

**Status:** the frozen `Color > 15` branch has matched D/DP output and an S route map. The callback and E2-04 remain partial.

## Verification

Ran the current element-draw comparator against the retained direct-Pascal `DRAWPRB.OUT` and the current production capture:

```powershell
node tools/pascal-compat/compare-element-draw.js build/pascal-compat-element-draw/DRAWPRB.OUT build/runtime-compatibility/oop_movement.wasm
```

Exit code: 0. The complete current comparator matrix matched **166/166 rows and 512/512 production values**. The selected `ElementStarDraw` partition is **9/9 rows and 18/18 character/color values**, including the selected branch input cases. The comparator ran again on 2026-11-30; this adds one DP invocation and no new unique acceptance cases or integrated replay fixtures.

## Branch route mapping

Frozen branch ID: `E2-04-BR-ELEMENTS-0673`, source `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS:673`.

| Source outcome | Direct Pascal cases | Observed stored color |
|---|---|---|
| True (`Color > 15`) | `star-15`, phase 0; `star-14`, phase 1 | 9; 9 |
| False | `star-15`, phases 1–3; `star-14`, phases 0, 2, and 3 | 10, 11, 12; 15, 10, 11 |
| False | `star-255`, phase 0 | 0 |
| Not reached | none | — |

The route labels are source-derived from Pascal's post-increment test. Each four-phase `CaptureStar` call reuses one tile, so the color carried into each phase is the prior phase's result. The direct output supplies the character and resulting color; the Pascal probe does not emit an explicit predicate value. The 255-to-0 case preserves the byte-wrapping behavior before the comparison.

## Provenance

- Direct Pascal output reused from `2026-11-29-e2-04-conveyor-draw-cycle-matrix`: `build/pascal-compat-element-draw/DRAWPRB.OUT`, 3,494 bytes, SHA-256 `f0fdba2171cd680daee04e4c60a89f9a384be45e39a3cf2e62886a55a1f17848`.
- That output was produced by `tools/pascal-compat/verify.ps1 -ElementDrawOnly` under Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`) and DOSBox-X 2022.09.0 (executable SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`). No Pascal session was run for this follow-up.
- Probe source `tools/pascal-compat/DRAWPRB.PAS` SHA-256 `47347da1148d67875b9df71222abd232ab96c249e3d43c1eda97dddb09f6ae1b`; its bytes match the fixture at the recorded direct-output source revision `df8731f7bbcca11b65b0cc6c03b9e0add794f75c`.
- Reconstructed Pascal engine source SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Current production source `third_party/libzoo/src/libzoo/zoo_elements.c` SHA-256 `4eefe794f77c28219ebe4090e39b2ba61173b514808351df88b465e5d3894747`.
- Current production capture `build/runtime-compatibility/oop_movement.wasm`: 222,907 bytes, SHA-256 `e674c34b37f77e858088062369cf241e29d21945f32a50090cdc92913dd9137e`.
- Recheck root revision: local commit `0b9642f6d11e23519e4caf7b822e608dd6ce21c7`, tree `3a305a5ff59ac20f6c92357dbf064bc79ee8a75a`; Node v22.19.0, Python 3.13.7.

The branch's source route mapping is S evidence; the direct Pascal output and production comparison are D and DP evidence. This does not verify other Star draw callers or interactions, does not add an E2-10 fixture, and closes no release blocker.
