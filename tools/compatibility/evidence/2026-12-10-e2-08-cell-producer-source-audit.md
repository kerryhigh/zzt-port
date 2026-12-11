# E2-08-AC005: cell-output source call-site audit

**Evidence class:** S. This is a source-derived inventory and scope review, not a compiled-Pascal probe or direct production differential.

## Frozen source inventory

`tools/compatibility/build_cell_producer_inventory.py` enumerates every direct `BoardDrawTile` and `VideoWriteText` call in the five reconstructed Pascal engine/editor units. The frozen inventory records **58 `BoardDrawTile` requests** and **206 direct `VideoWriteText` writes** (**264 source call sites** total), with stable IDs, exact module and line, containing routine, call text, evidence class, scope, linked fixture/evidence, and current verification status. The reference-source hashes are checked against `tools/compatibility/reference_source_hashes.sha256`.

The two source layers are listed separately. A `BoardDrawTile` request can produce a cell through the shared draw callback; `VideoWriteText` is a direct logical-cell output. These source-call counts are not probe, route, or test totals.

## Current classification (verified 2026-12-10)

- **80 direct D/DP sites:** every cell row requiring engine evidence has direct compiled-Pascal/production evidence. This includes all 58 `BoardDrawTile` request/branch rows and the remaining direct `VideoWriteText` engine rows. The two transition rows `E2-08-CELL-GAME-0363` and `E2-08-DRAW-GAME-0424` now compare 4,670 ordered transition cell writes; see [transition cell-event evidence](2026-12-10-e2-08-transition-cell-events.md). The frozen inventory contains zero partial D/DP rows.
- **184 presentation-only S sites:** sidebar, prompt, loading/save, editor-help, editor tile-preview/stat/flood-fill redraws, editor canvas/title/cursor/palette output, four text-editor cursor/insert-mode writes, and post-shutdown message writes. Source review confirms `zoo_editor_flood_fill` and the shared editor mutation APIs do not write video cells; the 21 editor call sites emit only editor presentation around shared editor state mutations, which remain separately tracked under E2-09. The four TXTWnd callsites at lines 406, 408, 412, and 416 belong to outer `TextWindowEdit` after its nested `DeleteCurrLine` helper returns; `zoo_window_edit_key` handles shared document/cursor state while the frontend owns those cell writes. LibZoo exposes sidebar state updates and the display callback instead of reproducing DOS text-memory calls. The callback boundary and x=60–79 sidebar distinction are described in the [platform-neutral cell-capture evidence](2026-11-28-e2-08-platform-neutral-cell-capture.md); editor mutation coverage is summarized in the [editor source-scope audit](2026-12-03-e2-09-editor-source-scope-audit.md); `GamePrintRegisterMessage`'s output runs after `VideoUninstall` and `SoundUninstall` ([RNG caller evidence](2026-11-28-e2-07-register-message-rng.md)).
- **0 pending cell sites.** The generated inventory maps 264/264 source locations to direct D/DP evidence or an S presentation classification. The separate sound inventory maps all 42/42 sound producers to direct D/DP evidence. E2-08-AC005 is complete.

E2-08-AC002 remains partial even with the source-call inventory resolved: it requires broader combinations of gameplay state and caller policy, including a complete normalized logical-cell/event transcript. The D/DP text-window results remain bounded to selected Scroll/title/body, label-jump, append, and close/restore routes. `DrawPlayerSurroundings` phase 0, 1, and 2 now have all-origin matrices, but this does not replace integrated gameplay or the remaining caller coverage. The source-only presentation classifications do not stand in for logical cell-event comparisons.

## Reproduction

```powershell
py tools/compatibility/build_cell_producer_inventory.py
py tools/compatibility/build_cell_producer_inventory.py --check
```

The audit checks the frozen call-site counts, stable IDs, production symbol references, required fixture/evidence paths, and reconstructed Pascal source hashes. It does not run a game, add acceptance cases, or claim D/DP/I verification.
