# E2-08 MoveStat cell writes

**Date:** 2026-12-10  
**Evidence:** D+DP  
**Result:** The three frozen `MoveStat` cell-write call sites below now have direct compiled-Pascal and current-production differential evidence. E2-08-AC002 remains partial; E2-08-AC005 remains pending.

## Result

Two fresh Turbo Pascal 5.5/DOSBox-X sessions produced byte-identical 2,692-byte `STATMOVE.OUT` captures (SHA-256 `911E6663E978BCA4AB23DFAD3271CFBA3CE9E39798273297F7E2DECCD952AFCA`). One current-source D/DP comparison matched all 990 fields in the full stat-movement/removal probe. Its three player redraw routes matched 164 ordered cell writes and all 656 x/y/DOS-attribute/CP437 tuple fields.

| Route | Setup | Ordered writes | Result |
| --- | --- | ---: | --- |
| 1 | Adjacent player move from (30,13) to (31,13), dark board, torch 200 | 20 | Match; the first two writes exercise `GAME.PAS:1034-1035`, and 18 torch-boundary differences exercise `:1045`. |
| 2 | Player move from (1,1) to (60,25), dark board, torch 200 | 142 | Match; the non-adjacent route also exercises the existing `DrawPlayerSurroundings` calls. |
| 3 | Adjacent player move from (30,13) to (31,13), light board, torch 0 | 2 | Match; the two movement redraw calls execute without the dark-room branch. |

The remainder of the 990-field comparison retains the existing object-stat movement, inactive-stat slots, fringe coordinates, and `RemoveStat`/allocation-alias cases. Those checks remain part of the comparator and are not counted as additional MoveStat draw call sites here.

## Source and implementation

- Reference routine and verified call sites: unchanged reconstructed `GAME.PAS:1034`, `:1035`, and `:1045`. `MoveStat` draws the new and old player positions, then redraws cells whose torch visibility changed when the player moves one tile on a dark board.
- Reference `GAME.PAS` SHA-256: `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.
- Probe: [`STATMOVE.PAS`](../../pascal-compat/STATMOVE.PAS), SHA-256 `6FF27CA74FDE3DCB5D29019F577534C13C92F3FC9606359A902D4764590B8A9A`; it assigns an output-only `VideoWriteText` callback and records writes only during controlled calls to the unchanged Pascal `MoveStat` routine.
- Comparator: [`compare-stat-move.js`](../../pascal-compat/compare-stat-move.js), SHA-256 `ACA2106FC176EFEC3AADE1C68BE619724BAC95BFCF647A963F53E7FDEFF9AF66`.
- Production path: `zoo_stat_move` -> `zoo_board_draw_tile` -> the production video callback, with ordered writes captured by `run_oop_stat_move_capture_checks` in `oop_movement.c`. No production gameplay source was changed.
- The production WebAssembly capture was 302,035 bytes, SHA-256 `65CD9D5F3AA350CCDCF5B6D5208A8AB4DDFE66BB5056461DD0F14EBB9D62B66C`.
- The retained direct Pascal capture is [`2026-12-10-e2-08-move-stat-cell-events.out`](2026-12-10-e2-08-move-stat-cell-events.out), 2,692 bytes with SHA-256 `911E6663E978BCA4AB23DFAD3271CFBA3CE9E39798273297F7E2DECCD952AFCA`.

## Verification boundary

- The focused verifier ran two independent direct Pascal sessions and required byte-for-byte repeatability; one D/DP comparison and one focused production runtime suite passed.
- Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -StatMoveOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'` (exit 0).
- Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node v22.19.0; Python 3.13.7; PowerShell 7.6.9.
- The compared implementation tree was local revision `983ca261396c9b0832e0a47b937faa8550dcf347`, tree `9c7f5d76f568c9166f475655c2fd755adf0eb19d`, published at the then-current remote checkpoint `1489625616ee7fa561b8ab768f67e77eacc48cf2` with the same tree.
- The probe sets controlled stat/tile fields, dark-room state, and torch ticks. It does not replace the Pascal routine or production renderer, inject host pointer equality, or substitute RNG, clock, allocator, game-loop, or hardware output behavior.
- This verifies the listed shared cell-write caller slice. It adds no acceptance case, integrated replay fixture, clean-suite credit, or blocker closure. No unexplained mismatch was observed.

## Reproduction

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -StatMoveOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```
