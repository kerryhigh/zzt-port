# Reconstructed Pascal routine inventory refresh

**Date:** 2026-12-07  
**Evidence class:** S (source inventory only)  
**Status:** Source declaration audit passed. E2-01-AC001 and Engine 2.0 remain open.

## Result

The frozen inventory still contains 223 routine records for the same 11 reconstructed Pascal units. All 326 declaration sites match their recorded source locations; there are no missing declarations, stale locations, or duplicate references. The refreshed inventory has 131 routine records with a shared mapping or explicit scope decision, 92 still needing one, and four mapped records marked partial.

The E2-09 subinventory has 27 `EDITOR.PAS` routine rows. All 27 now carry an explicit source-scope classification: 19 state, file, or mixed routes remain in engine scope, and eight presentation/input routines are explicitly excluded. This refresh corrected ten previously unclassified rows: six UI/presentation exclusions and four existing shared-state or mixed-dispatcher mappings. Their existing probe and evidence links were reused; no behavior or acceptance case was added.

`EditorLoop` remains a mixed dispatcher with only selected shared-state routes mapped. `EditorEditStat`, `EditorEditStatText`, and `EditorGetBoardName` are mapped for their captured routes, with uncovered branches still partial. These classifications do not claim complete behavior coverage.

## Reproduction

```powershell
python tools/compatibility/audit_pascal_routine_inventory.py
python tools/compatibility/generate_progress.py
```

The captured machine-readable audit output is [`2026-12-07-e2-01-routine-inventory-refresh.json`](2026-12-07-e2-01-routine-inventory-refresh.json). The audit is source-only: it compiles no Pascal, runs no production gameplay, performs no D/DP comparison, and earns no runtime, integrated-fixture, or clean-suite credit. E2-09-AC001 remains partial and no Engine 2.0 blocker closes.

The inventory revision is unchanged. The reconstructed Pascal source remains untouched and is tracked by [`reference_source_hashes.sha256`](../reference_source_hashes.sha256).
