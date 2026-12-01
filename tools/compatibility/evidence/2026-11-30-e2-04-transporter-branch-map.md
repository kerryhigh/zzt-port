# E2-04 ElementTransporterMove branch cross-reference

Date: 2026-11-30  
Evidence class: S for source-derived predicate labels, cross-referencing an existing D/DP route comparison.  
Result: all nine frozen branch-site rows in `ElementTransporterMove` are mapped to the existing four-route fixture. This does not establish complete callback coverage.

## Reused direct evidence

This cross-reference reuses the existing [direct transporter differential](2026-11-29-e2-04-transporter-touch-direct-differential.md); it does not rerun Turbo Pascal, the comparator, or the runtime suite. The compiled Pascal output contains four routes and the existing D/DP comparison passed 4/4 routes and 56/56 printed player, delta, and sound fields:

| Route | Pascal player | Delta after touch | Sound |
|---|---:|---:|---|
| `transport-open` | (12,10) | (0,0) | priority 3, 16 bytes |
| `transport-reverse-chain` | (13,10) | (0,0) | priority 3, 16 bytes |
| `transport-wrong-way` | (10,10) | (0,0) | none |
| `transport-blocked` | (10,10) | (0,0) | none |

The output artifact remains `build/pascal-compat-transporter-touch/TRANSPRT.OUT` (297 bytes, SHA-256 `6837b7192d473c39662c53017dd5f86e2e0cc3786a05d9e5ba8caef0bea79f84`). The existing production capture remains `build/runtime-compatibility/transporter.wasm` (6,375 bytes, SHA-256 `8afe9b13fc319ea6352e1a74c76eb66cd1e3b3ea538ace3e21752c504e3b9490`).

The source-to-artifact check matters because `zoo_elements.c` has later edits outside this callback. The current `ElementTransporterMove` and `ElementTransporterTouch` source extractions have SHA-256 `1b6af44e5248c403906889cc13ef4897f7f7253c3ac0ce589f9a6baa4c3bc73d` and `c6d23a645424a1dd8b99eede03e0441373c3d01fd714063a3934f667b64087f0`, exactly matching the extracted include files used by the retained production capture. The Pascal source, probe, runtime harness, and comparator retain the hashes recorded in the prior differential. The current full `zoo_elements.c` file hash is `4eefe794f77c28219ebe4090e39b2ba61173b514808351df88b465e5d3894747`; the earlier full-file hash differs, so the verification here is specifically for the unchanged extracted transporter functions and harness.

## Source-derived branch routes

The direct probe does not emit internal Pascal predicate values. The following true/false labels are therefore **S**, derived from `TRANSPRT.PAS` setup, the pinned `ELEMENTS.PAS` source order, and the final D/DP results above. They are not direct branch instrumentation.

| Frozen branch | Source-derived route map | Evidence limit |
|---|---|---|
| `E2-04-BR-ELEMENTS-0605` | True: open, reverse-chain, blocked. False: wrong-way. | Final moved/no-move result agrees; predicate itself is not printed. |
| `E2-04-BR-ELEMENTS-0611` | `repeat` body entered for all three aligned routes; wrong-way does not reach it. Open/reverse terminate at a walkable landing; blocked scans to the board edge. | S only: loop iterations and tile reads are not captured. |
| `E2-04-BR-ELEMENTS-0615` | False: open and reverse-chain scans. True: blocked route after the first solid candidate remains unusable. Wrong-way does not reach it. | Board-edge traversal is inferred from source termination and the blocked final output. |
| `E2-04-BR-ELEMENTS-0617` | True: open/reverse candidates and the first blocked candidate. False: blocked route's subsequent candidates while `isValidDest` stays false. | Source predicate labels; no internal boolean output. |
| `E2-04-BR-ELEMENTS-0620` | False: open landing. True: reverse transporter and blocked solid. | `ElementPushablePush` effects in the direct Pascal probe are not instrumented. |
| `E2-04-BR-ELEMENTS-0623` | True: open landing and reverse-chain empty landing. False: reverse transporter and blocked solid. | Predicate labels are source-derived; whole board changes are outside this probe. |
| `E2-04-BR-ELEMENTS-0631` | True: reverse-chain transporter. False: open and blocked routes. | The wrong-way route never enters the loop. |
| `E2-04-BR-ELEMENTS-0633` | True: reverse-facing exit in the reverse-chain route. | False direction on a same-way or wrong-way exit is not covered. |
| `E2-04-BR-ELEMENTS-0638` | True: open and reverse-chain routes. False: blocked route. | Wrong-way does not reach this post-loop test. |

Inventory rows retain stable IDs and now reference `TRANSPRT.PAS`, the comparator, production capture, and both evidence files. Rows with route outcomes are classified `D+DP+S` to distinguish the compared final behavior from source-derived branch labels; the `repeat` row is `S` only. No new acceptance cases were added. Other transporter orientations, complete tile/stat effects, the missing false route at line 633, integrated interactions, clean-suite rerun, and E2-10 fixture credit remain open.
