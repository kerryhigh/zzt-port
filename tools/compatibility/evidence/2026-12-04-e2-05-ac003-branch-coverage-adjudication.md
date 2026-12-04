# E2-05-AC003 — parser counts and executable branch coverage

Date: 2026-12-04  
Result: **complete** by reusing existing direct evidence and rerunning the frozen inventory audit  
Evidence class: **S + D + DP**  
Blocker E2-05: remains **partial**; AC002 remains open.

## Frozen acceptance scope

AC003 requires retaining the existing direct parser counts and edge tests, then covering missing OOP command branches without adding duplicate probes. The adjacent combined parser/state, lock, recursion, termination, malformed-input, RNG/sound, and interaction matrix belongs to E2-05-AC002; that case remains partial. No case definition or inventory ID changed.

## Existing compiled-Pascal and differential evidence reused

- `OopReadWord`: **775/775** direct input comparisons.
- `OopReadValue`: **524/524** direct input comparisons.
- `OopReadLineToEnd`: **1,538/1,538** direct input comparisons.
- Source branch inventory: **178/178** executable OOP branch rows carry direct Pascal and production comparison evidence (D+DP); seven comment/string rows are explicitly excluded as non-executable. The current rows link their fixtures, oracle outputs, and evidence in `tools/compatibility/acceptance_inventory.json`.
- Existing sources include [parser branch-map evidence](2026-12-01-e2-05-oop-parser-branch-map.md), [dispatch branch-map evidence](2026-12-01-e2-05-oop-dispatch-branch-map.md), [branch coverage gate](2026-12-01-e2-05-oop-branch-coverage-gate.md), [existing subroutine branch map](2026-12-01-e2-05-oop-existing-subroutine-branch-map.md), and [script-entry differential](2026-12-01-e2-05-oop-script-entry-differential.md). No direct Pascal session or differential was repeated for this adjudication.

## Current audit

Command: `python tools/compatibility/audit_oop_dispatch_inventory.py`  
Result: exit **0**; `OOP executable branch routes: 178/178 D+DP`; `OOP source inventory audit: PASS`.  
Audit root: local source commit `5d8a0ef970e8f34485715bd603e42b45da544252`, tree `19de786f1b1343898e33d8cfcbd013941403f4f8`. This audit verifies the frozen source-to-evidence inventory; it is not counted as a new D or DP behavior probe.

The OOP production source `third_party/libzoo/src/libzoo/zoo_oop.c` is unchanged from the mapped direct-route source checkpoint `234c8c36c8224cbe9b48bc632077c1cd20206274`; the current commit only updates compatibility records and checklist status.

## Closure boundary

AC003 now passes its finite parser-count and missing-branch criteria. No new acceptance case, fixture, direct Pascal session, comparison, integrated fixture, or release-blocker closure is claimed. AC002 still requires the broader per-command parser/state and interaction matrix, so E2-05 remains open.
