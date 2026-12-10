# E2-08 nested Conveyor cell writes

**Date:** 2026-12-10  
**Evidence:** D+DP  
**Result:** The frozen `ElementConveyorTick` cell-write sites at `ELEMENTS.PAS:494` and `:498` now have direct compiled-Pascal and current-production evidence. E2-08-AC002 remains partial; E2-08-AC005 remains pending.

## Source-site mapping

The existing `CONVPRB.PAS` fixture calls the original CW/CCW conveyor `TickProc` with a controlled eight-cell ring. Its output-only `VideoWriteText` callback records each ordered write. The paired production capture calls the actual shared LibZoo conveyor tick and draw routines.

- `ELEMENTS.PAS:494` copies a pushable ring tile into its predecessor and draws the destination. In `InitElementDefs`, `Cycle` defaults to `-1`, and `ElementDefs[0].Pushable` is explicitly `true` at line 1551. The `cw-boulder` and `ccw-boulder` routes each capture the wrapper's conveyor redraw followed by eight ring-copy writes from line 494. Those eight writes include the Boulder destination and the seven following empty tiles, preserving the original Empty-is-pushable sweep behavior.
- `ELEMENTS.PAS:498` clears and redraws a source ring tile when the next ring element is not pushable. In the `cw-adjacent-solid` route, the ordered writes begin with the conveyor glyph at screen cell `(9,9)`, the Boulder destination at `(8,9)`, and the cleared Boulder source at `(8,10)`. The second and third writes identify the line 494 destination draw and the line 498 source-clear draw, respectively.
- The already verified wrapper redraw calls at lines 524 and 541 remain separate rows. This evidence adds no new acceptance IDs.

## Direct differential

One fresh compiled Pascal capture matched the pinned `CONV-TICK.EXPECTED` output byte-for-byte. The current D/DP comparison matched all seven routes, 1,015 fixed output fields, 53 ordered cell writes, and 265 event fields (x, y, DOS attribute, text length, CP437 byte, and order). The focused runtime compatibility suite passed once. The matrix includes CW/CCW Boulder movement, Bomb-stat movement, adjacent and terminal blockers, a fully solid ring, and adjacent Boulders.

- Pinned direct Pascal output: [`CONV-TICK.EXPECTED`](../../pascal-compat/CONV-TICK.EXPECTED), 2,794 bytes, SHA-256 `46E8BD185CAFB56E22CEC7B79F7148E635BAF18AECAD364591F74B687E4B4EA0`.
- Current production WASM: 302,035 bytes, SHA-256 `65CD9D5F3AA350CCDCF5B6D5208A8AB4DDFE66BB5056461DD0F14EBB9D62B66C`.
- Reconstructed `ELEMENTS.PAS`: SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`.
- Production `zoo_elements.c`: SHA-256 `507F742C07739DB55C8A81AB4B151DD85BBBE828BD7CF16F62740E19F43E9AAC`.
- Production `zoo_game.c`: SHA-256 `C7015A92DE656529F82463128C7E611660578E9E308709E55F03279EB4AF5606`.
- Probe `CONVPRB.PAS`: SHA-256 `7E4E4CF9493A8DFB6B4CB85D62D5181883020CD8DE40CC0DDD4CE31B5E3074C8`.
- Comparator `compare-conveyor-tick.js`: SHA-256 `06A05F4C371EF598FE4950D04463B5D14A439375707E6563DCC5595D86CB33B7`.
- Test harness `oop_movement.c`: SHA-256 `127A1F4A928454DE0B258505F47777D11FC5E9A9E322F11967B7BAFBFD1D3212`.
- Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); NDK 27.2.12479018 / Clang 18.0.3; Node v22.19.0; Python 3.13.7; PowerShell 7.6.9.
- Tested source tree: local commit `21470581ec46c5d6da3c33de105354c0ff06a62a`, tree `e065a9aadb4404360163172e2173ddf6b39ed59a`, published with the same tree as [`843d9eb`](https://github.com/kerryhigh/zzt-port/commit/843d9eb50078c997c879b342434c36b182d40ba6).

## Verification boundary

Reproduction command:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -ConveyorTickOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

The Pascal and production gameplay code are unmodified. This verifies the two listed shared cell-write sites in their existing conveyor tick callers; it adds no integrated replay or clean-suite credit and closes no E2-08 acceptance case. No unexplained mismatch was observed.
