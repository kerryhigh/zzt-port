# E2-05 OOP `#GIVE` / `#TAKE` counter cross-reference

## Result

The existing 2026-11-29 clean Turbo Pascal run produced a 24-case `OOPGIV.OUT` matrix. Reusing those exact bytes, the current production comparator passed **24/24 cases and 72/72 fields**. The matrix covers both `#GIVE` and `#TAKE` for all six source counter names: `HEALTH`, `AMMO`, `GEMS`, `TORCHES`, `SCORE`, and `TIME`.

For each counter, it checks `#GIVE ... 1` from 32767 and 32766, and `#TAKE ... 1` from 0 and 1. Each script continues to `#CYCLE 5`, so the output also observes command position/control flow after boundary arithmetic. Each row compares the case number, resulting counter value, and object cycle.

## Oracle and production evidence

- Reused direct compiled-Pascal output from clean run `2026-11-29-c785d2a-clean-suite`, source commit `c785d2a46b359879cbfacc6fda45af4d128beb6d`, tree `721abc67c9a72ab61b63a7417ff33090bd38416f`.
- The output is pinned byte-for-byte in [`2026-12-01-e2-05-oop-give-take.out`](2026-12-01-e2-05-oop-give-take.out): 231 bytes, SHA-256 `5e6bf9345cee8ccb7e2756a3b338cc4ea0006e922e0c6dc54e2e42f47ceb7e85`.
- Reproduction of the production comparison: `node tools/pascal-compat/compare-oop-counter.js tools/compatibility/evidence/2026-12-01-e2-05-oop-give-take.out build/runtime-compatibility/oop_label.wasm`.
- That comparison exited 0 on 2026-12-01. The production capture was 62,716 bytes, SHA-256 `f836eed80d240d9f4f81850ac3ece2050494f23302925c0fbe28256f140593b1`. The complete runtime compatibility suite had passed in the immediately preceding 2026-11-30 direction differential run.
- Turbo Pascal 5.5 and DOSBox-X were not invoked for this recheck; the direct output was reused. The untouched reconstructed `OOP.PAS` hash remains `d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`.

## Inventory and limits

This maps the existing `GIVE`, `TAKE`, six counter-token rows, and their existing alias group to direct Pascal and production evidence. The same `#WALK` matrix also maps all five short/long cardinal and idle alias groups. No acceptance IDs or integrated fixtures are added, and no E2-05 acceptance criterion or blocker is closed.

The counter matrix does not cover malformed or missing counter arguments, unknown counter names, or every observable field of `OopExecute`. Those parser and command branches remain outstanding under the frozen inventory.
