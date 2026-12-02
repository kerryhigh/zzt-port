# E2-06 MoveStat player redraw differential

**Evidence:** direct compiled Turbo Pascal 5.5 (**D**) and direct Pascal/production comparison (**DP**), supplemental to E2-06-AC001. AC001 remains partial.

## Result

The expanded `STATMOVE.PAS` probe runs the original `GAME.PAS::MoveStat` through six checkpoints: the existing three object-stat moves across empty and differently colored water tiles, plus three player-stat moves. The player cases exercise (1) adjacent movement on a dark board with an active torch, (2) non-adjacent movement from `(1,1)` to `(60,25)` on a dark board with an active torch, and (3) ordinary adjacent movement on a lit board without a torch.

The direct capture includes all 69 existing object-stat fields, each player case's stat/under-tile/source/destination state, and the ordered video writes emitted during the three player moves. It compares **777/777 fields**, including **164 ordered cell writes / 656 write fields**. The edge-to-edge case exercises the clipped `DrawPlayerSurroundings` path at all four board boundaries. Two fresh Pascal sessions produced byte-identical 2,148-byte captures. The focused production runtime suite exited 0.

The first attempts exposed two test-fixture mismatches, not engine differences: the production harness had not initialized the player draw phase to Pascal's glyph 2 or recreated `BoardCreate` borders. The final harness mirrors those original startup values; the final comparison has zero unexplained differences. No shared gameplay code or reconstructed Pascal gameplay source changed.

This verifies three player redraw paths and the tested object-stat route only. Other `MoveStat` callers and out-of-board coordinates, the broader allocation/free histories, remaining stat operations, and board cleanup remain open. There is no new acceptance ID, E2-10 fixture credit, clean-suite credit, or blocker closure.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\pascal-compat\verify.ps1 -StatMoveOnly -PascalToolchain 'build\pascal-compat-verification' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The command compiles the untouched Pascal engine, runs two fresh DOSBox-X sessions, runs the production runtime compatibility suite, and compares the direct captures. Exit code: **0**.

- Turbo Pascal 5.5 `TPC.EXE` SHA-256: `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- DOSBox-X 2022.09.0 executable SHA-256: `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Node.js v22.19.0; Python 3.13.7.
- Shared engine source checkpoint: local `68e90b40950445f1b64efc7f432e6eb6fbde4874`, tree `b2826557e6079a56f31aace2898a197011ff4691`.
- Probe/test checkpoint: local `826aa20d896785578c14bb76bac5ec3aee6086cf`, tree `c38d1308c72381bdf88cf9560a98673a58aee351`; published on [`zzt-port`](https://github.com/kerryhigh/zzt-port/commit/1413c022e5e80208229a4f81d4dea29791c6dbb0) with the exact same tree.
- Retained direct Pascal capture: `2026-12-02-e2-06-stat-move-player-redraw.out`, 2,148 bytes, DOS CRLF, SHA-256 `FD906E2080C6A98A5812F35E31E194676C30FDEF0AC6653DEF84DE620F80BCDA`.
- Generated production harness: `build/runtime-compatibility/oop_movement.wasm`, 254,091 bytes, SHA-256 `1D0D7C7958A089E7355A18DF5588BD787D3E6282402AE57B67EA8586E504709B`; generated artifact is not retained in the repository.
