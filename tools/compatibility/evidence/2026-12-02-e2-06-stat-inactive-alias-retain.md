# E2-06 direct Pascal: inactive stat alias retention

**Result:** D/DP pass for one controlled one-byte inactive-slot alias/free matrix. E2-06-AC001 through AC004 remain partial; E2-06 remains open.

## Oracle behavior and setup

The existing `STATMOVE.PAS` fixture now calls original `GAME.PAS::RemoveStat(151)` at `StatCount=1`, with the slot's object on declared tile fringe `(61,26)` and a one-byte script containing `Q`. It exercises two independent setups:

| Route | Active alias before removal | Result of `RemoveStat(151)` | Next one-byte `AddStat` |
|---|---|---|---|
| Unaliased | None | Releases the script block | Reuses the block and copies `R` (82) |
| Shared | Active stat 1 points to the same block | Retains the shared byte `Q` (81) | Gets a distinct block and copies `R` (82) |

Both runs also capture the stat count/tick state, restored fringe tile, replacement tile, and ordered `VideoWriteText` calls. The Pascal fixture uses only fresh `New(IoTmpBuf)` startup, `WorldCreate`/`BoardCreate`, explicit state, one `GetMem` allocation, and output/video capture. Original Pascal gameplay procedures were not instrumented or edited. Pointer reuse is tested by equality relations only; numeric host addresses are not recorded.

Two fresh Turbo Pascal 5.5/DOSBox-X outputs were byte-identical. The exact DOS CRLF capture is [stat-inactive-alias-retain.out](2026-12-02-e2-06-stat-inactive-alias-retain.out), SHA-256 `911e6663e978bca4ab23dfad3271cfba3ce9e39798273297f7e2deccd952afca` (`2692 bytes).

## Production comparison

The direct Pascal/production comparison matched **990/990 fields across thirteen scenarios**, including **176/176 ordered cell-write events** (704/704 event fields). Both release routes and redraws matched; the focused runtime compatibility suite exited 0. No unexplained mismatch remains in this differential. No production engine change was needed for the test extension.

- Engine source revision: `e64e948c5240385e017c378c7ce326b90ff8ae38` (tree `bb5602a07d31d4b58d5d514225a16ec1837fcc44`).
- Probe/harness commit: `92eeb757d9a628a61b465aa435b1103f1c290600` (tree `39df91b956457b8da21a1691d5a0588d5cd2dd57`), published as [GitHub commit `3c62efd34648682b1073efe93dbfb8aea2ac3e40`](https://github.com/kerryhigh/zzt-port/commit/3c62efd34648682b1073efe93dbfb8aea2ac3e40).
- Original reconstructed `GAME.PAS` SHA-256: `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; reference sources remain pinned by `tools/compatibility/reference_source_hashes.sha256`.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -StatMoveOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`), Node v22.19.0, Python 3.13.7.

## Scope and remaining work

This adds supplemental evidence to frozen cases E2-06-AC001 through AC004; it adds no acceptance ID. It receives no E2-10 fixture, clean-suite, or blocker-closure credit. It verifies only stat 151, one-byte allocations, one active alias layout, and immediate same-size reuse under controlled repeatable startup conditions. Other allocation sizes, alias counts, free orders, text-window boundaries, board cleanup, and the remainder of E2-06 remain open. The frozen inventory remains 54 cases: 19 complete, 21 partial, and 14 pending.
