# E2-04 Transporter same-direction exit differential

Date: 2026-11-30  
Evidence class: D+DP for captured final fields; S for the internal branch labels.  
Result: focused direct compiled-Pascal and production comparison passed **5/5 routes and 62/62 printed fields**. E2-04 remains open.

## New route

The added `transport-same-way-chain` fixture places an exit transporter at `(12,10)` with the same `(1,0)` direction as the entry transporter and sends the player through the entry at `(11,10)`. The original `ElementTransporterMove` first tries the non-walkable exit tile, then tests whether the exit points back against the incoming delta. Here `StepX=1` while `-deltaX=-1`, so the reverse-facing condition at `ELEMENTS.PAS:633` is false. No destination is retained; the scan reaches the board edge and the player does not move or produce a transport cue.

The existing reverse-facing route exercises the true side of the same branch and moves to `(13,10)`. Together, those route outcomes cover both source-derived sides of the frozen branch row `E2-04-BR-ELEMENTS-0633`. The predicate value itself is not emitted by Pascal; this remains S route mapping supported by the directly compared D/DP final state.

## Focused verification

Command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TransporterTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Exit code: **0**. The command compiled and ran the direct Turbo Pascal 5.5 probe, rebuilt the extracted production callback harness, ran the shared runtime-compatibility suite, and compared the five Pascal output rows against the production capture. The direct field comparison and runtime suite both passed. This is a focused verification, not the complete clean Engine 2.0 suite.

| Route | Player after touch | Delta after touch | Sound result |
|---|---:|---:|---|
| `transport-open` | (12,10) | (0,0) | priority 3, 16 bytes |
| `transport-reverse-chain` | (13,10) | (0,0) | priority 3, 16 bytes |
| `transport-wrong-way` | (10,10) | (0,0) | none |
| `transport-blocked` | (10,10) | (0,0) | none |
| `transport-same-way-chain` | (10,10) | (0,0) | none |

The five routes matched **62/62** directly printed player coordinates, movement deltas, sound priority/length, and sound bytes. The production harness separately captures move, push, and sound call counts. `TRANSPRT.PAS` does not print an `ElementPushablePush` call count; the expected push in the same-direction route is source-derived, as are the reverse-chain and blocked-exit push expectations.

## Reproduction artifacts and source identity

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| `build/pascal-compat-transporter-touch/TRANSPRT.OUT` | 357 | `84db4ade619ea5272c3cf114bbf9ffd7a95420801dfec07c36e46e9ac872cb6e` |
| `build/runtime-compatibility/transporter.wasm` | 6,430 | `950e227c0af9ed7ab73a99601473f54a8cb6d83495406fdca03572ae1ba7503b` |
| `tools/pascal-compat/TRANSPRT.PAS` | 3,259 | `3883606cd31a2153913cbeabbd0eaf51d620c5000aa1487bf979217d2e32de32` |
| `tools/pascal-compat/compare-transporter-touch.js` | 5,154 | `0992757d4ad4c61c400038000c23dab03ed9a2eff730b652ffabbcb23e4ea581` |
| `tools/runtime-compat/transporter.c` | 5,051 | `6fb07bb987e5782485d25b4b98597ed6c6bb93d4db89ce607d5c1c956967da39` |
| `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS` | 61,379 | `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71` |
| `third_party/libzoo/src/libzoo/zoo_elements.c` | 57,539 | `4eefe794f77c28219ebe4090e39b2ba61173b514808351df88b465e5d3894747` |

The extracted `zoo_e_transporter_move` and `zoo_e_transporter_touch` functions have SHA-256 `1b6af44e5248c403906889cc13ef4897f7f7253c3ac0ce589f9a6baa4c3bc73d` and `c6d23a645424a1dd8b99eede03e0441373c3d01fd714063a3934f667b64087f0`; the production harness rebuilt these current functions for this run.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node v22.19.0; Python 3.13.7.

## Limits

This verifies the same-direction false route and its source-derived branch mapping. It does not emit internal predicate values, record Pascal's push call directly, compare complete tile/stat state, enumerate other transporter orientations, add E2-10 fixture credit, rerun the clean suite, or close E2-04.
