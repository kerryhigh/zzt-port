# E2-01 Pascal branch inventory source audit

Date: 2026-11-30  
Evidence class: S (source-derived inventory verification only)  
Result: passed for source-location accounting; no gameplay compatibility credit.

## Scope and method

The frozen `pascal_branch_sites` list was initially produced by searching each raw Pascal source line for `if`, `case`, `while`, `repeat`, or `for`. A raw-text search also finds those words in license comments, explanatory comments, and user-facing strings. The audit uses `tools/compatibility/pascal_lexer.py` to mask brace comments, nested `(* ... *)` comments, `//` comments, and single-quoted Pascal strings while preserving newlines and character positions. It then compares executable branch-token source lines against the frozen source locations.

Reference input is the untouched reconstructed source at `third_party/reconstruction-of-zzt/SRC/`; its SHA-256 values are recorded in [`reference_source_hashes.sha256`](../reference_source_hashes.sha256). No reference gameplay code or expected runtime result was changed. The audit has no environmental hooks and compiles or runs no Pascal gameplay routine.

## Reproduction

```powershell
python tools/compatibility/audit_pascal_branch_inventory.py
python tools/compatibility/audit_pascal_branch_inventory.py --apply-confirmed-exclusions
python tools/compatibility/audit_pascal_branch_inventory.py
```

Tool: Python 3.13.7. The `--apply-confirmed-exclusions` option only annotates frozen records that have no executable branch token at the corresponding lexical source line. It refuses to apply if an executable branch line is missing, an existing exclusion covers executable code, or duplicate locations exist.

## Result

- Executable branch source lines: **954**.
- Frozen branch records before classification: **991**.
- False positives explicitly excluded: **37** (29 comment lines, 8 string-literal lines).
- Executable branch locations missing from the frozen inventory: **0**.
- Existing exclusions incorrectly covering executable branches: **0**.
- Excluded records with no comment/string branch token at the recorded location: **0**.
- Duplicate source locations: **0**.
- Frozen branch records after classification: **991**, with all original IDs retained.
- Frozen mandatory acceptance cases: **54**, unchanged.

The 37 text-only entries are marked `scope_status=excluded_non_executable_text`, `evidence_class=S`, and carry a source-scope explanation and audit reference. This is inventory-accounting evidence, not a test of execution paths, production behavior, callback outcomes, or Pascal/production differentials. No blocker closes and no E2-10 fixture or clean-suite credit is added.

## Scanner limits

This is a lexical token-location audit, not a complete Pascal parser or preprocessor. It verifies that the inventory covers reserved branch keywords outside comments and string literals in the pinned reconstructed source; it does not prove reachability or runtime semantics, nor does it decide whether conditionally compiled code is active in a particular toolchain configuration. Direct compiled-Pascal and production evidence remains governed by the existing acceptance criteria.
