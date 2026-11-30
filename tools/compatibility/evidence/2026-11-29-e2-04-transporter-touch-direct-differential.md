# E2-04 ElementTransporterTouch direct differential

**Date:** 2026-11-29  
**Result:** passed focused direct compiled-Pascal/production comparison (**D+DP**); runtime regression suite passed (**P**).  
**Acceptance status:** E2-04 remains open. No frozen acceptance case, integrated fixture, clean-suite result, or release blocker is closed by this focused run.

## Compared routes

`TRANSPRT.PAS` calls `ElementDefs[E_TRANSPORTER].TouchProc` for four routes: aligned transport, a reverse-facing transporter chain, wrong-way entry, and a blocked exit. The output records player coordinates, both movement deltas, sound priority and length, and every sound byte. One direct Pascal session and one D/DP comparison passed: **4/4 routes and 56/56 directly recorded fields matched**.

The production harness runs the actual `zoo_e_transporter_touch` and `zoo_e_transporter_move` function bodies extracted from `third_party/libzoo/src/libzoo/zoo_elements.c`. It captures the movement route, push call count, and sound call. The success routes move from `(10,10)` to the same destinations recorded by Pascal, `(12,10)` and `(13,10)`; wrong-way and blocked routes leave the player at `(10,10)`. All four callbacks clear both deltas. The two success routes queue the same priority-3 16-byte cue as Pascal; the other routes queue no sound.

The direct Pascal output does not instrument its internal `ElementPushablePush` call. Push-call counts are therefore **S** evidence, derived from the source branch in `ElementTransporterMove`: both implementations attempt a push for the non-walkable first candidate in the reverse-facing-chain and blocked-exit cases. The comparison counts only Pascal-printed player, delta, priority, length, and sound-byte fields as direct D/DP fields; production movement/push call assertions are reported separately.

## Initial harness correction

The first comparator attempt incorrectly expected zero production push calls for every route and stopped on the reverse-facing chain. Source inspection showed that Pascal and production both call their push helper before continuing the reverse-facing search (and before rejecting a solid exit). The expected instrumentation was corrected to one push call for those two routes. The focused command was then rerun end to end and exited 0. This was a comparator assumption error, not an unexplained engine mismatch.

## Reproduction and artifacts

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TransporterTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The focused command compiled the reconstructed Pascal engine units and probe, ran the shared runtime compatibility suite, then ran the direct comparison. All exited 0.

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| `build/pascal-compat-transporter-touch/TRANSPRT.OUT` | 297 | `6837b7192d473c39662c53017dd5f86e2e0cc3786a05d9e5ba8caef0bea79f84` |
| `build/runtime-compatibility/transporter.wasm` | 6,375 | `8afe9b13fc319ea6352e1a74c76eb66cd1e3b3ea538ace3e21752c504e3b9490` |

The probe used unchanged `ELEMENTS.PAS` (SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`). Production used unchanged `zoo_elements.c` (SHA-256 `ae2f714bc522959cac500cb792442eb266a736567fd3ab6e76a727358a73e9da`). Production capture source `tools/runtime-compat/transporter.c` has SHA-256 `db4bd1070b942703682865ae00a0b17ea204928498af5e250ec787799861538e`; comparator `tools/pascal-compat/compare-transporter-touch.js` has SHA-256 `38ef13e9a77cc232fc839fc876dced99c44115744aa8259bcec4651c33b52876`.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (executable SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Android NDK 27.2.12479018; Node v22.19.0; Python 3.13.7.

The source/test checkpoint is local `e6718104e9babfc09abcef1413cbb0a6127a3691`, tree `04f201ef2c6b9aca41a6d6cc0c52cf8914878724`; its published mirror is `3258ada05bc63ebe8512e23a84c05c3a9fa1d74f` with the same tree.

## Limits

These four setups do not verify every transporter orientation, edge/bounds behavior, interaction with other pushable objects, full board-cell state changes, or integrated gameplay. The call intercepts in the production harness capture effects rather than implementing `zoo_element_move` or `zoo_element_push`; broader state transitions remain for integrated replay. The result does not rerun or add credit to the ten-fixture E2-10 corpus or the clean Pascal suite.
