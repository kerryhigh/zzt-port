# E2-01 source routine inventory audit

## Result

The frozen source inventory contains a row for every procedure/function declaration site in the eleven Engine 2.0 source units: **326/326 declaration locations match**, with **0 missing** and **0 stale** locations. The 326 declaration sites include forward declarations; they correspond to **223 unique routine records**. `GAMEVARS.PAS` defines no procedures or functions in this source set.

This is source-derived (S) enumeration evidence only. It does not show that each routine maps to one shared production implementation and a test, or that UI/file/input routines have a justified adapter exclusion. **181 of 223 routine records remain explicitly marked `requires_shared_mapping_or_adapter_exclusion`; E2-01-AC001 remains partial.** No acceptance ID was added and no blocker was closed.

## Declaration-site cross-check

| Pascal unit | Declaration sites | Unique routine symbols | Inventory locations | Result |
| --- | ---: | ---: | ---: | --- |
| `ZZT.PAS` | 2 | 2 | 2 | match |
| `GAMEVARS.PAS` | 0 | 0 | 0 | match |
| `GAME.PAS` | 106 | 54 | 106 | match |
| `ELEMENTS.PAS` | 75 | 67 | 75 | match |
| `OOP.PAS` | 27 | 22 | 27 | match |
| `EDITOR.PAS` | 36 | 27 | 36 | match |
| `INPUT.PAS` | 14 | 10 | 14 | match |
| `KEYS.PAS` | 2 | 1 | 2 | match |
| `SOUNDS.PAS` | 16 | 11 | 16 | match |
| `TXTWIND.PAS` | 29 | 17 | 29 | match |
| `VIDEO.PAS` | 19 | 12 | 19 | match |
| **Total** | **326** | **223** | **326** | **match** |

The check compares each declaration's source path, line number, and routine name against the frozen `source_inventory.routines` locations. It also reports source hashes and current mapping-status counts. The unchanged inventory revision is `engine-2.0-initial-freeze`.

## Reproduction

Run `python tools/compatibility/audit_pascal_routine_inventory.py`. It exited `0` and reported `result=passed`, `matched_declaration_sites=326`, empty `missing_inventory_declarations`, and empty `stale_inventory_locations`.

- Audit script SHA-256: `28AF5170CD20928FACE1B7E40BA8E48B8A1E4A548A2E714EBB982770D2306BAD`.
- Root revision at audit: `36940c38e08eab518d910329fd40df27e7ef1b56`, tree `48c7a8282932eb58f10483510875159df7a32666`.
- Reconstructed source implementation revision: `ff2ecef7663d84cee403f4d29b021734ef1ab6a0`, tree `4e64111ffea8955d254ccf5d062990dc911ec011`.
- The audit did not invoke Turbo Pascal, DOSBox-X, the production runtime, or any gameplay test. The source files were read without modification.

The 11 source-unit SHA-256 values are emitted in the audit's JSON output. This record verifies inventory coverage only; routine-to-production/test mapping and adapter scope decisions remain required for E2-01-AC001.
