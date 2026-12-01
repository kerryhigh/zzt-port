# E2-05 OOP flag command cross-reference

## Result

The existing 2026-11-29 clean Turbo Pascal run produced a 22-row `OOPFLAGS.OUT` capture. Reusing those exact bytes, the current production comparator passed for the `#CLEAR`, `#SET`, and `#END` command routes. It compared two complete ten-slot flag maps and seven flag lookup results: 420 flag-length/data bytes and seven lookup values, **427 production fields** total.

The first script clears the last of two duplicate `DUP` flags, clears again, sets `BETA` into the first empty slot, attempts a case-insensitive duplicate `alpha`, and reaches `#END`. The second fills all ten slots and executes `#SET OVERFLOW`, checking the source-defined last-slot overwrite behavior. The map compares each Pascal short-string length and all 20 backing bytes, including stale tail bytes.

## Oracle and production evidence

- Reused direct Pascal output from clean run `2026-11-29-c785d2a-clean-suite`, source commit `c785d2a46b359879cbfacc6fda45af4d128beb6d`, tree `721abc67c9a72ab61b63a7417ff33090bd38416f`.
- Exact output is pinned in [`2026-12-01-e2-05-oop-flags.out`](2026-12-01-e2-05-oop-flags.out): 1,724 bytes, SHA-256 `7456445f2403ce40b35dfc883d81eb5276febbbc642d18ff8a6144f0ddeae683`.
- Production comparison: `node tools/pascal-compat/compare-oop-flags.js tools/compatibility/evidence/2026-12-01-e2-05-oop-flags.out build/runtime-compatibility/oop_label.wasm`; current production comparison exited 0 on 2026-12-01.
- Current production capture: 62,716-byte `oop_label.wasm`, SHA-256 `f836eed80d240d9f4f81850ac3ece2050494f23302925c0fbe28256f140593b1`.
- The direct Pascal output was reused; Turbo Pascal and DOSBox-X were not invoked for this recheck. The untouched reconstructed `OOP.PAS` SHA-256 remains `d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`.

## Inventory and limits

This maps the existing `SET`, `CLEAR`, and `END` token rows to direct Pascal and production evidence. It adds no acceptance ID, integrated fixture, or E2-05 top-level acceptance closure. Parser boundaries, invalid/empty flag names, and the remaining OOP command branches stay open.
