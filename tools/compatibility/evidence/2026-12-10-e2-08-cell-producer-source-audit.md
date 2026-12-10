# E2-08-AC005: cell-output source call-site audit

**Evidence class:** S. This is a source-derived inventory and scope review, not a compiled-Pascal probe or direct production differential.

## Frozen source inventory

`tools/compatibility/build_cell_producer_inventory.py` enumerates every direct `BoardDrawTile` and `VideoWriteText` call in the five reconstructed Pascal engine/editor units. The frozen inventory records **58 `BoardDrawTile` requests** and **206 direct `VideoWriteText` writes** (**264 source call sites** total), with stable IDs, exact module and line, containing routine, call text, evidence class, scope, linked fixture/evidence, and current verification status. The reference-source hashes are checked against `tools/compatibility/reference_source_hashes.sha256`.

The two source layers are listed separately. A `BoardDrawTile` request can produce a cell through the shared draw callback; `VideoWriteText` is a direct logical-cell output. These source-call counts are not probe, route, or test totals.

## Current classification

- **1 verified D/DP site:** `ElementMessageTimerTick` bottom-row output; seven direct routes compare 157 ordered writes and 642 event fields.
- **77 partial D/DP sites:** 51 shared board-draw callers, the seven `BoardDrawTile` output branches, and 19 text-window open/title/line/close writes. Existing direct probes exercise selected caller and branch paths, not every route in this inventory.
- **159 presentation-only S sites:** sidebar, prompt, loading/save, editor-help, and post-shutdown message writes. These are frontend presentation output; LibZoo exposes sidebar state updates and the display callback instead of reproducing DOS text-memory calls. The callback boundary and the x=60–79 sidebar distinction are described in the [platform-neutral cell-capture evidence](2026-11-28-e2-08-platform-neutral-cell-capture.md); `GamePrintRegisterMessage`'s output runs after `VideoUninstall` and `SoundUninstall` ([RNG caller evidence](2026-11-28-e2-07-register-message-rng.md)).
- **27 pending sites:** 6 editor tile-preview/stat/flood-fill draw requests, one board-transition draw request, 15 editor canvas/title writes, four `DeleteCurrLine` writes, and one animated `TransitionDrawToFill` write. They are not classified as presentation-only and lack a direct ordered-cell D/DP comparison.

The direct D/DP text-window results remain bounded to Scroll/title/body, label jump, append, and selected close/restore cases. The pending rows and the partial caller rows keep E2-08-AC002 and AC005 open. The source-only presentation classification is not substituted for the pending logical cell-event comparisons.

## Reproduction

```powershell
py tools/compatibility/build_cell_producer_inventory.py
py tools/compatibility/build_cell_producer_inventory.py --check
```

The audit checks the frozen call-site counts, stable IDs, production symbol references, required fixture/evidence paths, and reconstructed Pascal source hashes. It does not run a game, add acceptance cases, or claim D/DP/I verification.
