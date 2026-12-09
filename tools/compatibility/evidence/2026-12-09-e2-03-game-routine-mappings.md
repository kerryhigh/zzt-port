# Supplemental E2-03 shared routine mapping: stat operations and tile lookup/draw

**Date:** 2026-12-09  
**Purpose:** source-to-production mapping only; reuses already published direct Pascal/production evidence. No probe was rerun, no result count is added, and no acceptance ID changes. The frozen inventory remains 58 cases.

## Mappings

| Pascal routine | Shared LibZoo implementation | Reused evidence | Scope limit |
|---|---|---|---|
| `GAME.PAS::MoveStat` | `zoo_game.c::zoo_stat_move` | `STATMOVE.PAS`, `compare-stat-move.js`; 69/69 standard movement fields; 881/881 fields in the nine-scene movement/redraw/inactive-slot matrix; and 935/935 in the later 11-scene declared-bound matrix | Player movement variants, all caller contexts, and full lifecycle integration remain partial. |
| `GAME.PAS::RemoveStat` | `zoo_game.c::zoo_stat_remove` | `STATMOVE.PAS`, `compare-stat-remove.js` / `compare-stat-move.js`; alias release 95/95 and 990/990; upper-bound matrix 935/935 | Other allocation/free histories, all stat IDs, board cleanup, and the lifecycle matrix remain partial. |
| `GAME.PAS::GetStatIdAt` | `zoo_game.c::zoo_stat_get` | `ELMOVE.PAS`, `compare-element-move.js`; stat-present and no-stat routes, 2/2 routes and 68/68 captured fields | This proves the lookup outcomes used by `ElementMove`, not every caller or coordinate boundary. |
| `GAME.PAS::BoardDrawTile` | `zoo_game.c::zoo_board_draw_tile` | `ELMOVE.PAS`, `compare-element-move.js`; ordered draw writes captured in both `ElementMove` routes, within 2/2 routes and 68/68 fields | This does not establish every draw caller, board edge, or presentation adapter. |

The test harnesses invoke the listed shared routines (directly or through the original `ElementMove` call path) and capture state/draw outcomes. Existing evidence is linked from the [source inventory](../acceptance_inventory.json); individual reports are [MoveStat](2026-12-02-e2-06-stat-move.md), [MoveStat inactive slots](2026-12-02-e2-06-stat-move-inactive-slots.md), [MoveStat declared upper bound](2026-12-02-e2-06-stat-inactive-slots-upper-bound.md), [RemoveStat alias reuse](2026-12-02-e2-06-stat-remove-alias.md), [RemoveStat inactive alias](2026-12-02-e2-06-stat-inactive-alias-retain.md), and [ElementMove](2026-12-09-e2-04-element-move.md).

## Current-source check

The current production translation unit is `third_party/libzoo/src/libzoo/zoo_game.c`, SHA-256 `7b72235ba2f1e87c793fc5a307827ec29d85ad48f4a89939a7bd46c781798cf9`. Function-body SHA-256 checks between the cited test source revisions and current `HEAD` matched exactly:

- `zoo_stat_move`: `941b7200c69d85f3343e0cfab4aa2fc47d442828fc52b7da120fa0d917dd764e` (test revision `3417d70737018e0d73aaf7dc97789d20dbb95f38`).
- `zoo_stat_remove`: `2728c8ab35cdc0232161b0e0837f3fd36799fe041094d51969ac85737eee3697` (test revision `e64e948c5240385e017c378c7ce326b90ff8ae38`).
- `zoo_stat_get`: `fd41e3195857b63447ada2d045103c631f60e0075d95b61a64fb83f140f14a84` (test revision `7d146289943616febd262a7667c39f6e51bcb36b`).
- `zoo_board_draw_tile`: `95324db7f4ce4be4eb98ef22f3b2a97dac553a601e387a1b416588c9bcd35282` (test revision `7d146289943616febd262a7667c39f6e51bcb36b`).

These hashes establish that the production function bodies exercised by the cited direct differentials are unchanged at the current source revision. They do not expand those tests' route coverage. This mapping is source-inventory maintenance (**S**) that reuses existing **D/DP/P** evidence without double-counting probes or fields. E2-03-AC001 and Engine 2.0 remain open.
