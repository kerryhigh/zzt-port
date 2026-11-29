# E2-04 ElementPassageTouch evidence cross-reference

## Result

**Partial D/DP/I evidence; the source-inventory row is mapped without adding a probe, comparison, or integrated-fixture credit.**

The existing **PASSAGE.PAS** direct probe calls the reconstructed Pascal **ElementDefs[E_PASSAGE].TouchProc**. Its two matching destination passages share color $2A, so the probe observes the original last-match scan and transition to board 1 at (22,17). The existing **PASSAGE.OUT** capture is 181 bytes with SHA-256 8508b27f6f2086311489d3594e12c30de551001d7617e75058a9bf7666bcfc82.

The already completed E2-10-F05 replay supplies direct differential and integrated evidence for the callback in the actual game loop. **BOARDPASSIN.PAS** drives the original **GamePlayLoop**; production runs the shared **zoo_tick** and Passage callback. The player enters board 1 through its west edge, touches a matching Passage, reaches board 2 at the last matching location (22,17), then resumes at (23,17).

| Existing F05 comparison | Result |
|---|---:|
| Checkpoints / state fields | 15 / 51,562; 0 differences |
| Logical cycles / state fields | 6 / 20,693; 0 differences |
| Sound event fields | 66; 0 differences |
| Ordered effective cell-write fields | 24,024; 0 differences |
| Stable generated-save bytes | 896; 0 differences |
| Stable round-trip bytes | 1,556; 0 differences |

F05 also records 834 Pascal versus 835 production redundant same-value redraw calls. This remains classified under the existing environment-dependent polling/render cadence rule; it does not change cell state and is not counted as an unexplained engine mismatch.

## Scope and limits

This cross-reference reuses PASSAGE.OUT and the F05 result from clean run **2026-11-29-c785d2a-clean-suite**, tested at source revision c785d2a46b359879cbfacc6fda45af4d128beb6d. The current production gameplay sources are unchanged from that tested revision. No direct Pascal session, differential invocation, E2-10 fixture, or acceptance case was rerun or added here.

Coverage demonstrates the matching-color last-match path and one full board transition. Other passage colors, no-match behavior, destination and boundary edge cases, and broader script/transition interactions remain open; this callback is not complete.

## Source and production paths

- Reconstructed callback: third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS::ElementPassageTouch at line 1090.
- Production callback and transition: third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_passage_touch; third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_passage_teleport, zoo_board_change, zoo_board_enter, and zoo_tick.
- Direct Pascal probe: tools/pascal-compat/PASSAGE.PAS.
- Integrated Pascal oracle: tools/pascal-compat/BOARDPASSIN.PAS.
- Integrated production harness and comparison: tools/runtime-compat/oop_movement.c::run_integrated_board_neighbor_passage_checks; tools/pascal-compat/compare-integrated-gameplay.js, scenario board-neighbors-passages.
- Existing integrated result: tools/compatibility/evidence/2026-11-25-e2-10-board-neighbor-passages.md, fixture E2-10-F05 in tools/compatibility/integrated_replay_fixture_manifest.json.
