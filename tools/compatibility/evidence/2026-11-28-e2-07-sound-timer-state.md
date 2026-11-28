# E2-07-AC004: sound timer and gameplay clock evidence

**Status: partial.** This adds direct Pascal/production timer-state comparison and records the existing clock and scheduler probes. AC004 remains open for the listed timer paths that still lack direct coverage or scope classification; no acceptance case was added.

## Direct compiled-Pascal sound timer comparison

`SOUNDTIK.PAS` calls the original `SoundTimerHandler` body through a test-only `SoundProbeTick` wrapper. The verifier removes only the `interrupt` directive in its staged copy so the procedure can be called deterministically. It does not change the handler body or reconstructed gameplay source. The probe captures eight checkpoints across a one-byte pattern, odd and even sound patterns, and a zero-duration pattern that wraps after 256 timer calls.

`compare-sound-tick.js` compares the Pascal output with state captured from the shared production `zoo_sound_tick` routine. It compares the sound buffer position, duration counter, and playing flag at all eight checkpoints: **24/24 fields matched, zero differences**. Pascal's buffer cursor is one-based and LibZoo's cursor is zero-based; the comparator normalizes this representation by adding one to the production cursor. Pascal's `TimerTicks` values (1, 1, 2, 1, 2, 1, 256, 257) identify the controlled calls in each case; they are reported, not treated as production PIT counts. Game-cycle timing is compared separately through `GAMESCHD` and `ZEROSPD`.

The direct Pascal output `build/pascal-compat-verification/SOUNDTIK.OUT` was 155 bytes, SHA-256 `7472646541EC6092E763781513B00991BB7956E18F3A2F1053DD12D1BAA2E10C`. It is ignored build output and is not committed. Evidence class: **D+DP**.

## Clock and game-loop coverage rerun

The 2026-11-28 clean run also re-executed the existing clock and scheduler comparisons:

- `SOUNDCLK.PAS` / `compare-game-clock.js`: seven direct Pascal cases for minute rollover, centisecond threshold boundaries, zero duration, retained counters, and backward-clock modulo behavior.
- `GAMESCHD.PAS` / `compare-game-schedule.js`: nine five-cycle rows through the real Pascal `GamePlayLoop`, at TickSpeed 0, 1, 6, and 9, both near the start and across the minute boundary, plus a controlled four-PIT stall. The 117 compared scheduler fields matched production.
- `ZEROSPD.PAS` / `compare-zero-speed-loop.js`: five real zero-speed gameplay cycles advanced without PIT or `TickTimeCounter` progress.
- Integrated fixtures F06 and F07 again exercised timer-sensitive gameplay and pause/resume through the actual loop. These are counted under E2-10, not counted again as AC004 evidence.

Full clean runner exit code: **0**. It passed 158 direct Pascal sessions (61 standard, 97 standalone), **84/84** configured Pascal-to-production comparisons, and integrated fixtures F01–F10 (238 checkpoints, 824,821 state fields, 169 logical cycles). There were zero unexplained comparable mismatches. The additional 84th direct comparison is `compare-sound-tick.js`.

Toolchain: Turbo Pascal 5.5; DOSBox-X 2026.10.01; Node.js v22.19.0. The untouched `GAME.PAS` reference hash remains `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.

## Remaining AC004 work

- Directly exercise the `SoundTimeCheckCounter` odd/even handoff between PIT counting and BIOS `GetTime` in `SOUNDS.PAS:148–189`. Existing clock/scheduler probes initialize this counter to zero, so they do not cover its detection branch.
- Add a controlled `Board.Info.TimeLimitSec` gameplay case for `ELEMENTS.PAS:1482`, including the `BoardTimeSec` threshold, warning, and damage boundary. The current integrated timer fixture covers torch, Energizer, message, and death timers, not this timed-board countdown.
- Resolve whether `EDITOR.PAS:651` cursor blinking belongs to shared virtual-cell engine behavior or presentation-only behavior; it currently has no direct elapsed-clock comparison.
- Keep the `INPUT.PAS:95–102` physical joystick port timeout explicitly environment-dependent. It polls DOS hardware and `TimerTicks`; Engine 2.0 must not require identical physical joystick hardware or latency from host platforms.

The verifier, Pascal fixture, production state capture, and comparator are registered in the frozen E2-07-AC004 record. E2-07 remains partial until the mandatory paths above are verified or their existing platform-adapter scope is established.
