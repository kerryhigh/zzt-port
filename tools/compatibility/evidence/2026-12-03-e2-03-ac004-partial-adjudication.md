# E2-03-AC004 — partial transition-matrix evidence adjudication

**Disposition: partial evidence, no new acceptance case, no blocker closure.** The frozen E2-03-AC004 requirement remains unchanged and still requires direct D/DP evidence for every specified transition and schedule row.

The existing missing-current-board route begins from `WorldCreate`, then exercises the original `GameTitleLoop` W selector, `WorldLoad`, `BoardOpen` for absent board 1, P play, one real paused cycle, and return to title. The compiled Pascal probe and shared production replay compare three P/C/T checkpoints. The route matched **36/36 defined fields**. Values read beyond the zero-length board record (including allocator-dependent name/stat/tile/script data) remain excluded under the nondeterminism contract.

The direct probe and comparator are already represented in `tools/pascal-compat/TITLEIN.PAS` mode N, `tools/pascal-compat/compare-title-lifecycle.js --world-select-play-empty`, and `tools/runtime-compat/oop_movement.c::run_integrated_title_world_select_play_empty_start_checks`. The comparator ran again in the clean 2026-12-03 suite (all 88 configured comparisons passed). The detailed original capture is documented in [the missing-current-board route evidence](2026-11-28-e2-02-missing-current-board-title-route.md); the clean-run record is [here](2026-12-03-e2-clean-suite-after-harness-fixes.md).

This supplies D/DP evidence for one existing row only. Other transitions and schedules remain unverified, so AC004 is partial and E2-03 remains open.
