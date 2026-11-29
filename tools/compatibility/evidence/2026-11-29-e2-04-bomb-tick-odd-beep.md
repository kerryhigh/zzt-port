# E2-04 / E2-08 BombTick parity cue differential

## Result

Direct compiled-Pascal and shared-production captures match all **6/6 cases and 138/138 state and logical-sound fields** (23 fields per case). This closes the uncovered odd-beep route in the existing branch row `E2-04-BR-ELEMENTS-0573`; it adds no acceptance IDs and does not close E2-04-AC003 or E2-08-AC003.

The new `P1=4` fixture decrements to `P1=3` and queues priority-1 bytes `[245,1]`. The existing `P1=3` fixture decrements to `P1=2` and queues `[248,1]`. The remaining captured routes are idle fuse, the complete six-note warning melody, detonation/removal, and negative input wrapping to byte value 255 then decrementing to 254 with `[248,1]`.

## Direct comparison

The probe calls the original reconstructed Pascal `ElementDefs[E_BOMB].TickProc(1)`. The production capture calls LibZoo's actual `zoo_e_bomb_tick` callback. The comparator checks all 23 captured fields for each of the six routes. No production gameplay code changed.

The focused command compiles the reconstructed Pascal engine and probe, runs the production runtime suite, then compares BombTouch and BombTick output:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BombTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Exit code: **0**. The direct Pascal engine build and probe, production runtime suite, BombTouch comparison (3/3 cases, 84/84 fields), and BombTick comparison (6/6 cases, 138/138 fields) all passed.

## Captured cues

| Route | Result |
| --- | --- |
| Fuse zero | No countdown event |
| Odd countdown (`P1=4` becomes 3) | Priority 1, `[245,1]` |
| Even countdown (`P1=3` becomes 2) | Priority 1, `[248,1]` |
| Warning threshold (`P1=2` becomes 1) | Priority 1, `[96,1,80,1,64,1,48,1,32,1,16,1]` |
| Detonation (`P1=1` becomes 0) | Bomb stat removed and underlying tile restored |
| Negative byte input | `-1` stores as 255, decrements to 254, emits `[248,1]` |

The warning route resets only the sound-playing/queue state immediately before the final warning tick so the prior beep cannot suppress the warning request. The same deterministic setup is used in both probes. Physical speaker output is not compared.

## Reproducibility record

- **Date:** 2026-11-29
- **Source commit:** local `cfacfade4072a1f867a810ddcc96a1a235317b8e`, tree `1689d3e14a7fb6ce0655c0e97270888808ff83d2`
- **Published mirror:** [`0444aabd778189f5d9087130240fb5ff78c8dd5f`](https://github.com/kerryhigh/zzt-port/commit/0444aabd778189f5d9087130240fb5ff78c8dd5f); remote tree matches the local tree
- **Reference source:** `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS`, SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`
- **Production source:** `third_party/libzoo/src/libzoo/zoo_elements.c`, SHA-256 `AE2F714BC522959CAC500CB792442EB266A736567FD3AB6E76A727358A73E9DA`
- **Probe:** `tools/pascal-compat/BOMBPRB.PAS`, SHA-256 `1E88FDE336F02970B8B62AEA1584767E4C5BE712E9F48E2F85CB4C32B8DB0AB7`
- **Comparator:** `tools/pascal-compat/compare-bomb-tick.js`, SHA-256 `6896466287D41C8FC8FA1D82CD34830964BD656DA6D713D12FB16CD1D953BEDF`
- **Production capture:** `tools/runtime-compat/oop_movement.c`, SHA-256 `62BBC0D19C41B6F387FE3702DA7EAB717E709319BA5591912685F1A64C10A538`
- **Turbo Pascal:** Borland Turbo Pascal 5.5 `TPC.EXE`, SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`
- **DOSBox-X:** 2022.09.0, executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`
- **Node:** v22.19.0
- **Python:** 3.13.7
- **Pascal output:** `build/pascal-compat-bomb-touch/BOMB.OUT`, 719 bytes, SHA-256 `471D29EF5FE9ED0DDD8041EB84B69D6FD086D83156F162045AFD28032C8B1875`
- **Production test capture:** `build/runtime-compatibility/oop_movement.wasm`, 194,241 bytes, SHA-256 `3548ED49B5BFE60EA216A401FA25F49809C719406000189B1F932EB5FD40C79`

The Pascal runner stages a copy under ignored build output and compiles the unmodified reconstructed engine units. Instrumentation captures deterministic state and queue output only; it does not change reference gameplay semantics. Proprietary compiler and emulator binaries remain external dependencies.

## Scope and remaining work

The existing parity branch row now has direct D/DP coverage. E2-04's complete callback inventory and integrated interaction gate remain open; E2-08 still has other sound producers and timer/output boundaries to verify. This focused result adds no integrated replay fixture, clean-suite credit, or blocker closure.
