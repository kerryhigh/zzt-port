# E2-03 GAME.PAS BoardEnter source mapping

**Status:** partial routine mapping; E2-03-AC001 remains partial. This is an S-only mapping update that reuses prior D/DP evidence; it adds no Pascal session, differential run, acceptance case, or integrated-fixture credit.  
**Current source:** local `15f69e53912431d4b8a6739e12ffeaa4d2b53a3d` (tree `8a04ad98824a84b5115ed55ee064912fb9d4d125`), matching published source checkpoint [`60a4701a0f52ce435afc1684168a98b400091c69`](https://github.com/kerryhigh/zzt-port/commit/60a4701a0f52ce435afc1684168a98b400091c69).

## Source mapping

Reconstructed `GAME.PAS::BoardEnter` at lines 1307–1320 records the player's start coordinates, conditionally shows the dark-room torch hint, resets board time, and updates the sidebar. The shared engine path is `third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_enter`; sidebar drawing is delegated through the presentation callback `state->func_draw_sidebar`.

The current `zoo_board_enter` function body is 462 bytes with SHA-256 `b811336eb1d325bb19134ff3d008974c691fad978eaba1609ef97891e90b4c78`. The exact body hash matches the production source revision recorded by the existing 2026-11-26 full-transition differential. This establishes that the mapped production routine itself has not changed since those D/DP observations.

## Reused behavioral evidence

The existing `BOARDENT.PAS` probe enters the reconstructed Pascal board-edge callback. Its six routes (four successful directions, blocked destination rollback, and a destination that already contains the player) run through the original board entry path. The production full-transition replay invokes actual `zoo_board_enter` after the actual board change, close/open, call-stack continuation, and transition routines. The prior comparator matched **60/60 fields across six routes** on this full production path.

Evidence reused:

- [`2026-11-26-e2-03-board-edge-full-transition-differential.md`](2026-11-26-e2-03-board-edge-full-transition-differential.md) records the direct Pascal capture, actual production entry path, and 60/60 result.
- [`2026-11-30-e2-04-board-edge-branch-map.md`](2026-11-30-e2-04-board-edge-branch-map.md) records the later source comparison and the limitation of the six-route matrix.

The Pascal capture was 474 bytes, SHA-256 `debe775c8bca090eba0ced94e3846aaf2c39a834419598036110c7c0ab87c84`; it is generated under the verification build directory rather than checked in as a pinned output. The probe source hash recorded in the existing evidence is `a7c04fdbb5935493334767ddd9fb26f5ad578c7b170a2b5a922ed56de6976a5e`.

## Limits

This maps `BoardEnter` through the six exercised board-edge transition routes only. The matrix does not verify the dark-room hint branch, every caller, all state side effects, or all board/world lifecycle routes. No current-source differential was rerun in this checkpoint. The Engine 2.0 acceptance inventory remains unchanged at 58 cases, and E2-03-AC001 remains partial.
