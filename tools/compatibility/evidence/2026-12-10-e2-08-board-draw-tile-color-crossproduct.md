# E2-08 `BoardDrawTile` full tile-color byte matrix

## Result

Direct compiled Turbo Pascal 5.5 and the shared production `zoo_board_draw_tile` implementation matched **13,841/13,841 cases** and **124,569/124,569 captured values**. The matrix contains all 54 `ElementDefs` slots (0 through 53, including default-initialized slot 46) crossed with every tile color byte from 0 through 255 (13,824 cases), then 17 monochrome, darkness, torch-boundary, and fringe-coordinate cases. Each row compares nine values: case ID, callback write count, string length, x, y, DOS color attribute, CP437 character byte, and the final tile element and color.

The two fresh Pascal sessions wrote byte-identical 449,500-byte captures. The retained first-session output is [`2026-12-10-e2-08-board-draw-tile-color-crossproduct.out`](2026-12-10-e2-08-board-draw-tile-color-crossproduct.out), SHA-256 `38FFEEBB14C8F31A3B369F6751D2CDE89184E527738097388AE8DACCF4CB4203`. The comparator matched the compiled Pascal capture and production result with zero unexplained differences.

This adds evidence to the existing frozen E2-08-AC002 requirement; it adds no acceptance ID and does not close AC002. It covers the `BoardDrawTile` leaf color/element matrix, not the complete gameplay caller/event matrix, normalized 80×25 cell transcript, or integrated replay corpus. It adds no E2-10 fixture or E2-11 clean-suite credit.

## Direct Pascal oracle

- Untouched reconstructed reference routines: `third_party/reconstruction-of-zzt/SRC/GAME.PAS::BoardDrawTile` (SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`) and `ELEMENTS.PAS` (SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`). Neither source file was changed.
- Probe: `tools/pascal-compat/TILEOUT.PAS` (SHA-256 `AC24BE97F17ED334E09E2407A6D9FC0688AD1ABADE728398AF9C806270F1A3E6`). It allocates the original `IoTmpBuf`, calls `WorldCreate`, uninstalls sound output, and installs an output-only `VideoWriteText` capture callback. Each test starts with `BoardCreate`, controlled stat positions and fields, a selected tile element/color, and explicit darkness, torch, tick, and monochrome inputs. The 13,824-case cross-product uses target `(10,10)` in a lit/color display with fixed player and stat positions. No reconstructed Pascal gameplay routine or expected result was modified.
- Two fresh DOSBox-X sessions ran the compiled `TILEOUT.EXE`; the sessions were byte-identical. No pointer value, host display output, sound hardware, or timing output is part of this comparison.

## Production differential

- The production harness is `tools/runtime-compat/oop_movement.c::run_board_tile_draw_capture_checks` (SHA-256 `393AC62E706FEA5AB4E8E68E05350A7B6AC271A7AD840465D24B8366294B99C4`). It invokes the real `zoo_board_draw_tile` function and captures the function's actual video callback and post-call tile state; it does not substitute a renderer model.
- Production gameplay implementation `third_party/libzoo/src/libzoo/zoo_game.c` remained byte-identical to the tested source (SHA-256 `C7015A92DE656529F82463128C7E611660578E9E308709E55F03279EB4AF5606`).
- Comparator `tools/pascal-compat/compare-board-tile-output.js` (SHA-256 `E5AD1760308973D0CD1A5A8583E9F101EF79B3C4BCDDBA3AA20DF2109F754D02`) checked all 124,569 fields and reports nearby rows on the first differing field.
- Captured production WASM: 309,697 bytes, SHA-256 `A193270F9D2334F410F91844DC9B345F8A2CFE2B1E4594FF005DFB967FD97E1E`.

## Verification

Command from the repository root:

```powershell
& '.\tools\pascal-compat\verify.ps1' `
  -BoardTileOnly `
  -PascalToolchain 'build\pascal-compat-run\Z' `
  -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

On 2026-12-10, the focused command exited 0. It compiled the probe using Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), repeated the output in two fresh DOSBox-X 2022.09.0 sessions (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`), ran the shared runtime compatibility suite (exit 0), and passed the 13,841-case D/DP comparison. Production capture was built using Android NDK 27.2.12479018 / Clang 18.0.3. Comparator runtime: Node.js v22.19.0; Python 3.13.7.

An earlier attempt in this work session stopped at the comparator's stale expected-row-count assertion before performing a Pascal/production differential. The probe had emitted the 13,841 rows correctly. The case IDs and expected count were corrected; the final run above passed, with no compatibility mismatch.
