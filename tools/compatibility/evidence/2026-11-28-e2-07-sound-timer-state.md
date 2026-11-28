# E2-07-AC004: sound timer and gameplay clock evidence

**Status: complete for E2-07-AC004 (D+DP).** Direct Pascal/production comparisons now cover sound timer state, BIOS/PIT clock handoff, game-loop scheduling, zero-speed cycles, and the timed-board player countdown. The editor cursor timer is classified as presentation pacing; DOS joystick polling remains explicitly environment-dependent. The frozen acceptance inventory remains at 54 cases.

## Direct compiled-Pascal sound timer comparison

`SOUNDTIK.PAS` calls the original `SoundTimerHandler` body through a test-only `SoundProbeTick` wrapper. The verifier removes only the `interrupt` directive in its staged copy so the procedure can be called deterministically. It does not change the handler body or reconstructed gameplay source. The probe captures eight checkpoints across a one-byte pattern, odd and even sound patterns, and a zero-duration pattern that wraps after 256 timer calls.

`compare-sound-tick.js` compares the Pascal output with state captured from the shared production `zoo_sound_tick` routine. It compares the sound buffer position, duration counter, and playing flag at all eight checkpoints: **24/24 fields matched, zero differences**. Pascal's buffer cursor is one-based and LibZoo's cursor is zero-based; the comparator normalizes this representation by adding one to the production cursor. Pascal's `TimerTicks` values (1, 1, 2, 1, 2, 1, 256, 257) identify the controlled calls in each case; they are reported, not treated as production PIT counts. Game-cycle timing is compared separately through `GAMESCHD` and `ZEROSPD`.

The direct Pascal output `build/pascal-compat-verification/SOUNDTIK.OUT` was 155 bytes, SHA-256 `7472646541EC6092E763781513B00991BB7956E18F3A2F1053DD12D1BAA2E10C`. It is ignored build output and is not committed. Evidence class: **D+DP**.

## Timed-board countdown through the Player element tick

`TIMLIM.PAS` sets up the board, player stat, `TimeLimitSec`, health, board-time counters, and sound state, then calls the original `ElementDefs[E_PLAYER].TickProc(0)` at controlled BIOS centisecond values. The probe covers the 99/100 warning boundary, 199/200 and subsequent second-advance boundaries, the exact 11-second limit and the following over-limit damage tick, a disabled limit, and an already-dead player. It captures timer counters, health and player/tile state, stat count and message timer, warning text bytes, sound priority/playing/queue bytes, tick duration, and sound blocking.

The staged clock hook supplies deterministic `GetTime` values; the Pascal player callback and timed-board branch are unchanged. The production comparator invokes the actual `zoo_e_player_tick` through the registered production element callback, then compares the 16 rows across 99 captured field positions each: **16/16 checkpoints, 1,584/1,584 fields matched**. Direct oracle output `build/pascal-compat-verification/TIMLIM.OUT` is not retained in the repository; it is 1,606 bytes with SHA-256 `3D4621A7A59A5969CAC44DBF0901495B5F48A6B07983509CB285C8E6BED8D815`. Evidence class: **D+DP**.

## Editor cursor timer scope

The 15-centisecond `SoundHasTimeElapsed` call at `EDITOR.PAS:651` changes `cursorBlinker`, then selects either `BoardDrawTile` or `VideoWriteText(..., #197)` and refreshes the editor sidebar. This is cursor presentation pacing; it does not advance gameplay timers or alter editor object state. `BoardDrawTile`'s virtual-cell output effects remain in the separate E2-08 cell-write acceptance work, which owns capture/comparison of logical text-cell changes. AC004 therefore requires no second timer differential for this presentation-only caller. This is a source-derived scope classification (**S**), not a claim that editor pixels or cell writes were directly Pascal-compared here.

## BIOS/PIT elapsed-clock handoff

`SOUNDCNT.PAS` directly calls the original `SoundHasTimeElapsed` after setting controlled `GetTime` values and `SoundTimeCheckCounter` phase. It covers the initial hundredth sample, an unchanged hundredth, a changed second with the same hundredth, an even timer-handler phase that becomes odd before the elapsed check, a changed-hundredth check below the elapsed threshold, and the 99-to-00 hundredth transition. The probe output pins the Pascal-only detection state (`SoundTimeCheckCounter`, `UseSystemTimeForElapsed`, `SoundTimeCheckHsec`, and controlled `TimerTicks`) without claiming these adapter fields are production engine state.

The verifier's isolated staging copy injects the fixed clock only at the original `GetTime` calls in `SoundCheckTimeIntr` and `SoundHasTimeElapsed`. The timer-handler wrapper is the same staged hook used by `SOUNDTIK`; the original handler body and elapsed routine remain unchanged. This intervention controls time and one logical handler call, and does not modify reference gameplay semantics.

`compare-sound-handoff.js` maps each selected Pascal clock source to the equivalent logical centisecond timestamp and compares the elapsed Boolean and updated counter against `zoo_has_hsecs_elapsed`: **6/6 cases, 12/12 fields matched**. It does not claim equality of the Pascal BIOS/PIT selector fields, because the shared engine represents elapsed time with one platform-independent logical clock. The direct Pascal output `build/pascal-compat-verification/SOUNDCNT.OUT` is ignored build output: 274 bytes, SHA-256 `315E13AD075FD98C49F1252FCD00B8BE39ECD75B2AEDF8E20D4B16957E06C10`. Evidence class: **D+DP**.

## Clock and game-loop coverage rerun

The 2026-11-28 clean run also re-executed the existing clock and scheduler comparisons:

- `SOUNDCLK.PAS` / `compare-game-clock.js`: seven direct Pascal cases for minute rollover, centisecond threshold boundaries, zero duration, retained counters, and backward-clock modulo behavior.
- `GAMESCHD.PAS` / `compare-game-schedule.js`: nine five-cycle rows through the real Pascal `GamePlayLoop`, at TickSpeed 0, 1, 6, and 9, both near the start and across the minute boundary, plus a controlled four-PIT stall. The 117 compared scheduler fields matched production.
- `ZEROSPD.PAS` / `compare-zero-speed-loop.js`: five real zero-speed gameplay cycles advanced without PIT or `TickTimeCounter` progress.
- Integrated fixtures F06 and F07 again exercised timer-sensitive gameplay and pause/resume through the actual loop. These are counted under E2-10, not counted again as AC004 evidence.

Full clean runner exit code: **0**. It passed 161 direct Pascal sessions (61 standard, 100 standalone), **85/85** configured Pascal-to-production comparisons, and integrated fixtures F01–F10 (238 checkpoints, 824,821 state fields, 169 logical cycles). The player-tick comparator additionally matched all 16 TIMLIM checkpoints / 1,584 fields. There were zero unexplained comparable mismatches.

Toolchain: Turbo Pascal 5.5; DOSBox-X 2026.10.01; Node.js v22.19.0. The untouched `GAME.PAS` reference hash remains `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.

## Environment-dependent timer/input behavior

- `INPUT.PAS:95–102` polls the DOS joystick port until the input pins settle or the elapsed PIT `TimerTicks` threshold exceeds three ticks. This is a DOS hardware adapter path: preserve its source timeout contract where such an adapter exists, but do not require cross-platform equality of physical device readings or polling latency.

The timed-board verifier, Pascal fixture, production state capture, and comparator are registered in the existing frozen E2-07-AC004 inventory record. No new acceptance case was added. AC004 is complete; E2-07 remains partial because its other frozen acceptance case(s) are still open.
