# E2-04 BearTick current-production D/DP recheck

## Result

The current production Bear callback matches all six existing direct compiled-Pascal cases: **86/86 captured integers**, made up of 80 behavior fields and six case identifiers. The comparator exited 0 with no differences. This recheck reused the existing Turbo Pascal output; it did not compile or run Pascal again.

The four movement rows compare 24 callback fields plus four case IDs. The player and Breakable attack rows compare 56 callback fields plus two case IDs, including health, stat count/current stat, target and Bear tiles, message timer and bytes, and the logical sound queue. The source predicates are not emitted by the probes; branch outcomes below are source-derived (S) from controlled inputs, Pascal source order, and the matched results.

## Frozen branch routes

| Inventory ID and source condition | True route(s) | False route(s) | Not reached | Mapping basis and limit |
| --- | --- | --- | --- | --- |
| `E2-04-BR-ELEMENTS-0171` `X <> Player.X` | `horizontal_first`, `range_stop`, `solid_block`, `player_attack_nonlethal`, `breakable_attack` | `aligned_vertical` | none | Controlled X coordinates map the outer alignment test. |
| `E2-04-BR-ELEMENTS-0172` `Difference(Y, Player.Y) <= 8-P1` | `horizontal_first`, `solid_block`, `player_attack_nonlethal`, `breakable_attack` | `range_stop` | `aligned_vertical` | The first four use P1=0 and vertical separation 0 or 3; range-stop uses P1=6 and separation 3, above the threshold 2. |
| `E2-04-BR-ELEMENTS-0178` `Difference(X, Player.X) <= 8-P1` | `aligned_vertical` | `range_stop` | `horizontal_first`, `solid_block`, `player_attack_nonlethal`, `breakable_attack` | The aligned case is tested after the X-different branch is skipped; range-stop has X separation 5 with threshold 2. Other X-different routes jump to movement first. |
| `E2-04-BR-ELEMENTS-0188` destination is walkable | `horizontal_first`, `aligned_vertical` | `range_stop`, `solid_block`, `player_attack_nonlethal`, `breakable_attack` | none | Empty destinations move. Range-stop tests the Bear's current tile; Solid, Player, and Breakable destinations enter the non-walkable route. |
| `E2-04-BR-ELEMENTS-0190` destination is Player or Breakable | `player_attack_nonlethal`, `breakable_attack` | `range_stop`, `solid_block` | `horizontal_first`, `aligned_vertical` | Controlled destination elements map the compound condition. The probe does not distinguish internal short-circuit evaluation of its `or` expression. |

Stable case IDs are the comparator's existing six routes: 1 `horizontal_first`, 2 `aligned_vertical`, 3 `range_stop`, 4 `solid_block`, 5 `player_attack_nonlethal`, and 6 `breakable_attack`. The case layouts and source-derived predicates are documented in `tools/pascal-compat/BEARPROBE.PAS` and `ELEMENTS.PAS:165-196`.

## Reproduction and provenance

- Comparator: `node tools/pascal-compat/compare-bear-tick.js build/pascal-compat-bear-tick/BEARPROB.OUT build/runtime-compatibility/oop_movement.wasm`; exit code 0.
- Direct Turbo Pascal output reused: `BEARPROB.OUT`, 213 bytes, SHA-256 `71C26A7DF8C80237BE52AEB887C23397D3508D7E3364144CE3B1C6BF91846A1C`; produced by the existing direct probe recorded in [Bear attack branch evidence](2026-11-29-e2-04-bear-attack-branches.md). Turbo Pascal 5.5 and DOSBox-X 2022.09.0 were not invoked for this recheck.
- Current production capture reused: `oop_movement.wasm`, 220,899 bytes, SHA-256 `7BDB4C2B6E9C6D71C6375CF7AD2C55FE7A54D452B1F3D2692879FF3B301A8E87`; shared-engine source local revision `ff2ecef7663d84cee403f4d29b021734ef1ab6a0`, tree `4e64111ffea8955d254ccf5d062990dc911ec011`; published source mirror `45848243232bb9daba6bf2a97f9ce8ae91d7c9a1` has that same tree.
- Source hashes: `ELEMENTS.PAS` `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; `zoo_elements.c` `4EEFE794F77C28219EBE4090E39B2BA61173B514808351DF88B465E5D3894747`; `BEARPROBE.PAS` `2EDFB369DA38F3C38624C094B4C404DFFD6CF4C3C5108D99D72CCD504E05835D`; comparator `247CF1918E513DAF60BB6134DAF4EDCF6D91EEFDFe6B9A4BB1E40050C57FFE6F`; production harness `DA62137748FF118C9EA2FEea2569027301635BE0D4EFE905C180B60C75013607`.
- Tool versions for this comparator: Node.js `v22.19.0`, Python `3.13.7` (manifest/report generation). The existing runtime suite passed with exit 0 on this same production capture during the 2026-11-30 Pusher Step-Y predicate check; that suite was not rerun here.

The movement cases only compare the callback's captured movement/tile fields. The player attack is nonlethal; lethal Bear attack behavior, integrated Bear interaction in E2-10, and comparison against an authentic shipped `ZZT.EXE` remain open. This is focused partial evidence only: no acceptance ID, clean-suite run, integrated fixture, or blocker was closed.
