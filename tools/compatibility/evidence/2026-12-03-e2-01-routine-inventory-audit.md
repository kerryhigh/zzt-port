# E2-01 reconstructed Pascal routine inventory audit

## Result

The frozen source inventory matches every declaration site in the eleven audited reconstructed Pascal units: 326/326 sites mapped to 223 routine records. There are no missing declarations, stale source locations, or explicit adapter-scope errors. A total of 112 routine records still require a shared implementation mapping or a justified adapter exclusion; three records remain partially mapped.

This is source-inventory evidence only. The audit does not invoke Turbo Pascal, run production gameplay, or establish behavioral compatibility. It adds no acceptance case, integrated replay fixture, clean-suite credit, or blocker closure.

## Reproduction

- Command: `python tools/compatibility/audit_pascal_routine_inventory.py`
- Exit code: 0
- Inventory revision: `engine-2.0-initial-freeze-correction-1`
- Source units: 11
- Routine records: 223
- Declaration sites: 326
- Matched declaration sites: 326
- Remaining mapping or adapter-exclusion decisions: 112
- Partial mappings: 3
- Missing declarations / stale locations / adapter errors: 0 / 0 / 0
- Pascal oracle invoked: no
- Production gameplay invoked: no
- Source revision: `c428711d285245d2e8718eb58320986a1379092d`; the current editor inventory row updates are in the worktree and included in this audit.

## Subsequent audit

This file preserves the earlier source-revision snapshot. Its 112-row pending count was superseded by the 2026-12-03 BoardChange source mapping and re-audit in [the current mapping record](2026-12-03-e2-01-boardchange-routine-mapping.md), which reports 114 rows with a mapping/scope decision and 109 still requiring one.
