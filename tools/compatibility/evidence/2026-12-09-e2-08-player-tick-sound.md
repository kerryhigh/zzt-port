# E2-08 Player tick sound producer follow-up

**Date:** 2026-12-09 (America/Chicago)  
**Acceptance case:** E2-08-AC003 remains partial. E2-08-AC005 remains pending. The frozen inventory stays at 58 acceptance cases.  
**Evidence:** direct compiled Pascal (**D**) and direct Pascal/production differential (**DP**).

## Routes and result

The existing direct Player callback probe did not record the two logical sound events in `ElementPlayerTick`. `DRAWPRB.PAS::CapturePlayerSoundTick` now calls the original `ElementDefs[E_PLAYER].TickProc(0)` for:

1. Torch timer expiry (`TorchTicks=1`): priority 3, six active queue bytes `48,1,32,1,16,1`.
2. Energizer warning (`EnergizerTicks=11`): after decrement to 10, priority 9, fourteen active queue bytes `32,3,26,3,23,3,22,3,21,3,19,3,16,3`.

For each route, the D/DP capture compares the final torch and energizer timers, sound enabled/blocked flags, priority, playing state, logical queue cursor, duration multiplier/counter, active length, and the first fourteen queue positions. Active sound bytes match **20/20 per run**; the two routes match **48/48 total normalized fields per run**. The full element-draw output has 168 rows and is retained at [`2026-12-09-e2-08-player-tick-sound.out`](2026-12-09-e2-08-player-tick-sound.out).

Two separate focused runner invocations each passed: **2/2 Pascal captures**, **2/2 direct differential comparisons**, and **2/2 runtime compatibility suite runs**. The two complete `DRAWPRB.OUT` captures were byte-identical: 3,661 bytes, SHA-256 `4FCC13DA1B6B8AAA8ADACD4A908631507BDD05066B57531DBF067D261B26066A`. No unexplained mismatch was observed.

The production harness invokes the real shared `zoo_element_defs[ZOO_E_PLAYER].tick_func`. LibZoo stores `buffer_pos` zero-based, while Pascal `SoundBufferPos` is one-based; the comparison normalizes the production value with `buffer_pos + 1`. This is an internal representation mapping, not a behavioral difference. Only active queue bytes are compared; bytes past the logical queue length remain outside this sound-event check.

## Reproduction and controlled inputs

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -ElementDrawOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The command was run twice from the repository root; both exits were **0**. Each invocation freshly compiles and runs the Pascal probe, builds the production runtime harness, runs `tools/runtime-compat/verify.ps1`, and runs `compare-element-draw.js`.

`SoundUninstall` restores the prior DOS INT 1Ch vector before the probe so an asynchronous `SoundTimerHandler` cannot consume the immediate queue snapshot. The Pascal probe invokes the unmodified Player callback and uses the established `VideoWriteText` capture hook. The production harness invokes the unmodified shared Player callback and stubs only video and sidebar output. Input is empty, the board time limit is disabled, and the queue is reset before each case. No gameplay routine, clock, RNG, allocator history, sound hardware, or expected oracle behavior was modified.

## Provenance and toolchain

- Reconstructed Pascal `ELEMENTS.PAS`: SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; `SOUNDS.PAS` is also unmodified.
- Shared production `zoo_elements.c`: SHA-256 `507F742C07739DB55C8A81AB4B151DD85BBBE828BD7CF16F62740E19F43E9AAC`.
- Tested local code checkpoint: [`42422785119e397375431c21f031e9f4f91f4b25`](https://github.com/kerryhigh/zzt-port/commit/84a0b555aad2b5e7ad0e8b0df11580c1e49089bf), tree `49fe62dc4697e3f786947dad16c32c21c230a4b7`.
- Direct output: 3,661 bytes, SHA-256 `4FCC13DA1B6B8AAA8ADACD4A908631507BDD05066B57531DBF067D261B26066A`.
- Production WASM: 297,627 bytes, SHA-256 `2811A5E9678012F179FA465686151963321819294339A0B256C24527192C1141`.
- Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node v22.19.0; Python 3.13.7.

## Scope left open

This adds evidence to E2-08-AC003 only. It adds no acceptance case, integrated fixture, clean-staging E2-11 credit, or blocker closure. The existing `PLAYERST.PAS`/`compare-player-tick.js` probe covers the successful shot cue, and `TIMLIM.PAS`/`compare-player-tick.js::compareTimedBoardProbe` already covers the time-limit warning cue and 16 timed-board checkpoints; those tests are cross-reused without duplicating them here. Gameplay-wide producer ordering and other source-level sound producers remain open. Physical speaker/PCM output remains outside the engine milestone.
