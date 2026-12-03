# E2-03 — abort-loop harness follows Pascal board selection

**Result: focused D/DP revalidation passed. E2-03 remains partial.** This corrects a replay-harness omission discovered by the 2026-12-03 full runner; it does not change shared gameplay behavior or add an acceptance case.

## Finding

The full `tools/pascal-compat/verify.ps1` run reached the accepted-abort replay and failed at `CurrentStatTicked` (field 5): compiled Pascal captured `4`, while the production replay captured `1`. The remaining player, world, scheduler, and sound fields were not yet accepted as a passing comparison.

Inspection of the direct Pascal fixtures showed that both `ABORTLP.PAS` and `ABORTREF.PAS` execute `ReturnBoardId := World.Info.CurrentBoard` after `WorldLoad` and before `BoardChange`. The corresponding shared-engine replay helpers loaded the same world but did not perform that caller assignment before `zoo_world_play`. The comparison therefore entered the wrong caller-selected board state. This was a test-harness ordering omission, not an engine or Pascal-source mismatch.

## Correction and verification

`tools/runtime-compat/oop_movement.c::run_integrated_end_play_loop_check` and `run_integrated_refused_end_play_loop_checks` now assign `state.return_board_id = state.world.info.current_board` after a successful load, matching each Pascal caller. Neither reconstructed Pascal gameplay nor shared LibZoo gameplay code was changed.

- Initial full runner attempt: exit code **1**, stopped at the accepted-abort comparison before the runner's final summary.
- Focused `tools/runtime-compat/verify.ps1`: exit code **0**.
- Reused compiled-Pascal captures were compared again with `tools/pascal-compat/compare-player-abort.js`: exit code **0**.
- Seven end-play decision rows and three title-quit rows passed; the actual accepted-abort `GamePlayLoop` return matched **22/22** fields; refused No-then-Yes and Escape-then-Yes loop aftermaths matched **44/44** fields.
- Direct Pascal output hashes: `ABORTLP.OUT` SHA-256 `FAEF2D8E8EE74B138178B061437AF70DACC8F792ECA498D155FB0B731C680F65`; `ABORTN.OUT` and `ABORTE.OUT` SHA-256 `D51169E041296F0D5B093250239F464F5A101C88A9668D5E64A79928B63D06F9`.
- The failed attempt had already matched all ten frozen E2-10 gameplay fixtures, including F08, F09, and F10, but it earned no clean-suite credit because the runner exited 1 at this later E2-03 differential. A fresh complete run after both this caller-order correction and the F08 restore correction passed; details are recorded in [the clean-suite evidence](2026-12-03-e2-clean-suite-after-harness-fixes.md).

## Evidence boundary

Evidence class: **D+DP**. Turbo Pascal 5.5 compiled and ran the original fixtures; the focused production rerun compared those retained captures against the real shared-engine routines. The retry did not compile a new Pascal session. DOSBox-X 2022.09.0 executable SHA-256: `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node.js v22.19.0. The fresh complete clean runner passed after this correction. This closes no E2-03 acceptance case or blocker; no milestone completion is claimed.
