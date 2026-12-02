# E2-06 `RemoveStat`: allocated inactive stat slot

**Evidence:** direct compiled Turbo Pascal 5.5 (**D**) and direct Pascal/production comparison (**DP**), supplemental to E2-06-AC001. AC001 remains partial.

## Source-defined behavior and production change

`GAMEVARS.PAS` declares `TBoard.Stats[0..MAX_STAT+1]`, or `Stats[0..151]`. Original `GAME.PAS::RemoveStat` indexes `Board.Stats[statId]` directly and has no `StatCount` guard. For a valid physical slot above the active count, it still processes the record: it may decrement `CurrentStatTicked`, restores and redraws `Under`, adjusts follower and leader links among active stats, shifts slots from `statId+1` through `StatCount` when that range is nonempty, and decrements `StatCount`.

LibZoo previously returned when `stat_id > state->board.stat_count`, suppressing all of those source-defined operations. The shared engine now bounds `RemoveStat` by the declared physical array (`0..ZOO_MAX_STAT+1`) while continuing to guard indices outside that array.

## Probe and differential

The existing `STATMOVE.PAS` direct fixture now also creates a controlled board with `StatCount=1`, sets the active slot's follower and leader to 3 and 2, initializes physical slot 2 at `(10,10)` with a zero-length data record and an empty `Under` tile, sets `CurrentStatTicked=4`, and calls original `RemoveStat(2)`. Zero `DataLen` avoids allocator effects in this case. It captures the resulting count, tick index, links, stale slot fields, restored tile and ordered draw writes. All accessed indices are inside the Pascal arrays.

To isolate the production guard, the legacy guard was rebuilt once against the same direct Pascal captures. It first diverged at zero-based field 885 (`inactive RemoveStat 1 stat count`): Pascal produced 0 and legacy production produced 1. The legacy output had 905 fields versus 909 Pascal fields because the early return also skipped tick/link changes and redraw. With the physical-array guard restored, the combined direct comparison matched **909/909 fields** across ten scenes: three object moves, three player redraw routes, three inactive-slot `MoveStat` cases and one inactive-slot `RemoveStat` case. All **171 ordered cell writes** matched. Two fresh direct Pascal sessions produced byte-identical captures, and the production runtime compatibility suite exited 0.

Instrumentation is limited to controlled `WorldCreate`/`BoardCreate` setup, explicit stat/tile fields, the `VideoWriteText` capture callback and output capture. Original Pascal `MoveStat`, `RemoveStat` and `BoardDrawTile` execute unchanged. This direct routine probe is not an integrated gameplay fixture.

## Reproduction and toolchain

    powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -StatMoveOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'

The final focused command exited **0**. Its raw capture is [`2026-12-02-e2-06-stat-inactive-slots.out`](2026-12-02-e2-06-stat-inactive-slots.out): 2,486 bytes, one DOS-CRLF line, SHA-256 `DF20EBCF2717A699E5518B5EEE2E16E3187E15C32E7883D07165E77E98AFA1A9`; the two direct Pascal sessions were byte-identical.

- Turbo Pascal 5.5 `TPC.EXE` SHA-256: `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- DOSBox-X 2022.09.0 SHA-256: `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Reconstructed `GAME.PAS` SHA-256: `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.
- Node.js v22.19.0; Python 3.13.7.
- Windows: `powershell -NoProfile -ExecutionPolicy Bypass -File windows/build.ps1 -BuildDirectory build/windows-e2-06-movestat`; Release x64 build and CTest passed **3/3**.
- Android: `.\gradlew.bat :app:assembleDebug :app:assembleDebugAndroidTest`; both tasks passed. Device/emulator smoke remains unrun.
- Tested local source commit `e64e948c5240385e017c378c7ce326b90ff8ae38`, tree `bb5602a07d31d4b58d5d514225a16ec1837fcc44`; published to the new `kerryhigh/zzt-port` repository at [`1f93022`](https://github.com/kerryhigh/zzt-port/commit/1f93022bd088ec0c1b3903daaf21f1642a5d8aa8), with the exact same tree.
- The latest full clean Engine 2.0 suite remains the 2026-11-29 run. This focused work earns no clean-suite or E2-10 fixture credit and does not close E2-06.
