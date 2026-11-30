# E2-04 pushable Transporter branch: direct Pascal differential

Date: 2026-11-29  
Result: **passed for the eight captured routes; E2-04 remains partial**

## Probe and comparison

A fresh Turbo Pascal 5.5 build of `PUSHTCH.PAS` invokes the original Boulder and slider touch callbacks for eight deterministic routes: open Boulder push, Solid-blocked push, recursive two-Boulder chain, all four matching/mismatching NS/EW slider axes, and a Boulder pushed into an east-facing Transporter with an open exit. The Transporter branch moves the Boulder through the helper to the first open cell beyond the Transporter.

The compiled Pascal output is 1,340 bytes (SHA-256 `EE466B12992E7B2B7338DBB771437274E16A6DAE00F3F4D3F42AD1A7FD60F34D`). The production comparator invokes the actual shared Boulder/slider callbacks; **8/8 routes and 448/448 fields match**. Compared data includes board cells, player deltas/position, `StatCount` and the relevant transporter stat position/direction, sound priority/play state/length and all 16 sound bytes, plus ordered `VideoWriteText` cell events. The production WASM capture is 210,311 bytes (SHA-256 `85EF0786A1D5B586E8418986A7B407D957C60A935DD4DD4B74752B5670EE8CC9`). Both the focused direct differential and the runtime compatibility suite exited 0.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PushableTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Final focused command exit code: 0. It freshly compiles/runs the Pascal probe, builds the production capture, runs the runtime compatibility suite, and compares all fields. The clean verifier’s eight pinned `PUSHTCH.OUT` lines were checked against the fresh direct output and match exactly.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (executable SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Node v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 for the existing shared-runtime build harness. The WASM comparator uses the deterministic 8 MiB-start / 8-byte-alignment / 15 MiB-limit bump allocator.

## Oracle interventions and provenance

The reconstructed gameplay source `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS` was not edited (SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`), and the shared engine gameplay source `third_party/libzoo/src/libzoo/zoo_elements.c` was not changed (SHA-256 `AE2F714BC522959CAC500CB792442EB266A736567FD3AB6E76A727358A73E9DA`). Instrumentation is limited to the Pascal probe and production compatibility capture.

The Pascal probe prepares fixed board and stat state, allocates `IoTmpBuf` before `WorldCreate`, overrides only `VideoWriteText` with a capture callback, then calls original `TouchProc` entries. For the Transporter route it seeds stat 1 at (12,10), facing east, with an empty exit cell. Production uses the equivalent stat/tile state and calls the actual Boulder touch callback, which reaches `zoo_element_push` and `zoo_e_transporter_move`. No RNG/clock substitutions, gameplay-semantic hooks, or pointer comparisons were used.

The tested code is local commit `bb2be7167acca2bf84bf9e0ca27191cd3b945e00`, tree `113a8c756f415505aadfd7bb1a8a960270eda2d2`. It was published through the connected GitHub integration to the new `kerryhigh/zzt-port` repository as mirror commit [`eda27f3c46f3d174979da8d86a74770575365410`](https://github.com/kerryhigh/zzt-port/commit/eda27f3c46f3d174979da8d86a74770575365410); the mirror message records the local commit/tree mapping.

## Interpretation and remaining coverage

This provides D+DP evidence for the frozen Transporter dispatch branch (true for an aligned Transporter; false for the other seven target routes), and P evidence from the passing production runtime suite. It adds a direct push-mediated route to the existing partial `ElementTransporterMove` evidence; the existing dedicated Transporter touch probe remains separately recorded.

Still open: reverse-facing transporter chains, wrong-way and blocked push-mediated exits, destructible targets and damage, board edges, other pushable elements, and integrated movement through the actual game loop. No acceptance IDs or E2-10 fixtures were added, and E2-04 remains partial. The complete clean Engine 2.0 suite was not rerun.

During probe setup, an initial comparison exposed a field-order mismatch between the Pascal capture row and comparator labels. The capture order was corrected; the final Pascal/production output matched across all 448 fields. This was a probe formatting error, not an engine behavior mismatch.
