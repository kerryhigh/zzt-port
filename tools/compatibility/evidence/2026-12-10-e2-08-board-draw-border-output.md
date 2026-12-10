# E2-08 `BoardDrawBorder` ordered caller events

## Result

The untouched compiled Pascal `BoardDrawBorder` and shared production `zoo_board_draw_border` matched all **680 ordered writes** across four controlled passes. The capture covers the four original call sites in `GAME.PAS:406-412`: top edge, bottom edge, left edge, and right edge. Each pass emits 170 writes. The source loops top/bottom cells in alternating order, then left/right cells in alternating order, so each corner is written twice.

Each event compares nine values: pass, event index, video coordinates, text length, DOS attribute, CP437 glyph byte, final tile element, and final tile color. All **6,120 values** matched with zero unexplained differences.

| Pass | Controlled behavior |
| ---: | --- |
| 0 | Dark board; torch distance squared exactly 50 at `(10,1)`, so the strict `< TORCH_DIST_SQR` test shades the boundary cell. |
| 1 | Dark board; same cell lies inside the torch radius and is drawn normally. |
| 2 | `ForceDarknessOff` draws through darkness with color text attributes. |
| 3 | `ForceDarknessOff` with monochrome text attributes. |

The border fixture also includes player, passage, torch, normal, and colored text tiles. The test exercises the actual `BoardDrawBorder` loops and the actual production `zoo_board_draw_border` call; it does not substitute a modeled border renderer. This verifies these four source call sites only. The remaining shared `BoardDrawTile` caller/branch matrix remains open, and E2-08-AC002/AC005 remain pending or partial as recorded by the frozen acceptance inventory.

## Oracle and controlled setup

- Reference `GAME.PAS` remains untouched at SHA-256 `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`.
- `tools/pascal-compat/BORDRPR.PAS` calls original `WorldCreate`, `BoardCreate`, and `BoardDrawBorder`. Its only output intervention is an output-only `VideoWriteText` callback that records each event and the tile's final element/color. Four fixture passes position the player at the strict torch boundary or inside it, then toggle `ForceDarknessOff` and `VideoMonochrome` as listed above. No Pascal gameplay routine is modified.
- Two fresh DOSBox-X runtime sessions produced byte-identical captures. Retained output: [`2026-12-10-e2-08-board-draw-border-output.out`](2026-12-10-e2-08-board-draw-border-output.out), 23,105 bytes, SHA-256 `48407309e1ade6612082a906096d1bb85aca0a238da2f4b4e9afd47f25e9221a`.
- `tools/runtime-compat/oop_movement.c::run_board_border_capture_checks` calls the shared `zoo_board_draw_border`, which in turn invokes the real `zoo_board_draw_tile` and video callback. `tools/pascal-compat/compare-board-border-output.js` checks all 680 event rows, source loop order, corner duplicates, selected source-derived darkness/text expectations, and all 6,120 Pascal/production values.

## Verification

Command, from the repository root:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -BoardBorderOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

On 2026-12-10, the command exited 0. It compiled the reconstructed units and probe with Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), repeated the direct output in two fresh DOSBox-X 2022.09.0 sessions, ran the production runtime compatibility suite successfully, and matched 680/680 D/DP event rows. DOSBox-X executable SHA-256: `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.

The production harness was built by the runtime verifier using Android NDK 27.2.12479018 / Clang 18.0.3. The comparator used Node.js v22.19.0. This result adds no acceptance case, integrated replay fixture, or E2-11 clean-suite credit.
