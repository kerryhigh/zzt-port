# E2-05 OOP command-dispatch branch map

## Scope and evidence

This map attaches existing direct compiled-Pascal and production-differential
evidence to **49 already-frozen `OopExecute` branch rows**. It adds no test
case, Pascal session, comparator invocation, integrated replay fixture, or
acceptance closure. The evidence is **S+D+DP**: `OOP.PAS` supplies the source
route mapping, retained or previously captured Turbo Pascal output supplies
direct evidence, and the existing production comparison supplies DP evidence.
The machine-readable row records live in
`tools/compatibility/acceptance_inventory.json`.

The untouched reference `OOP.PAS` SHA-256 is
`d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`.
The shared production implementation is
`third_party/libzoo/src/libzoo/zoo_oop.c::zoo_oop_execute`; its source SHA-256
at the reviewed checkout is
`5e07c22a48227ad17c743112667bf3767b5cf8caf04c06ff382836eb64e507b1`.
Supporting probes were produced at different earlier revisions and with
different harness modules; each frozen row records the exact output and
production capture associated with its evidence group. All comparisons cited
below had previously passed. This pass reused those recorded results without
re-running them.

## Branch-route cross-reference

| Frozen branch rows | Direct Pascal route and production result | Coverage limit |
|---|---|---|
| `0600` | `OOPTHEN.PAS`, both true/false literal `#IF ... THEN` cases; 2/2 cases, 14/14 fields. | The map covers the separator token route in this fixture. |
| `0606`, `0619` | `OOPFLOW.PAS`, blocked/open `#GO` and `#TRY`; cases 8–11 within the 11-case, 121-field differential. | These scripted routes do not establish every destination element or push interaction. |
| `0631` | `OOPDIR.PAS` all 19 direction words (28/28 cases, 420/420 fields), plus `OOPRND.PAS` random-walk routes (6/6, 66/66 fields). | Random state is controlled by those probes; this is not general RNG-call-site coverage. |
| `0635`, `0638`, `0692` | `OOPFLAGS.PAS` `#SET`, `#CLEAR`, and `#END`; 22 rows, 427 flag bytes/lookups. | The captured duplicate, full-table, and overwrite cases do not exhaust malformed flag input. |
| `0641` | `OOPIFPRB.PAS`, 55 `#IF` outcomes; all matched. | Other command-interaction and multi-object cases remain for integrated replay. |
| `0645` | `OOPSHOOT.PAS`, successful and blocked shot routes; 2/2 cases, 24/24 fields. | Its production harness controls the `BoardShoot` result to isolate this OOP branch and sound queue; it does not independently prove `BoardShoot`. |
| `0650` | `OOPTHRW.PAS`, Empty/Water/Solid target routes; 3/3 cases, 63/63 fields. | Deterministic Star drawing is supplied by the harness; draw behavior has separate E2-04 evidence. |
| `0655`, `0656`, `0662`, `0664`, `0666`, `0668`, `0670`, `0672`, `0677`, `0679`, `0680`, `0683` | `OOPGIV.PAS`, 24 `#GIVE`/`#TAKE` cases across all six counters; 24/24 cases, 72/72 fields. Both subtraction choices and both nonnegative-result outcomes occur. | All counter names are valid; the `counterPtr = nil` route and `OopValue <= 0` route are not covered. `OopValue > 0` is observed only as true. |
| `0695`, `0697`, `0699`, `0725`, `0727` | `OOPFLOW.PAS`: `#ENDGAME`, both `#IDLE` cases, `#RESTART`, `#LOCK`, and `#UNLOCK`; included in 11/11 snapshots and 121/121 fields. | Only the named flow routes and their captured continuation behavior are mapped. |
| `0702`, `0712` | `OOPZR.PAS`, a checkpoint after `#ZAP` and another after `#RESTORE`; 2/2 checkpoints, 116/116 fields. | Preserves the observed quirk that one `#ZAP` changes only the first marker while `#RESTORE` restores all matching lines. |
| `0729` | `OOPSEND.PAS`, five send outcomes; 5/5 rows, 13/13 fields. | Only the listed receiver selectors and outcomes are covered. |
| `0733` | `OOPERR.PAS` invalid tile plus `OOPBD.PAS` successful `#BECOME`; the two successful replacement cases match 14/14 fields, and the malformed route matches its defined error fields. | Malformed-tile side effects are limited to defined observations; no undefined local residue is claimed. |
| `0741`, `0743`, `0745`, `0747` | `OOPPUT.PAS` eight board-edge cases (8/8, 80/80 fields) plus `OOPERR.PAS` zero-direction and invalid-tile errors (within 9/9, 144/144 stable fields). | Edge acceptance/rejection is covered at the tested cardinal boundaries; no claim is made for every pushable target. |
| `0757`, `0758`, `0760`, `0765`, `0770` | `OOPCHG.PAS` `#CHANGE EMPTY SOLID`: 1,586/1,586 board cells and 3,172/3,172 element/color fields; `OOPERR.PAS` invalid source and destination tile routes. | The valid default-color and full-board scan routes are compared. Malformed `#CHANGE` mutations depending on uninitialized Pascal stack locals are not compared; see the parser error-path evidence note. |
| `0772`, `0774` | `OOPPLAY.PAS`, five sound-queue cases including empty and nonempty text; 5/5 cases, 72/72 state/queue fields. | PIT playback cursor/duration is environment-dependent; the compared queue state is stable. |
| `0777`, `0779` | `OOPGIV.PAS` continues each counter script with positive `#CYCLE 5`, so the command dispatch and `OopValue > 0` route are observed after each counter operation. | The nonpositive `#CYCLE` route is not covered. |
| `0781`, `0783` | `OOPCHAR.PAS`, values -32768, -1, 0, 1, 127, 255, 256, and 32767; 8/8 cases, 32/32 fields. | Captures both accepted glyph values and rejected values. |
| `0787` | `OOPBD.PAS` successful `#DIE`; matched as part of the 2-case, 14-field object-replacement differential. | The result is checked after actual production stat removal. |
| `0791`, `0794` | `BINDSEL.PAS`, matching and missing selectors across five cases; 5/5 cases, 25/25 fields. | This direct differential covers selector outcomes. Self-pointer identity remains under the separate production-only regression and is not asserted as numeric pointer equality. |

The branch IDs above are the complete 27 command-dispatch rows plus the 22
listed internal predicate/loop rows. Their machine records link the exact
Pascal fixture, retained output path and byte hash, production module capture,
shared implementation, comparator, and route-specific result. The evidence
class means the row has a directly observed route and production comparison;
it does **not** mean every outcome of every compound predicate is complete.

## Reused artifacts and limitations

The pinned oracle artifacts are the `2026-12-01-e2-05-oop-*.out` files and
`2026-11-30-e2-05-oop-directions.out` / `2026-11-30-e2-05-oop-errors.out`
referenced on each inventory row. Production captures are likewise recorded
per row, including the 62,716-byte `oop_label.wasm` (`f836eed8…`), the
63,327-byte `oop_label.wasm` (`2b38827b…`), the 66,350/66,655-byte OOP
captures, `oop_errors.wasm` (`95c0c870…`), `oop_directions.wasm`
(`e21b9133…`), and `board_shoot.wasm` (`29b3dada…`). These are historical
captured artifacts, not files retained in the repository.

No new Pascal or production invocation occurred in this cross-reference, so
it gives no new runtime-suite or clean-suite credit. The full OOP command
matrix, remaining false predicate outcomes, command interactions, and E2-10
integrated replay remain outstanding. E2-05 stays open.
