# E2-01 `BoardDrawBorder` routine mapping recheck

## Result

The current shared production routine `zoo_board_draw_border` is mapped to the reconstructed Pascal `BoardDrawBorder` routine. On 2026-12-11, the focused direct compiled-Pascal probe repeated its raw output byte-for-byte in two fresh DOSBox-X sessions. The production comparison matched all **680/680 ordered border writes** and **6,120/6,120 captured values**. The focused runtime compatibility suite passed (exit 0).

The probe calls the original `WorldCreate`, `BoardCreate`, and `BoardDrawBorder`. Its four controlled passes exercise the complete top, bottom, left, and right loops, including duplicate corner writes, the strict torch-distance boundary, darkness bypass, and color/monochrome attributes. It compares the shared `zoo_board_draw_border` and its actual `zoo_board_draw_tile` calls. This maps the routine for the captured scenarios; broader `BoardDrawTile` state branches remain covered by their separate inventory rows and tests.

## Evidence and source mapping

- Pascal declaration/body: `third_party/reconstruction-of-zzt/SRC/GAME.PAS:47,401`; the four border loops call `BoardDrawTile` at `GAME.PAS:406-412`.
- Shared implementation: `third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_border` (current line 457), which calls `zoo_board_draw_tile` for each edge cell.
- Direct probe: `tools/pascal-compat/BORDRPR.PAS`; output comparator: `tools/pascal-compat/compare-board-border-output.js`; verifier path: `tools/pascal-compat/verify.ps1 -BoardBorderOnly`.
- Production capture route: `tools/runtime-compat/oop_movement.c::run_board_border_capture_checks`, executed by `tools/runtime-compat/verify.ps1`.
- The untouched direct Pascal reference capture is [`2026-12-10-e2-08-board-draw-border-output.out`](2026-12-10-e2-08-board-draw-border-output.out), 23,105 bytes, Git blob `0fbcda474328cf37b38917624b57d9120521d18f`, SHA-256 `48407309e1ade6612082a906096d1bb85aca0a238da2f4b4e9afd47f25e9221a`. Both fresh 2026-12-11 captures have the same byte count and SHA-256.
- Reference `GAME.PAS` is unchanged at SHA-256 `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`. Production `zoo_game.c` SHA-256 is `5aca5421c6c3c703403aa8a2b37da5bfe5bd96493335d5a2168998859775b848`.

The Pascal intervention is limited to a controlled board/player/torch fixture and an output-only `VideoWriteText` callback that captures cell coordinates, text length, DOS attribute, CP437 glyph, and final tile element/color. No Pascal gameplay routine was modified. Production executes the actual shared border/tile routines through the runtime harness. The comparator checks source order and all 680 event tuples; no gameplay model substitutes for either implementation.

## Reproduction

From the repository root:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BoardBorderOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

The command exited 0. It compiled the reference engine and probe with Turbo Pascal 5.5, ran two fresh DOSBox-X sessions, ran the focused production runtime suite, then performed one direct Pascal/production comparison. Toolchain: TPC 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9. Generated production harness: ignored `build/runtime-compatibility/oop_movement.wasm`, 318,215 bytes, SHA-256 `4031c4976998595b2ecd20defa76dcca421f217cbcc022b006b2ca9afb49909a`.

The separate source-routine audit matched 326/326 Pascal declaration sites, with 184/223 records mapped or scoped and 39 still pending; all 10 routine-inventory audit unit tests passed. This is S-only inventory evidence, not an additional behavioral probe.

This updates one existing source-routine mapping only. It adds no acceptance ID, integrated replay fixture, clean-suite credit, or blocker closure. E2-01-AC001 and the E2-01 blocker remain open.
