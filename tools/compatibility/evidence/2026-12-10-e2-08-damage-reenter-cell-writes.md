# E2-08 `DamageStat` reentry cell writes

The existing `DAMAGE.PAS` probe now captures the old player cell while calling the reconstructed Pascal `DamageStat(0)` routine on its nonlethal reentry route. It records `VideoWriteText` callbacks only at screen coordinate `(29,11)`, the original player tile at board coordinate `(30,12)`. The controlled reentry destination is `(50,25)`, outside the captured coordinate, so the trace isolates redraws of the old cell.

The callback reports two ordered writes at `(29,11)`, each with DOS color attribute `$0F` and CP437 space `$20`. The first comes from `DamageStat`'s explicit `BoardDrawTile(X,Y)` at `GAME.PAS:1184`; `DrawPlayerSurroundings(oldX,oldY,0)` redraws the same cell next. The trace includes an event count and overflow flag.

## Verification

- Command: `pwsh -NoProfile -File tools/pascal-compat/verify.ps1 -DamagingTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'` (exit code 0).
- Two fresh Turbo Pascal 5.5/DOSBox-X 2022.09.0 sessions repeated `DAMAGEC.OUT` byte-for-byte. The pinned 49-byte DOS text capture is [`2026-12-10-e2-08-damage-reenter-cell-events.out`](2026-12-10-e2-08-damage-reenter-cell-events.out), SHA-256 `4FAA374C34E685CF1793597923E14F292A49C9E253507E573CF3AE2EBC0A1468`.
- Direct compiled-Pascal versus production comparison matched 2/2 ordered writes and 10/10 route/header/event fields. The same run matched the existing six `DamageStat` state/sound cases (139/139 fields), `ElementDamagingTouch` (20/20), and `ElementSlimeTouch` state plus nested redraw (28/28); the shared runtime compatibility suite passed.
- Production execution calls the shared `zoo_board_damage_stat`, `zoo_draw_player_surroundings`, `zoo_board_draw_tile`, and the harness's controlled `test_video_write` callback. No gameplay code or reference behavior was patched.
- The direct setup uses health 15, reentry enabled, and start position `(50,25)` to separate the old-cell redraw from the destination-area redraw. The callback suppresses physical display output and records only the two expected coordinates. This is an explicit probe intervention, not a requirement for deterministic physical video output.
- Reconstructed source hashes are pinned in `tools/compatibility/reference_source_hashes.sha256`; `GAME.PAS` SHA-256 is `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`.

This verifies the frozen source row `E2-08-DRAW-GAME-1184` for the tested nonlethal player-reentry route. It adds no acceptance case, integrated replay fixture, clean-suite credit, or blocker-closure credit. E2-08 AC002 remains partial and AC005 remains pending.
