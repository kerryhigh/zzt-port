# E2-04 `ElementSlimeTick` branch map

**Status:** five frozen `ElementSlimeTick` branches have D/DP callback output plus S route mappings. AC001 remains partial.

## Verification

The direct Pascal output was reused from clean suite `2026-11-29-c785d2a-clean-suite`; the fixture source is unchanged from that run. The current production capture was compared with:

```powershell
node tools/pascal-compat/compare-slime-tick.js build/pascal-compat-verification/SLIMEPRB.OUT build/runtime-compatibility/oop_movement.wasm
```

Exit code: 0. All **5/5 cases and 200/200 captured fields** matched. This follow-up adds one DP invocation and no new Pascal session. The comparator calls the actual production `zoo_e_slime_tick` callback.

## Frozen source branch routes

The probe cases are: case 1 growth delay with all neighbors open; case 2 all four neighbors open; case 3 only east open; case 4 all four neighbors Solid; and case 5 north/south open, with a parent spread followed by a child tick. Case 1 enters the delay arm; cases 2–5 first enter the spread arm. Case 5's child then takes the delay arm after inheriting P2.

| Branch ID and predicate | True routes | False routes | Not reached |
|---|---|---|---|
| `E2-04-BR-ELEMENTS-0732` `P1 < P2` | `case-1-delay`, `case-5-child-delay` | `case-2-all-open`, `case-3-east-only`, `case-4-trapped`, `case-5-parent-spread` | none |
| `E2-04-BR-ELEMENTS-0741` `for dir := 0 to 3` | Body entered for `case-2`, `case-3`, `case-4`, and `case-5-parent` | Loop exits after direction 3 for those same four routes | `case-1-delay`, `case-5-child-delay` |
| `E2-04-BR-ELEMENTS-0742` neighbor `Walkable` | All directions in `case-2`; East in `case-3`; North/South in `case-5-parent` | None in `case-2`; North/South/West in `case-3`; all in `case-4`; West/East in `case-5-parent` | `case-1-delay`, `case-5-child-delay` |
| `E2-04-BR-ELEMENTS-0743` `changedTiles = 0` before first move | First walkable direction in `case-2`, only East in `case-3`, first North in `case-5-parent` | Later walkable directions in `case-2`; second walkable South in `case-5-parent` | `case-1-delay`, `case-4-no-open`, `case-5-child-delay` |
| `E2-04-BR-ELEMENTS-0758` `changedTiles = 0` after scan | `case-4-no-open` | `case-2-all-open`, `case-3-east-only`, `case-5-parent-spread` | `case-1-delay`, `case-5-child-delay` |

The route outcomes are source-derived from `SLIMEPRB.PAS` inputs and the Pascal control flow. The probe captures final stats and tiles, not internal Boolean values, loop counters, or branch events. The D/DP comparison verifies the resulting callback state; this record does not claim direct instrumentation of predicates.

## Provenance

- Direct Pascal output: `build/pascal-compat-verification/SLIMEPRB.OUT`, 557 bytes, SHA-256 `ec6ce0fac5793ea8605ec23e57baa7387e7e896534cdd950a0ecdc21c52440de`; it matches the output in `build/pascal-compat-investigation/SLIMEPRB.OUT`.
- Probe `tools/pascal-compat/SLIMEPRB.PAS` SHA-256 `3c59c909290b00a175549309906783438cdd1b6e348847a3c7601abc4f32c6df`; the fixture bytes match direct-output source revision `c785d2a46b359879cbfacc6fda45af4d128beb6d`, tree `721abc67c9a72ab61b63a7417ff33090bd38416f`.
- Reconstructed Pascal engine source SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Direct compiled-Pascal toolchain for the reused clean output: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2026.10.01 (executable SHA-256 `b8d6a5d0fb7c6c3bb4ce18bb3e306eed77f0865b898e262322ac94c7d11971d3`). No Pascal session was run for this follow-up.
- Current production capture `build/runtime-compatibility/oop_movement.wasm`: 222,907 bytes, SHA-256 `e674c34b37f77e858088062369cf241e29d21945f32a50090cdc92913dd9137e`; `zoo_elements.c` SHA-256 `4eefe794f77c28219ebe4090e39b2ba61173b514808351df88b465e5d3894747`; capture harness SHA-256 `2a4cf02bbc9e12fe40f94bb5a18e091907b5430f3c59e617836e56628b17fdfc`.
- Recheck root commit `5fd7fc6785bac9f346539d79c07313a7ac363eb9`, tree `754847920a884652b3fcb269a325548197c23343`; Node v22.19.0, Python 3.13.7.

This verifies selected routes for one callback only. Other element callback branches, integrated Slime interactions, and the authentic shipped DOS executable remain open. It adds no acceptance case, E2-10 fixture, clean-suite result, or blocker closure.
