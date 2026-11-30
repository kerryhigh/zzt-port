# E2-04 ElementDamagingTouch direct differential

## Result

One focused direct Pascal/production route passed: 1/1 case and 20/20 compared fields. This is partial D/DP/P evidence; it does not close ElementDamagingTouch, E2-04, or any other release blocker.

The compiled Pascal probe calls `ElementDefs[E_BEAR].TouchProc(11, 10, 0, deltaX, deltaY)` from `DAMAGE.PAS`. The Pascal callback at `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS:80-83` delegates to `BoardAttack`. The matching production callback `zoo_e_damaging_touch` delegates to `zoo_board_attack_tile`; the comparison exercises the real Bear touch function through the production element table and the existing damage, message, stat, and sound routines.

The fresh Turbo Pascal output is `build/pascal-compat-damaging-touch/DAMAGE.OUT`, 503 bytes, SHA-256 `78507a828bba6ae101317ba218488ebcb130461e31bc3af591a00af68270b0db`. The damaging-touch output row was:

    damaging-touch health 90 player 4 127 tile 0 112 message "Ouch!" stats 1 20 sound 4 8 16 1 32 1 19 1 35 1 delta 2 -1

The production capture matched health, player element and color, touched tile element and color, message length, stat count and remaining message timer P2, sound priority and length, all eight sound bytes, and both touch deltas.

The compared production capture is `build/runtime-compatibility/oop_movement.wasm`, 208,305 bytes, SHA-256 `b704f494923e3077bf1d9d083b1f5786e27cf6a6d7acda17eb6980469b9521a2`. The shared runtime compatibility suite and the differential both exited 0.

## Controlled setup and evidence boundary

`DAMAGE.PAS` uses `WorldCreate` and `BoardCreate`, then places the player at (30,12), with health 100 and player color `$1F`. It adds one Bear stat at (11,10), with its under-tile set to Empty/`$70`, and invokes the Bear touch callback with source stat 0 and initial deltas (2,-1). The C capture mirrors this state. No Pascal gameplay semantics were changed or instrumented; the probe only creates the scene, invokes the public callback table, and prints state.

The run used Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`) under DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`). The matching reference callback source is SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`. Toolchain binaries remain external and are not included in the repository.

This verifies one non-energized player-to-Bear collision callback path. Other element mappings that share ElementDamagingTouch, source-stat arrangements, energizer behavior, boundary cases, and integrated gameplay routes remain open. The production helper is in `tools/runtime-compat/oop_movement.c`; comparison is `tools/pascal-compat/compare-damaging-touch.js`. The complete Pascal clean suite and ten-fixture replay were not rerun for this focused check.

## Reproduction

    powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -DamagingTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'

The focused command compiles the reconstructed Pascal engine and probe, runs the production runtime compatibility suite, and compares the direct Pascal output against the production callback.
