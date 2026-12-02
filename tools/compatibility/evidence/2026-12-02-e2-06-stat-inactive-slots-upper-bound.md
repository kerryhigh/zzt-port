# E2-06 direct Pascal: RemoveStat upper declared boundary

**Result:** D/DP pass for this controlled upper-bound route. E2-06-AC001 remains partial; E2-06 remains open.

## Oracle behavior and setup

The reconstructed `GAME.PAS::RemoveStat` indexes the physical `Stats[0..151]` array without first restricting the index to `StatCount`. The existing `STATMOVE.PAS` probe now sets `StatCount=1`, initializes physical stat slot 151, places its object on declared fringe tile `(61,26)`, sets the current tick index and links, and calls the original Pascal `RemoveStat(151)`. The `VideoWriteText` callback captures the resulting redraw. The Pascal gameplay source was not modified. The test uses the existing `New(IoTmpBuf)` runtime initialization plus explicit `WorldCreate`/`BoardCreate` controlled state; it does not compare numeric host pointers.

The extended probe ran twice in fresh DOSBox-X sessions. Both output files were byte-identical. The exact DOS CRLF capture is [stat-inactive-slots-upper-bound.out](2026-12-02-e2-06-stat-inactive-slots-upper-bound.out), SHA-256 `e2ba623f60136ed9e00f0179bf61a9607253188ac2833c0f2895886fcea81040` (`2551 bytes).

## Production comparison

The direct comparator matched **935/935 fields across 11 scenes**, including **172/172 ordered cell-write events** (688/688 write fields). The cases include the existing MoveStat routes, `RemoveStat(2)`, and the new `RemoveStat(151)` call at `(61,26)`. The focused runtime compatibility suite passed (exit code 0). No unexplained mismatch remains in this differential.

This is test-only fixture expansion. The shared production behavior was already changed to use the declared physical array bounds in source commit `e64e948c5240385e017c378c7ce326b90ff8ae38` (tree `bb5602a07d31d4b58d5d514225a16ec1837fcc44`). The fixture extension is local commit `3deb20b995fd6d83aeb097ed336ab5a46448de97`, tree `f34b280547a8a5b1405babae58fd2b7ccb0fbb11`; the matching test checkpoint is published at [GitHub commit `ac4b7afd10d94eef8b18351c5a8ef7fa467d4b6f`](https://github.com/kerryhigh/zzt-port/commit/ac4b7afd10d94eef8b18351c5a8ef7fa467d4b6f).

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -StatMoveOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`), Node v22.19.0, Python 3.13.7. The untouched reconstructed source is pinned by `tools/compatibility/reference_source_hashes.sha256`; `GAME.PAS` SHA-256 is `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.

## Scope and remaining work

This supplemental trace does not add an acceptance ID or integrated replay fixture. It does not receive clean-suite or blocker-closure credit. It verifies two controlled inactive zero-length slots (IDs 2 and 151), not every `RemoveStat` allocation/free history, editor caller, board cleanup path, or `#BIND` alias condition required by E2-06. The frozen 54-case inventory remains 19 complete, 21 partial, and 14 pending; E2-06-AC001 and E2-06 remain partial/open.
