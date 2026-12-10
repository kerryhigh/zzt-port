# E2-08 Player time-limit countdown sound

**Acceptance case:** E2-08-AC003 remains partial; E2-08-AC005 remains pending. The frozen inventory remains at 58 cases. This adds supplemental evidence only.

## Result

The direct compiled-Pascal and production comparison passes for both the pre-countdown and ten-seconds-remaining routes. Each of three focused runs passed the complete shared runtime compatibility harness and the direct differential. The two retained Pascal captures repeat byte-for-byte: 3,877 bytes, 170 rows, SHA-256 `F90F96C76ED59415C7DBF858A138E975EDBDD544C194595241ABA6916673842C`.

The below-threshold route uses `TimerTicks=16` (96 hundredths): `BoardTimeSec` stays 9, `BoardTimeHsec` stays 0, and the sound queue remains empty. The warning route uses `TimerTicks=17` (102 hundredths): the original `ElementPlayerTick` increments the board timer to 10 seconds and queues priority 3 with all 14 bytes `[64,6,69,6,64,6,53,6,64,6,69,6,64,10]`. Both routes match 27/27 normalized fields; all 14 active warning bytes match.

## Source and production paths

- Reconstructed Pascal: `ELEMENTS.PAS::ElementPlayerTick` time-limit branch, then `SOUNDS.PAS::SoundHasTimeElapsed`.
- Shared production: `zoo_e_player_tick` and `zoo_has_hsecs_elapsed`.
- Probe: `DRAWPRB.PAS::CapturePlayerCountdownSoundTick`; production harness: `run_element_draw_capture_checks`; comparison: `compare-element-draw.js`.
- Local source checkpoint: `ac496de23ee3a1372921294e4bafbe75db62380c`, tree `2dae7c7abf5165ac5c5ca6a43ad7e94043ef8850`.
- Published source checkpoint: [commit `925c84f12048b31b549cb90d97bbbe6d2d9ed03d`](https://github.com/kerryhigh/zzt-port/commit/925c84f12048b31b549cb90d97bbbe6d2d9ed03d), with the same tree.

## Deterministic inputs and limits

The original Pascal `ElementPlayerTick` and `SoundHasTimeElapsed` bodies are not patched. The probe disables the custom sound interrupt using the existing `SoundUninstall` boundary, sets `TimerTicks` to 16 or 17, sets `SoundTimeCheckCounter` to zero, and selects the original `UseSystemTimeForElapsed=false` timer-count path. It fixes the logical board state at time limit 20 seconds, board time 9 seconds/0 hundredths, and health 100. Production uses the harness's controlled 96/102-hundredth logical clock. Video and sidebar adapters only capture or discard presentation output.

This verifies one below-threshold control and the countdown warning route. It does not cover every countdown cycle, the deadline damage branch, sound stop/timer interleavings, queue contention, full gameplay ordering, an E2-10 replay fixture, or the clean E2-11 staging suite. No hardware sound output is compared. No acceptance case, integrated-fixture credit, clean-suite credit, or blocker closure is claimed.
