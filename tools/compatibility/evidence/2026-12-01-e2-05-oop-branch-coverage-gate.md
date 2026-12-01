# E2-05 AC005 OOP branch coverage gate

**Result:** AC005's finite source-route requirement passes. The frozen inventory contains 185 OOP branch records: all **178 executable branch sites** have direct compiled-Pascal and production-comparison evidence; the other seven are explicitly excluded comment/string records. The source token, alias, and parser-error inventories also pass at 122/122, 6/6, and 9/9 D+DP rows. No acceptance IDs or release blockers were added or removed; E2-05 remains open because AC002/AC003 still require broader parser/state matrices and interactions.

## Audit enforcement

`tools/compatibility/audit_oop_dispatch_inventory.py` now fails if the frozen source totals change, an executable OOP branch lacks D+DP route evidence, or any mapped row lacks a fixture, oracle output, or checked-in evidence. It continues to audit exact token, alias, and `OopError` source facts and their direct-evidence mappings. The audit is called by `tools/pascal-compat/verify.ps1` before the Pascal verification runner.

The audit output on local source commit `c82a55a3ca2e339bd7c0eab8c14291ad7ff72f2a` (tree `a61a135ffad852c48ec4003f2bfa6cad9c355ee8`) was:

```text
Static OopWord literals: 58
Literal alias groups: 6
Dynamic source tokens/selectors: 64
  Element IDs: 54 (42 names, 12 empty)
  ColorNames: 7
  #BIND selectors: 3
OopError call sites: 9
Top-level acceptance cases: 54 (unchanged)
OOP executable branch routes: 178/178 D+DP; explicit non-executable exclusions: 7
OOP source inventory audit: PASS
```

`python tools/compatibility/audit_pascal_branch_inventory.py` also passed: 954 executable Pascal branch lines, 991 frozen records, 37 explicit non-executable exclusions, and no missing executable branch or incorrect exclusion. The current OOP subset is 185 records: 178 executable rows and seven comment/string records.

## Reused direct evidence

The final eight routes were added by the focused [`OOPWIN` text-window differential](2026-12-01-e2-05-oop-text-window-dispatch.md): one compiled Turbo Pascal session and one production comparison matched 7/7 cases and 756/756 captured fields. Its 178-branch mapping combines earlier direct route probes with the OOPWIN cases. This audit added no Pascal sessions, production comparisons, integrated fixtures, or probe cases; it only verifies the existing finite inventory and prevents mapped coverage from regressing.

The reconstructed `OOP.PAS` source remains unchanged at SHA-256 `d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`. The direct OOPWIN output is pinned separately in its evidence note. No full clean verification suite or E2-10 fixture was rerun for this inventory gate.

## Reproduction

From the repository root with Python 3.13.7:

```powershell
python tools/compatibility/audit_oop_dispatch_inventory.py
python tools/compatibility/audit_pascal_branch_inventory.py
```

Both commands exited 0 on the recorded source revision. AC005 is complete; AC002, AC003, and the E2-05 release blocker remain open.
