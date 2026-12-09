# E2-01 editor shared-API map refresh

## Result

This is a source-map and evidence-metadata correction, not a new behavioral probe. Current `native-lib.c` wrappers delegate tile placement, plotting, preparation, copy/paste, text placement, stat updates, stat-text updates, board-info edits, board append/clear, and board switching to shared LibZoo/game APIs. The JNI layer retains Android argument conversion, validation, and redraw requests. The prior checklist wording that placed placement/paste/stat mutations in JNI was stale.

`EditorLoop` remains a mixed frontend dispatcher. Its selected state-changing routes map to shared APIs and the existing fixtures, but this map does not claim complete branch, failure, or allocation-history coverage. Editor lifecycle and broader workflow routes also remain open. The editor routine inventory now classifies `EditorLoop` as a mixed dispatcher with selected shared routes mapped and full route coverage pending; no acceptance ID or status changed.

## Reused evidence

- **S:** Current wrapper/API routing is visible in `app/src/main/cpp/native-lib.c`, `third_party/libzoo/src/libzoo/zoo_editor.c`, and `third_party/libzoo/src/libzoo/zoo_game.c`.
- **D/DP/P:** Existing placement and paste comparisons are recorded in [shared editor API evidence](2026-12-03-e2-01-shared-editor-api.md); append, clear, board selection, and other editor routes have their linked route-specific records in the frozen inventory.
- **D/DP/P:** The accepted editor save route executes the original Pascal `GameWorldSave`/`WorldSave`/`BoardClose`/`BoardOpen` path and matches all 835 `.ZZT` bytes against shared LibZoo. The six-route gate differential matches 204/204 fields, including the empty-filename route. See [save-gate WorldSave evidence](2026-12-03-e2-09-editor-save-gate-worldsave.md) and [empty-filename evidence](2026-12-03-e2-09-editor-empty-save-filename.md).

The D/DP/P results above were reused from their existing records; this map refresh did not rerun Turbo Pascal, runtime, serializer, Windows, or Android tests. `.HI` frontend file acquisition, prompts, and name entry remain adapters; broader editor save/error and workflow coverage remains outstanding. E2-01-AC003 remains partial.
