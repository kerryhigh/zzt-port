# Editor board-info numeric prompt cancellation

**Result:** the original compiled Pascal route and shared LibZoo preserve two distinct empty-input quirks. Canceling the row-2 `Maximum shots?` prompt leaves `MaxShots` at 37 but still sets `wasModified`; canceling row 9's `Time limit?` prompt leaves 321 seconds and leaves `wasModified` false. The production differential matched all four state fields across both routes.

This is supplemental **D+DP+P+S** evidence for **E2-09-AC002**. The acceptance inventory stays frozen at 54 cases; AC002 remains partial, and this route closes no acceptance case or blocker.

## Direct compiled-Pascal evidence

- Source: `third_party/reconstruction-of-zzt/SRC/EDITOR.PAS::EditorEditBoardInfo`, lines 298–335. The dirty check runs before the row `case` and covers Enter on rows 1–8. Row 2 calls `Val` only for a nonempty numeric string; row 9 is outside the dirty range and likewise skips `Val` for an empty string.
- Probe: `tools/pascal-compat/EDBINFO.PAS`, SHA-256 `FEB07747A8D037A39B2461A28DF0A72F9B07F25B16547B1F0318FC6FC6134E57`. The verifier calls the real nested routine from the compiled Pascal source and captures the state after each prompt route.
- Two independent fresh DOSBox-X 2022.09.0 sessions produced identical `EDBCAN.OUT` bytes: `37 1 2 0 321 0 2 0` followed by DOS CRLF. Raw size: 20 bytes. SHA-256: `2E9C2AC146B50F86E0AA06F823B4A0675FA39F26F1ACFFFC8C87D7E451A8BF0D`.
- Direct-only assertions verify the dialog title and exactly two input steps for each route. The production comparator checks `[MaxShots=37, dirty=1, TimeLimitSec=321, dirty=0]` against the compiled-Pascal capture: 4/4 fields.

## Instrumentation boundary and production checks

The Pascal gameplay routine and its mutation order remain unchanged. In a separate staging copy, `TextWindowSelect` supplies Enter on row 2 or row 9 and then Escape; the original prompt boundary receives an empty string for the corresponding numeric prompt. Only the two `Delay` calls for text-window open/close animation are suppressed in that staging copy because this probe compares engine state, not display timing. Original reference files were not edited, and expected values were not adjusted to production.

Production implementation: `third_party/libzoo/src/libzoo/zoo_editor.c::zoo_editor_update_board_info`. The shared harness is `tools/runtime-compat/editor_flood_fill.c::run_editor_board_info_cancel_probe`; direct comparison is in `tools/pascal-compat/compare-editor-board-info.js`. The direct comparator passed in the full Pascal runner. The standalone runtime compatibility suite passed after the pin was installed and again after the raw-byte storage correction (exit 0 for both runs).

The full compatibility regression runner exited 0 with 178 direct Pascal sessions, 89/89 configured comparisons, and all ten existing E2-10 fixtures passing; the cancellation route was added to the existing board-info comparison, not to the integrated corpus. This run reused existing build and staging directories and does not satisfy the E2-11 clean fresh-staging gate. No unexplained mismatch was found in this route. No acceptance status, new integrated-fixture credit, clean-suite credit, or blocker closure is claimed.

