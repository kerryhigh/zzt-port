# E2-08 `BoardDrawTile` leaf output

## Result

The untouched compiled Pascal `BoardDrawTile` and shared production `zoo_board_draw_tile` matched all 71 controlled outputs. Each capture compares the emitted write count, string length, coordinates, DOS attribute, CP437 glyph, and the tile's final element and color: 9 values per case, 639 values total.

| Cases | Coverage | Result |
| ---: | --- | --- |
| 54 | Every `ElementDefs` index from 0 through 53, including the default-initialized slot 46 | 54/54 matched |
| 7 | Colored text elements in monochrome mode | 7/7 matched |
| 8 | Darkness, the visible Player/Passage/Torch elements, lit torch interior, strict torch-radius boundary, no torch, and `ForceDarknessOff` | 8/8 matched |
| 2 | Valid outer tile coordinates `(0,0)` and `(61,26)`, including byte-coordinate wrap | 2/2 matched |

The broader caller/event matrix and cross-product of all element states and color values remain open. This evidence does not close E2-08-AC002 or E2-08-AC005 and adds no acceptance cases, integrated replay fixture, or clean-suite credit.

## Oracle and controlled setup

- Direct reference source is `third_party/reconstruction-of-zzt/SRC/GAME.PAS`, SHA-256 `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`; its `BoardDrawTile` implementation is unchanged. The referenced element definitions are also unmodified.
- `tools/pascal-compat/TILEOUT.PAS` assigns an output-only `VideoWriteText` callback, calls `WorldCreate`, and invokes the original `BoardDrawTile` routine for each case. `BoardCreate` establishes each fresh tile state. The player stat is placed away from ordinary target cells; the target object stat has cycle 1, making transporter drawing deterministic without changing the source routine.
- The direct capture is retained at [`2026-12-10-e2-08-board-draw-tile-output.out`](2026-12-10-e2-08-board-draw-tile-output.out): 2,215 bytes, 71 rows, SHA-256 `4aba12ec69bf1df9f5eda821cd73c3c2a90ca9fa84641786957fd56d4c222068`. Two fresh DOSBox-X runs produced byte-identical output.
- Production uses `tools/runtime-compat/oop_movement.c::run_board_tile_draw_capture_checks`, which calls the actual `zoo_board_draw_tile` implementation and captures its real video callback. It does not substitute a renderer model. `compare-board-tile-output.js` compares all 639 captured values and reports surrounding cases on a mismatch.
- The source-derived assertions additionally check fixed empty-cell output, darkness shade bytes, text foreground attributes in color/monochrome modes, and that draw callbacks emit the tile's post-callback color. In particular, Star's original color mutation is preserved.

## Verification

Command, from the repository root:

```powershell
& '.\tools\pascal-compat\verify.ps1' `
  -BoardTileOnly `
  -PascalToolchain 'build\pascal-compat-run\Z' `
  -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

On 2026-12-10, the command exited 0. It compiled the reconstructed Pascal units and probe with Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), repeated the direct output across two fresh DOSBox-X 2022.09.0 sessions, ran `tools/runtime-compat/verify.ps1` successfully, and matched 71/71 D/DP cases. DOSBox-X executable SHA-256: `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.

The production capture was built by the runtime verifier using Android NDK 27.2.12479018 / Clang 18.0.3. The comparator used Node.js v22.19.0. The run has evidence class **D+DP**; no source gameplay semantics or production engine behavior were changed.
