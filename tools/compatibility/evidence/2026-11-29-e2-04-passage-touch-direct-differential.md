# E2-04 ElementPassageTouch direct differential

## Result

One focused direct Pascal/production route passed: 1/1 case and 47/47 compared fields. This adds D/DP evidence and a fresh production regression to the existing D/DP/I integrated evidence for ElementPassageTouch. The callback remains partial; E2-04 remains open.

The direct Turbo Pascal probe is `PASSAGE.PAS`, which calls `ElementDefs[E_PASSAGE].TouchProc(11, 10, 0, deltaX, deltaY)` after serializing board 0, creating board 1 with two passages of the same color, and reopening board 0. The last matching color passage selects destination (22,17). The fresh `PASSAGE.OUT` is 181 bytes, SHA-256 `8508b27f6f2086311489d3594e12c30de551001d7617e75058a9bf7666bcfc82`.

The production comparator invokes `zoo_element_defs[ZOO_E_PASSAGE].touch_func` through `run_passage_touch_capture_checks`. It compares every numeric value printed by Pascal: board number, player and start coordinates, old spawn tile, both passages and colors, pause and timer state, movement deltas, sound priority/length, and all 30 transition sound bytes. All 47 values matched.

The fresh production capture is `build/runtime-compatibility/oop_movement.wasm`, 208,758 bytes, SHA-256 `300d63b2d69f88636a216acc3f5a6f568a58e31609fe34a8bc7764d30fac2d94`. The runtime compatibility suite and differential both exited 0.

## Controlled setup and evidence boundary

The Pascal scene is configured through the existing probe only; no gameplay semantics in the reference source were changed or instrumented. The production test initializes the world and boards, performs the real board close/open route, invokes the LibZoo Passage callback, and captures the output state.

The WASM comparator uses the deterministic bump allocator already used by `tools/runtime-compat/run.js`: allocation starts at 8 MiB, each block is 8-byte aligned, and the test heap is bounded at 15 MiB. It provides malloc/free/realloc to support the production board serialization and reload. This controls allocation for reproducibility; it does not compare host pointer values or alter engine behavior.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Android NDK 27.2.12479018; Node v22.19.0; Python 3.13.7. The unchanged Pascal callback source `ELEMENTS.PAS` has SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`; `GAME.PAS` has SHA-256 `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`.

This is one matching-color, last-match transition. Other passage colors, no-match behavior, additional boundaries and destination states, and broader integrated routes remain open. Existing E2-10 F05 evidence remains separate; this focused comparison is not counted as a new integrated fixture or a clean-suite run.

## Reproduction

    powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PassageTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'

The focused command compiles and runs the direct Pascal probe, rebuilds the production test WASM, executes the runtime suite, and compares the 47 output fields.
