# E2-04 `ElementScrollTick` byte-wrap branch map

**Status:** the existing 256-input direct-Pascal output was re-compared with the current production callback; the single frozen branch row now has D/DP output evidence and an S-derived route map. E2-04-AC001 remains partial.

## Verification

Command:

```powershell
node tools/pascal-compat/compare-scroll-tick.js build/pascal-compat-verification/SCROLLTK.OUT build/runtime-compatibility/oop_movement.wasm
```

Exit code: 0. All **256/256 input colors and 512/512 printed input/result values** matched. This is one new DP invocation and no newly run Pascal session. The comparator calls the actual production `zoo_e_scroll_tick` callback. Its current capture validates the color transition; this result does not claim a separate `BoardDrawTile` cell-write comparison.

## Frozen source branch route map

Branch `E2-04-BR-ELEMENTS-1014`, `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS:1014`:

```pascal
if Board.Tiles[X][Y].Color > $0F then
```

- **True (240 routes):** input colors 15 through 254. The byte increment yields 16 through 255, then the branch resets the output color to 9.
- **False (16 routes):** input colors 0 through 14 increment to 1 through 15; input 255 wraps to 0 before the comparison.
- **Not reached:** none.

The input/result matrix exposes each resulting color, not the internal Boolean or an instrumented branch event. Assignment of each route to true/false is therefore S-derived from the source operation order and controlled input byte. Direct output and current production agree on the resulting values, including the important 255-to-0 wrap.

## Provenance and limits

- Reused direct Pascal output: `build/pascal-compat-verification/SCROLLTK.OUT`, 1,688 bytes, SHA-256 `3e358870c78658965791dc57f5acdff3a98abf96a87f61381a9661ad31c7d8be`; produced in clean run `2026-11-29-c785d2a-clean-suite` from source revision `c785d2a46b359879cbfacc6fda45af4d128beb6d`, tree `721abc67c9a72ab61b63a7417ff33090bd38416f`.
- Probe `tools/pascal-compat/SCROLLTK.PAS` SHA-256 and reconstructed `ELEMENTS.PAS` SHA-256 are pinned in `tools/compatibility/reference_source_hashes.sha256`; no reference source or gameplay semantics were edited for this follow-up.
- Current production capture: `build/runtime-compatibility/oop_movement.wasm`, 222,907 bytes, SHA-256 `e674c34b37f77e858088062369cf241e29d21945f32a50090cdc92913dd9137e`; production source `zoo_elements.c` SHA-256 `4eefe794f77c28219ebe4090e39b2ba61173b514808351df88b465e5d3894747`; harness SHA-256 `2a4cf02bbc9e12fe40f94bb5a18e091907b5430f3c59e617836e56628b17fdfc`.
- Root production recheck was on local commit `f7ee5119ad4cc482ea2f5fb311f410ad49c6e334`, tree `5f547cbf7dd691a19312c6fbaf33b1b17f2c3a17`. Toolchain: Node v22.19.0 and Python 3.13.7; the direct Pascal output was reused from the documented Turbo Pascal 5.5/DOSBox-X clean run.

This updates one existing routine and one frozen branch row. It adds no acceptance ID, clean-suite rerun, E2-10 fixture credit, or blocker closure. Other element callbacks, draw/cell-write integration, and authentic shipped-executable comparison remain open.
