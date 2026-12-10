# E2-08 `GameDebugPrompt` ZAP cell-write differential

**Result:** the frozen `GAME.PAS:1401` callsite has direct D/DP evidence for the controlled `ZAP` command route. `E2-08-AC002` remains partial. This probe alone did not close AC005; the final `PopupPromptString` redraw callsite at `GAME.PAS:1070` was later verified in the [restore-cell differential](2026-12-10-e2-08-popup-prompt-cell-writes.md), completing AC005's frozen source inventory.

## Captured behavior

The probe calls the original `GameDebugPrompt` body with the deterministic input `ZAP`. Its capture callback records only playfield `VideoWriteText` calls, leaving the original damage, tile mutation, and draw routines in control. Two fresh Turbo Pascal 5.5/DOSBox-X sessions produced byte-identical output (106 raw bytes; SHA-256 `04C9E709A81BFBA1FC71AB4BF079A58958DC3FDD1320785D291AEAA4FCC85DBE`). The LF-normalized 105-byte output is pinned at [`DEBUGCE.OUT`](../../pascal-compat/oracle-outputs/DEBUGCE.OUT), SHA-256 `6818654E0215E505FAE72ACFE3C1675D4F7CDE872E3B9F96973D10B8B2781FA2`.

Production ran `zoo_game_debug_command` with the real shared `zoo_board_damage_tile` and `zoo_board_draw_tile` paths, using an ordered video callback. The comparison matched **8/8 cell events and 32/32 coordinate, attribute, and CP437 fields** with no overflow. The ordered writes are:

| Order | Screen x,y | Attribute | CP437 byte | Source effect |
|---:|---:|---:|---:|---|
| 1–2 | 29,10 | 15 | 32 | North neighbor: `BoardDamageTile`, then explicit `BoardDrawTile` |
| 3–4 | 29,12 | 15 | 32 | South neighbor: `BoardDamageTile`, then explicit `BoardDrawTile` |
| 5–6 | 28,11 | 15 | 32 | West neighbor: `BoardDamageTile`, then explicit `BoardDrawTile` |
| 7–8 | 30,11 | 15 | 32 | East neighbor: `BoardDamageTile`, then explicit `BoardDrawTile` |

Capturing both writes preserves the original draw order. The screen byte is decimal 32 (space); the attribute is `$0F`. Sidebar writes are filtered from this playfield-only route. The broader 80×25 cell-coordinate, text-window, and restored-cell matrix remains open under AC002.

## Reproduction

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -DebugPromptOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

The focused verifier compiles the untouched reconstructed units in a staging copy, injects only deterministic prompt input and output capture, requires two fresh Pascal sessions to repeat the pinned output, runs the shared runtime suite, and checks both the existing debug-command state comparator and `compare-game-debug-cells.js`. It does not award integrated-replay or clean E2-11 credit.

An early test-harness revision indexed four-neighbor setup arrays using the larger event-buffer capacity and trapped under WebAssembly bounds checks. The harness loop bound was corrected to four before the recorded passing runtime and direct differential runs; this was not a production or Pascal mismatch.

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); NDK 27.2.12479018 / Clang 18.0.3 for the production WASM harness; Node v22.19.0; Python 3.13.7; Windows PowerShell 5.1. No hardware sound or UI pixels are compared.
