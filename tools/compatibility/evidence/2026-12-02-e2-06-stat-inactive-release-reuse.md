# E2-06 direct Pascal: inactive stat release and immediate reuse

**Result:** D/DP pass for one controlled inactive-slot release/reuse route. E2-06-AC001 through AC004 remain partial; E2-06 remains open.

## Oracle behavior and setup

The probe initializes `StatCount=1` and a non-empty script allocation in physical slot 151, whose object occupies declared fringe tile `(61,26)`. It invokes original `GAME.PAS::RemoveStat(151)`. The call releases the one-byte `Data` allocation even though the stat lies above `StatCount`, restores the saved under-tile, draws the fringe tile, and reduces the count to zero. The probe then calls original `AddStat` for a one-byte replacement script `R`. It records whether the new stat's `Data` pointer equals the old physical slot's still-retained pointer, the copied byte, stat fields, tile values, and ordered redraw callbacks. It compares pointer reuse as a relation and records no numeric pointer value.

Two fresh Turbo Pascal 5.5/DOSBox-X sessions produced byte-identical captures. The exact DOS CRLF output is [stat-inactive-release-reuse.out](2026-12-02-e2-06-stat-inactive-release-reuse.out), SHA-256 `1beef30ee6a475c550700e8ff8bbcf6509ffd897238bb1c9fcba9ce1f6b4adb9` (`2620 bytes).

## Production comparison

The shared production heap performed the same sequence: `zoo_stat_remove` releases the inactive slot's one-byte logical allocation, and the following `zoo_stat_add` reuses the block. The replacement byte was `R` (82); the stale stat pointer and replacement pointer had the same logical address within the controlled production instance. Tile restoration and draw order also matched.

The combined direct Pascal/production comparison matched **962/962 fields across twelve scenarios**, including **174/174 ordered cell-write events** (696/696 event fields). The focused runtime compatibility suite passed with exit code 0. No unexplained mismatch remains in this differential. The production implementation did not change for this test-only extension.

- Engine source revision: `e64e948c5240385e017c378c7ce326b90ff8ae38` (tree `bb5602a07d31d4b58d5d514225a16ec1837fcc44`).
- Probe/harness commit: `33496509b0b0bdfe77f448fc692379e7cc68f810` (tree `b6b2bc57aff5c25c51a7eaa39196ff46b155fdfd`), published as [GitHub commit `3c4c231dca0876cec8758ce3eca943eaa8b57b99`](https://github.com/kerryhigh/zzt-port/commit/3c4c231dca0876cec8758ce3eca943eaa8b57b99).
- Original reconstructed `GAME.PAS` SHA-256: `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; reference sources remain pinned by `tools/compatibility/reference_source_hashes.sha256`.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -StatMoveOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`), Node v22.19.0, Python 3.13.7. Direct Pascal setup uses `New(IoTmpBuf)`, `WorldCreate`/`BoardCreate`, explicit stat and tile state, `GetMem` for one byte, and `VideoWriteText`/text output capture. No Pascal gameplay routine was instrumented or changed.

## Scope and remaining work

This adds supplemental evidence to frozen cases E2-06-AC001 through AC004; it adds no acceptance ID. It receives no E2-10 fixture, clean-suite, or blocker-closure credit. It verifies one inactive slot ID, one-byte allocation, one release, and one immediate same-size reuse under repeatable startup conditions. Other allocation sizes and free orders, alias layouts, text-window boundaries, board cleanup, and the remainder of E2-06 remain open. The frozen inventory remains 54 cases: 19 complete, 21 partial, and 14 pending.
