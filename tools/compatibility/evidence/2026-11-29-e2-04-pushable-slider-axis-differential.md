# E2-04 pushable sliders: direct Pascal differential

Date: 2026-11-29  
Result: **passed for the seven captured routes; E2-04 remains partial**

## Probe and comparison

The expanded `PUSHTCH.PAS` was freshly compiled with Borland Turbo Pascal 5.5. It invokes the original `TouchProc` entries for Boulder, north/south slider, and east/west slider tiles. Seven routes cover an open Boulder push, a Solid-blocked push, a recursive two-Boulder chain, and matching/mismatching movement axes for both slider orientations. The output is 914 bytes (SHA-256 `6537C3C1AC374AEFA935D49C1B92656F9F9BD76BFD8EFDB747557A5CF6B969E8`).

The production comparator invokes the actual corresponding callbacks and compares **7/7 routes and 301/301 fields**. The fields include input deltas, player coordinates, element/color pairs for four cells on the original row and the slider destination cell one row below, sound priority/play state/buffer length and first eight sound bytes, and ordered `VideoWriteText` events. The production WASM capture is 210,163 bytes (SHA-256 `27689260927C42E03B315E98F7AD5A0ACE3035B0537C6E127B9A91A3CB2E685B`). The comparator and shared runtime compatibility suite both exited 0.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PushableTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The focused command freshly compiles and runs the Pascal probe, builds the production runtime capture, runs the runtime compatibility suite, and performs the direct comparison. Final command exit code: 0. The clean verifier’s pinned `PUSHTCH.OUT` rows were compared byte-for-byte with this direct Pascal output after the run; all seven rows match.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (executable SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Node v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 for the existing shared-runtime build harness. The WASM comparator uses the deterministic 8 MiB start / 8-byte alignment / 15 MiB limit bump allocator.

## Oracle interventions and provenance

The reconstructed gameplay implementation `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS` was not changed; SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`. The shared engine gameplay source `third_party/libzoo/src/libzoo/zoo_elements.c` was also unchanged; SHA-256 `AE2F714BC522959CAC500CB792442EB266A736567FD3AB6E76A727358A73E9DA`. Instrumentation is isolated to the probe and runtime compatibility capture harness.

The Pascal probe builds a fixed board and captures only the existing `VideoWriteText` output through a callback, so cell writes are observable. It allocates `IoTmpBuf` before `WorldCreate`, sets the test tile and direction, calls the original element callback, and records affected board cells and sound state. The production harness supplies the equivalent fixed state and invokes the actual Boulder/slider callback. No gameplay-semantic hooks, RNG or clock substitution, or pointer equality comparison was used. All routes are deterministic.

The tested code is local commit `86162b51916cc12324b4cc638223aab19df7db1a`, tree `81c8650e6b8607ca46ec12290ba7b7857176ab76`. It was published through the connected GitHub integration to the new `kerryhigh/zzt-port` repository as mirror commit [`57784613fc7761951035910e012c6aa38ea2e717`](https://github.com/kerryhigh/zzt-port/commit/57784613fc7761951035910e012c6aa38ea2e717); its commit message records the local SHA/tree mapping.

## Interpretation and remaining coverage

The direct probe and production differential provide D+DP evidence. The passing focused runtime suite is separately recorded as P. The captured matrix verifies both alternatives for the frozen `ElementPushablePush` slider-axis eligibility branch: north/south and east/west sliders are accepted only for the matching axis; the recursive non-pushable Solid and pushable Boulder paths are also captured. Related source inventory rows remain partial where adjacent behavior is not covered.

Still open: transporter destinations through a pushed object, destructible targets and damage, board edges, other pushable element types, other target classes, and integrated player movement through the real game loop. This work adds no acceptance IDs or E2-10 fixture credit. The complete clean Engine 2.0 suite was not rerun.
