# E2-06 `MoveStat`: inactive stat slots and tile-array fringe

**Evidence:** direct compiled Turbo Pascal 5.5 (**D**) and direct Pascal/production comparison (**DP**), supplemental to E2-06-AC001. AC001 remains partial.

## Source-defined behavior and production changes

`GAMEVARS.PAS` declares `TBoard.Stats[0..MAX_STAT+1]` (`0..151`) and `TBoard.Tiles[0..BOARD_WIDTH+1][0..BOARD_HEIGHT+1]` (`0..61`, `0..26`). Original `GAME.PAS::MoveStat` indexes the requested stat directly; `Board.StatCount` does not bound this routine. Original `BoardDrawTile` also reads the full declared tile array, and `VideoWriteText` receives byte coordinates after `x-1` and `y-1`.

The production implementation previously rejected `stat_id > StatCount`, skipped draws outside the visible `1..60 × 1..25` playfield, and passed signed negative callback coordinates. It now allows physical stat indices `0..151`, accesses valid tile fringe coordinates `0..61 × 0..26`, and converts text coordinates to Pascal byte values before invoking the shared video callback. Requests outside the declared arrays remain guarded rather than relying on C out-of-bounds behavior.

## Probe and differential

The original compiled `MoveStat` runs with `StatCount=1` on `statId=2` and `statId=151`. The three added scenes move the inactive stat from `(10,10)` to `(11,10)`, from `(10,10)` to `(0,10)`, and from `(60,25)` to `(61,26)`. These indices and coordinates are all inside the original Pascal arrays. The probe captures stat fields, affected tiles, callback counts, and ordered text-cell coordinates, attributes, and glyphs.

Two fresh DOSBox-X sessions produced byte-identical output. The direct Pascal/production comparison matched **881/881 fields** across the three existing object-move checkpoints, three player redraw routes, and these three inactive-slot scenes. The initial comparison exposed the `StatCount` guard; after correcting that, the fringe draw count exposed the visible-playfield-only bound; after extending to the declared array, the coordinate capture exposed `-1` versus Pascal byte value `255`. All three mismatches were corrected in the shared engine and the final differential has zero unexplained mismatches.

Direct Pascal instrumentation is limited to controlled `WorldCreate`/`BoardCreate` setup, an `IoTmpBuf` allocation, the `VideoWriteText` capture callback, and output capture. The probe calls original `MoveStat` and `BoardDrawTile`; no reconstructed Pascal gameplay routine was modified. Numeric pointer equality is not part of this test.

This evidence adds no acceptance ID and does not close E2-06, earn E2-10 fixture credit, or replace the clean suite. Coordinates beyond the declared Pascal arrays, the broader allocation/free histories, other `MoveStat` callers, and board cleanup routes remain open.

## Reproduction and toolchain

    powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -StatMoveOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'

The focused command exited **0**. It ran two direct Pascal sessions, the production runtime compatibility suite (exit **0**), and the D/DP comparison. The capture is [`2026-12-02-e2-06-stat-move-inactive-slots.out`](2026-12-02-e2-06-stat-move-inactive-slots.out): 2,417 bytes, one DOS-CRLF line, SHA-256 `BB7F731CB54CA484B644D0D4A8CC0470A2B7B1C264274574EC7FC81385D06CF2`; both sessions were byte-identical.

- Turbo Pascal 5.5 `TPC.EXE` SHA-256: `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- DOSBox-X 2022.09.0 SHA-256: `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Reconstructed `GAME.PAS` SHA-256: `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.
- Node.js v22.19.0; Python 3.13.7.
- Windows: `powershell -NoProfile -ExecutionPolicy Bypass -File windows/build.ps1 -BuildDirectory build/windows-e2-06-movestat`; Release x64 build passed and CTest passed **3/3**.
- Android: `.\gradlew.bat :app:assembleDebug :app:assembleDebugAndroidTest`; both tasks passed. No device/emulator smoke was run. The build emitted the existing SDK XML version warning.
- Tested local source commit `3417d70737018e0d73aaf7dc97789d20dbb95f38`, tree `14d0991febff29cf14d846af46c2d2c8edd24775`; published to the new `kerryhigh/zzt-port` repository at [`84780e5`](https://github.com/kerryhigh/zzt-port/commit/84780e50143048219c48242ef2e4af7bceac0f02), with the exact same tree.
- The latest full clean Engine 2.0 suite remains the 2026-11-29 run. This focused work is not clean-suite evidence.
