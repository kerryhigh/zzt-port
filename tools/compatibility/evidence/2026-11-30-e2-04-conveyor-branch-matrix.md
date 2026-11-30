# E2-04 Conveyor callback branch matrix

Status: **focused D/DP differential passed; branch outcomes source-mapped**. E2-04 and E2-04-AC003 remain partial.

## Direct verification

The focused runner rebuilt the reconstructed Pascal units with Turbo Pascal 5.5, compiled and ran `CONVPRB.PAS` in DOSBox-X, ran the production runtime compatibility suite, compared the callback output against the production capture, and compared the Pascal output to `CONV-TICK.EXPECTED`.

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -ConveyorTickOnly -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'`
- Result: exit 0; engine-unit build 0; direct Pascal run 0; runtime compatibility suite 0; production differential 0; expected pin matched.
- Routes: 7/7; captured output fields: 1,015/1,015.
- Ordered `VideoWriteText` events: 53/53; tuple fields: 265/265; per-route event counts: 9, 9, 10, 8, 7, 1, 9.
- Capture capacity: 16 events per route; maximum: 10; overflow: false.
- Routes: `cw-boulder`, `ccw-boulder`, `cw-bomb-stat`, `cw-adjacent-solid`, `cw-terminal-solid`, `cw-solid-ring`, and `cw-adjacent-boulders`.
- The first six Pascal output rows are byte-for-byte unchanged from the prior pin. The new seventh route places two pushable Boulders next to each other, so the next-tile pushability test has both outcomes in the matrix.

The direct probe captures all three stat records, the conveyor center and eight ring tiles, and ordered draw writes. Its only oracle intervention is routing `VideoWriteText` through the probe's capture-only `QuietWrite`; the reconstructed `ELEMENTS.PAS` gameplay source was not modified. Production captures writes through the test harness while invoking the real shared conveyor callback. The compared output includes the supplied direction value and resulting state; it does not expose Pascal local branch booleans.

## Source-mapped branch outcomes

`D+DP` means direct compiled-Pascal output and a production differential. `S` marks the mapping from controlled fixture contents to the source condition's true/false outcome. Branch booleans and repeat counters are not instrumented, so the outcome mapping is explicitly source-derived; the result-state and write traces are directly compared.

| Frozen inventory ID | Source condition | True route(s) | False route(s) |
| --- | --- | --- | --- |
| `E2-04-BR-ELEMENTS-0457` | `direction = 1` | 1, 3–7 | 2 |
| `E2-04-BR-ELEMENTS-0467` | first `repeat` / `until i = iMax` | All routes execute 8 bodies; exit predicate becomes true after body 8 | Exit predicate remains false after bodies 1–7 in every route |
| `E2-04-BR-ELEMENTS-0470` | `Element = E_EMPTY` | 1–5, 7 | 1–7 |
| `E2-04-BR-ELEMENTS-0472` | `not ElementDefs[Element].Pushable` | 4–6 | 1–3, 7 |
| `E2-04-BR-ELEMENTS-0479` | second `repeat` / `until i = iMax` | All routes execute 8 bodies; exit predicate becomes true after body 8 | Exit predicate remains false after bodies 1–7 in every route |
| `E2-04-BR-ELEMENTS-0481` | `canMove` | 1–5, 7 | 4–6 |
| `E2-04-BR-ELEMENTS-0482` | `ElementDefs[Element].Pushable` | 1–4, 7 | 1–5, 7 |
| `E2-04-BR-ELEMENTS-0485` | `ElementDefs[Element].Cycle > -1` | 3 | 1, 2, 4, 7 |
| `E2-04-BR-ELEMENTS-0496` | next ring tile is not pushable | 1–4, 7 | 7 |
| `E2-04-BR-ELEMENTS-0503` | `Element = E_EMPTY` while `canMove` is false | 4, 5 | 5, 6 |
| `E2-04-BR-ELEMENTS-0505` | `not ElementDefs[Element].Pushable` while `canMove` is false | 6 | 5 |

Routes can contribute to both outcomes when a loop encounters different ring tiles or `canMove` changes during the callback. Route numbers refer to the ordered list above. The shared helper's source order and loop semantics determine the source mapping; no reference gameplay semantics were changed to produce it.

## Reproducibility

- Reconstructed Pascal source: `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS`, SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71` (unchanged by this probe).
- Production source: `third_party/libzoo/src/libzoo/zoo_elements.c`, SHA-256 `4eefe794f77c28219ebe4090e39b2ba61173b514808351df88b465e5d3894747` (unchanged by this probe).
- Probe: `tools/pascal-compat/CONVPRB.PAS`, SHA-256 `7e4e4cf9493a8dfb6b4cb85d62d5181883020cd8de40cc0ddd4ce31b5e3074c8`.
- Comparator: `tools/pascal-compat/compare-conveyor-tick.js`, SHA-256 `06a05f4c371ef598fe4950d04463b5d14a439375707e6563dcc5595d86cb33b7`.
- Production capture harness: `tools/runtime-compat/oop_movement.c`, SHA-256 `1f25d170c8c5220ca753188f7840423d5f51e530e3fade7135be8349d6fcfaf3`.
- Direct Pascal output and pin: 2,794 bytes, SHA-256 `46e8bd185cafb56e22cec7b79f7148e635baf18aecad364591f74b687e4b4ea0`; pin Git blob `68c0df08694a7951e18e1c7acf787a302b8d8782`.
- Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0 SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node `v22.19.0`; Python `3.13.7`.
- Tested local source checkpoint: `cb184f17ac64a0e15686fd51af3008f59b19d8d8`, tree `42601d98529309b123e425dd376ebbd3a2bae751`. Published equivalent checkpoint: `0c513bdb170ade10b843a384e6deaf1bedc534a2`, with the same tree, verified through the GitHub integration.

This focused run adds no frozen acceptance IDs, no integrated replay fixture, no clean-suite credit, and no blocker closure. RNG and sound callback outputs, broader conveyor caller contexts, integrated conveyor gameplay, and the authentic shipped `ZZT.EXE` comparison remain outstanding under E2-04.
