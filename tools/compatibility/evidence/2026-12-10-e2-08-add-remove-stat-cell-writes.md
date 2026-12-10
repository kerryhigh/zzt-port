# E2-08 AddStat and RemoveStat cell writes

**Date:** 2026-12-10  
**Evidence:** D+DP  
**Result:** The frozen `AddStat` and `RemoveStat` redraw sites now have direct compiled-Pascal and current-production differential evidence. E2-08-AC002 remains partial; E2-08-AC005 remains pending.

## Result

Two fresh Turbo Pascal 5.5/DOSBox-X sessions repeated the retained 2,692-byte `STATMOVE.OUT` capture exactly (SHA-256 `911E6663E978BCA4AB23DFAD3271CFBA3CE9E39798273297F7E2DECCD952AFCA`). One current D/DP comparison matched all 990 fields. Four stat removal/addition routes matched six ordered video writes and all 24 x/y/DOS-attribute/CP437 tuple fields.

| Route | Source behavior | Ordered writes | Result |
| --- | --- | ---: | --- |
| RemoveStat ID 2 at (10,10) | Restore the removed stat's `Under` tile | 1 | Match: video coordinate (9,9), attribute 15, CP437 space 32. |
| RemoveStat ID 151 at fringe (61,26) | Retain the legal outer tile-array access and draw the restored tile | 1 | Match: video coordinate (60,25), attribute 15, CP437 space 32. |
| RemoveStat ID 151 then AddStat at the reused tile | Restore then place a replacement stat | 2 | Match in order: (60,25,15,32), then (9,9,42,0). |
| RemoveStat ID 151 with a shared active data alias, then AddStat | Preserve the active script alias while reusing storage | 2 | Match in order: (60,25,15,32), then (9,9,42,0). |

The four routes include the `RemoveStat` draw at `GAME.PAS:947` and the successful `AddStat` draw at `GAME.PAS:923`. The two replacement routes retain the source-defined RemoveStat-before-AddStat order and existing allocation alias conditions. These observations verify the listed draw calls in the exercised success paths; they do not establish behavior for every stat count, placement coordinate, or allocation outcome.

## Source and implementation

- Reference source: unchanged reconstructed `GAME.PAS:923` (`AddStat`) and `GAME.PAS:947` (`RemoveStat`). `BoardDrawTile` converts the one-based tile coordinates to zero-based video coordinates.
- Reference `GAME.PAS` SHA-256: `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.
- Probe: [`STATMOVE.PAS`](../../pascal-compat/STATMOVE.PAS), SHA-256 `6FF27CA74FDE3DCB5D29019F577534C13C92F3FC9606359A902D4764590B8A9A`; it installs an output-only video callback and invokes unchanged Pascal stat routines using controlled tile/stat state.
- Comparator: [`compare-stat-move.js`](../../pascal-compat/compare-stat-move.js), SHA-256 `ACA2106FC176EFEC3AADE1C68BE619724BAC95BFCF647A963F53E7FDEFF9AF66`.
- Production path: `zoo_stat_remove` / `zoo_stat_add` -> `zoo_board_draw_tile` -> video callback; capture entry point `run_oop_stat_move_capture_checks` in `oop_movement.c`. No production gameplay source changed.
- Production `zoo_game.c` SHA-256: `C7015A92DE656529F82463128C7E611660578E9E308709E55F03279EB4AF5606`; production capture harness SHA-256: `127A1F4A928454DE0B258505F47777D11FC5E9A9E322F11967B7BAFBFD1D3212`.
- The compared production WebAssembly module was 302,035 bytes, SHA-256 `65CD9D5F3AA350CCDCF5B6D5208A8AB4DDFE66BB5056461DD0F14EBB9D62B66C`.
- The shared direct Pascal capture is [`2026-12-10-e2-08-move-stat-cell-events.out`](2026-12-10-e2-08-move-stat-cell-events.out), 2,692 bytes with SHA-256 `911E6663E978BCA4AB23DFAD3271CFBA3CE9E39798273297F7E2DECCD952AFCA`.

## Verification boundary

- Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -StatMoveOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'` (exit 0).
- The verifier compiled and ran two fresh Turbo Pascal 5.5 sessions, checked byte-identical output, compared the current production harness against all 990 output fields, and passed the focused runtime suite once.
- Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node v22.19.0; Python 3.13.7; PowerShell 7.6.9.
- Compared implementation tree: local revision `7e88df68d2a91e396b4db126176e34ce09e038d1`, tree `3510a4ee157c28011e882e36e0c10813eb527486`; the equivalent published checkpoint at test time was `81c4439ad7e1fa9dc3ef7e64cb7672ce8dedc3e9` with the same tree.
- The probe captures the unchanged Pascal video callback during controlled `RemoveStat` and `AddStat` calls. It does not replace gameplay, allocator, RNG, clock, or hardware behavior. Production executes the real shared stat and tile-draw routines.
- This verifies two source call sites in selected branches. It adds no acceptance case, integrated replay fixture, clean-suite credit, or blocker closure. `BoardPrepareTileForPlacement` and the broader E2-08 caller/event matrix remain open. No unexplained mismatch was observed.

## Reproduction

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -StatMoveOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```
