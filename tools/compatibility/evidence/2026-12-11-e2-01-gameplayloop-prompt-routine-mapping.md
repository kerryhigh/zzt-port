# E2-01 source mapping: GamePlayLoop and GamePromptEndPlay

Date: 2026-12-11  
Classification: S source-to-production mapping that reuses existing D/DP/P evidence. No behavioral probe was rerun and no result is counted a second time.

## Mappings

| Reconstructed Pascal routine | Shared production path | Reused direct evidence | Scope limit |
|---|---|---|---|
| `GAME.PAS::GamePlayLoop` (`GAME.PAS:81, 1416`) | `zoo_game.c::zoo_tick` plus `zoo_input.c::zoo_input_tick` | `ABORTUP.PAS`, `compare-player-unpaused-abort.js`, and `run_integrated_unpaused_end_play_check`; 24/24 final state fields | One unpaused Q/Yes route through the real Pascal loop and production tick. Other lifecycle, schedule, and return paths remain partial. |
| `ELEMENTS.PAS::GamePromptEndPlay` (`ELEMENTS.PAS:35, 1302`) | `zoo_elements.c::zoo_e_player_tick` raises the shared end-play action; `zoo_game.c::zoo_game_resolve_end_play` applies the answer and exit/pause state | `ABORTIN.PAS` and `compare-player-abort.js`; seven direct Pascal yes/no/Escape and death cases. `ABORTUP.PAS` also covers the unpaused loop continuation. | Prompt drawing and physical keyboard acquisition are frontend adapters. This mapping covers the shared decision/result semantics and selected routes only. |

## Evidence reuse

The current focused evidence is [`2026-12-11-e2-03-unpaused-player-abort-continuation.md`](2026-12-11-e2-03-unpaused-player-abort-continuation.md). It records the untouched reconstructed Pascal source hashes, Turbo Pascal 5.5/DOSBox-X toolchain, controlled input and clock setup, the pinned `ABORTUP.OUT`, two direct Pascal program sessions, two passing Pascal/production comparator invocations, 24/24 matched fields, and one passing shared runtime suite.

This mapping reuses those results exactly. It does not add a probe, differential execution, acceptance ID, E2-10 fixture, clean-suite result, or blocker-closure credit. The associated frozen E2-03 and E2-04 acceptance cases remain partial; other `GamePlayLoop` and `GamePromptEndPlay` branches still need their already-required transition coverage.

The source inventory audit remains the reproducible declaration/location check. It confirms the two source locations still resolve to the reconstructed Pascal declarations; the behavioral evidence above is linked separately and is not inferred from that audit.
