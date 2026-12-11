# E2-08 AC002 `BoardDrawTile` coordinate matrix

## Result

The compiled reconstructed Pascal probe and production `zoo_board_draw_tile` matched **94,841/94,841 cases** and **853,569/853,569 captured fields**, with zero unexplained differences. The combined run includes 13,824 element/color-byte cases (54 slots × 256 bytes), 81,000 element/coordinate cases (54 slots × 60 × 25 playable coordinates), and 17 monochrome, darkness, torch-boundary, and fringe cases. Every row compares the case ID, write count, text length, output coordinates, DOS attribute, CP437 byte, and final tile element/color.

Two fresh Turbo Pascal 5.5/DOSBox-X sessions produced byte-identical 3,328,600-byte captures, each with 94,841 rows. The retained raw capture is [`2026-12-10-e2-08-board-draw-tile-coordinate-crossproduct.out`](2026-12-10-e2-08-board-draw-tile-coordinate-crossproduct.out), SHA-256 `32EE13151520FD6B73A3517F433B8A3FD393F7397B734643D0129D9E11F029E0`.

This is additional D/DP evidence for the existing frozen E2-08-AC002 case; no acceptance ID was added and AC002 remains partial. It covers the `BoardDrawTile` leaf across all playable positions and all element slots, plus the separate full color-byte matrix. It does not test every color byte at every coordinate, the complete gameplay caller/event inventory, text-window behavior, or the integrated replay corpus. It earns no E2-10 fixture, E2-11 clean-suite, or blocker-closure credit.

## Direct Pascal oracle

- The probe calls the untouched `GAME.PAS::BoardDrawTile` and `ELEMENTS.PAS::ElementLineDraw`. `GAME.PAS` SHA-256 is `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; `ELEMENTS.PAS` SHA-256 is `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`. Neither reference file nor its gameplay semantics was modified.
- `TILEOUT.PAS` initializes each case through original `BoardCreate`, installs an output-only `VideoWriteText` capture, then supplies deterministic element, color, position, player/stat, darkness, and tick inputs. Coordinate cases cover `(1..60, 1..25)` for every element ID 0 through 53; color cases use `(10,10)` and every byte 0 through 255. No screen, sound hardware, allocator address, or elapsed-time output is compared.
- The two direct sessions exited 0 and repeated the complete raw output exactly. The first-divergence comparator reports surrounding rows and compares all nine values per case.

## Production differential

- The harness invokes the real `zoo_board_draw_tile` and captures its actual video callback and post-call tile state. The production implementation `zoo_game.c` remained unchanged (SHA-256 `C7015A92DE656529F82463128C7E611660578E9E308709E55F03279EB4AF5606`).
- For parity with Pascal `BoardCreate`, the C test harness restores the outer board-edge tiles, interior normal border, initial center player tile, and player-stat cycle before applying each target. The first coordinate comparison exposed this missing test setup at case 60,324 (Line element ID 31, Pascal glyph 188 vs. production glyph 249). After matching `BoardCreate` in the harness, the full repeated direct run passed; no engine or oracle fix was made for this harness-only diagnostic.
- Comparator result: 94,841 cases and 853,569 fields matched; unexplained differences: **0**. Captured production WASM: 310,127 bytes, SHA-256 `957653435F86A4BC12F2EA4478D843CEA06B5345615938162C59AB0C2F204845`.

## Verification

Command from the repository root:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -BoardTileOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

The command exited 0 on 2026-12-10. It compiled with Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), ran two fresh DOSBox-X 2022.09.0 sessions (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`), built the production harness with Android NDK 27.2.12479018 / Clang 18.0.3, ran the shared runtime compatibility suite (exit 0), and passed the D/DP comparison. Comparator runtime was Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9.

The tested source checkpoint is local commit `ec99f02dbe973ebd89905046edbf5c853597c787`, tree `7159158a19780b708995bc6ee4605b3a25bc484e`; the connected @GitHub integration published the same tree as commit [`7025667385181484c1bcf6ffa93b85f79d4bf6a7`](https://github.com/kerryhigh/zzt-port/commit/7025667385181484c1bcf6ffa93b85f79d4bf6a7), parented on `bc1ef3f73e35fecdef5410493750e98a4defbfcd`. The focused run and its later evidence-record commit are not E2-11 clean-suite evidence.
