# E2-04 default element callbacks

**Status:** focused direct Pascal/production comparison passed; E2-04 remains open.

## What was verified

The probe initializes the reconstructed engine with `WorldCreate`, then invokes `ElementDefs[E_EMPTY].TickProc`, `TouchProc`, and `DrawProc` through the actual Pascal element-definition table. It seeds `CurrentTick=123`, health `73`, tile color `$B2`, glyph `Z`, and touch deltas `(7,-5)`. It snapshots the canaries after each callback. The direct Pascal result is `123 73 178 7 -5 123 73 178 63 123 73 178 0`:

- After default tick, `CurrentTick`, health, and tile color remain `123`, `73`, and `178`.
- After default touch, the deltas remain `(7,-5)` and the same state canaries remain unchanged.
- After default draw, the glyph is `?` (63) and the same state canaries remain unchanged.
- Empty keeps `HasDrawProc=false`; ordinary `BoardDrawTile` therefore does not call this draw procedure for Empty. The probe invokes the procedure directly to verify its assigned default behavior.

The production capture invokes the corresponding callbacks from `zoo_element_defs[ZOO_E_EMPTY]` after `zoo_world_create` and captures the same callback-boundary snapshots. All 13 output/state fields matched. This is one case exercising three routine rows, not three separate test cases.

## Verification record

- **Evidence:** D+DP, one direct compiled-Pascal session, one direct differential, 1/1 case and 13/13 fields matched. The initial combined seven-field capture was strengthened to callback-boundary snapshots; only the latest single case/comparison is counted.
- **Command:** `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -DefaultCallbacksOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'`
- **Exit codes:** focused runner 0; shared runtime compatibility suite 0; comparator 0.
- **Toolchain:** Borland Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; DOSBox-X 2026.10.01 executable SHA-256 `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`; Android NDK 27.2.12479018 / Clang 18.0.3; Node v22.19.0; Python 3.13.7.
- **Reference source:** `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS` SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`. No oracle gameplay semantics were modified or instrumented.
- **Production source:** `third_party/libzoo/src/libzoo/zoo_elements.c` SHA-256 `ae2f714bc522959cac500cb792442eb266a736567fd3ab6e76a727358a73e9da`; boundary-snapshot harness `tools/runtime-compat/oop_movement.c` SHA-256 `d25d636d488e7588bcf9adcf95569e7cfdf6a951d57ea0acad9423ce16fd68c8`.
- **Oracle output:** `DEFCB.OUT`, 44 bytes, SHA-256 `7dc4e7183adebf1a0a04e47474bbc5cc0f111d54f812e2948404900a226b2c89`.
- **Production capture:** `oop_movement.wasm`, 207,058 bytes, SHA-256 `0ee2df9bf172a693e4f0e189555847f8c68eead1206df0a1e5b278aa600e5049`.
- **Tested source checkpoint:** local commit `53986ed22d14bd05818142592dc670d29ab816e2`, tree `009ddc3bc168c31f446f5a2909f3ee06d1182ab6`.
- **Published checkpoint:** [`665a50902cc661288fb76b51ab10335cc8c61893`](https://github.com/kerryhigh/zzt-port/commit/665a50902cc661288fb76b51ab10335cc8c61893); GitHub integration confirmed the commit and fetched the boundary-snapshot Pascal probe from `main` with its expected blob SHA.

## Scope limits

This comparison covers the default callbacks as assigned to Empty. It does not verify callback-pointer mapping for every element, normal board rendering of a draw callback, integrated interactions, or the authentic shipped `ZZT.EXE`. It earns no clean full-suite count, E2-10 fixture credit, acceptance-case change, or blocker closure. The other element callback branches and integrated gameplay remain in the frozen E2-04 scope.
