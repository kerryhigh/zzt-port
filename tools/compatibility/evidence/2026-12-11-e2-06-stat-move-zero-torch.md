# E2-06: dark-board `MoveStat` with zero torch ticks

**Evidence:** direct compiled Pascal (**D**), direct Pascal/production differential (**DP**), and the production runtime regression suite (**P**). Supplemental to E2-06-AC001; AC001 remains partial.

## Result

The existing `STATMOVE.PAS` capture now includes a fourth player route. It moves the player from `(30,13)` to `(31,13)` on a dark board with `TorchTicks=0`. The neighboring active-torch route uses the same board and movement with `TorchTicks=200`; the earlier lit-board control retains `IsDark=false` and zero torch ticks.

This isolates the false side of the source guard at `GAME.PAS:1037`: dark mode alone does not enter the torch-fringe redraw loop when the torch has expired. The ordinary destination and source `BoardDrawTile` calls at `GAME.PAS:1034-1035` still run. The zero-torch case produces two ordered writes: `(30,12, $1F, 2)` for the player and `(29,12, $07, $B0)` for the obscured old tile. The lit-board control's second write is `(29,12, $0F, $20)` (space), while the active-torch route additionally emits its fringe writes.

Two fresh Turbo Pascal 5.5 / DOSBox-X sessions produced identical **2,757-byte** `STATMOVE.OUT` captures (SHA-256 `3CB9654050509B3581D5555EF0BE04625E519E3C245A2A3D0847270988D15B42`). The current production comparison matched all **1,015/1,015 fields** across 14 movement/removal scenarios and all **178/178 ordered cell writes**. The new player route contributes 25 fields: 17 state/count fields and two four-field writes. There are zero unexplained Pascal/production differences. The shared runtime compatibility suite and frozen source-inventory audit passed; the acceptance inventory remains at 58 cases.

Two initial comparator invocations exposed stale test-harness case-count markers (first in the Pascal capture, then in the production capture). Both markers were corrected. These were harness-only diagnostics; no gameplay source was patched and no gameplay discrepancy was found. The final focused verifier exited 0.

This supplemental route adds no acceptance ID, E2-10 fixture credit, clean-suite credit, or blocker-closure credit. It does not replace the E2-11 fresh-staging verification gate.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -StatMoveOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

Exit code: **0**. The verifier compiled the reconstructed Pascal engine and probe, repeated the direct Pascal program in two fresh DOSBox-X sessions, ran the production runtime suite, and compared the complete capture against the production `zoo_stat_move` harness.

- Turbo Pascal 5.5; `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- DOSBox-X 2022.09.0; `dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9.
- Production harness: ignored `build/runtime-compatibility/oop_movement.wasm`, 315,019 bytes, SHA-256 `E87035A5C15CA98E6196DFE68C69358089AF069FB8F1D6C60A69A51D98CC5F50`.
- Reconstructed Pascal `GAME.PAS` SHA-256: `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.
- Shared production `zoo_game.c` SHA-256: `55DD4C650FC531D9B29AA4E50C0392F8A6247E3B1567A0D862CEF21CCF510F21`.
- Local test/harness checkpoint: `be0c44b0181068ebb397fc917569436a57112cd0`, tree `2fbf67ef5f93e19278214be7f96e9cc2ca177904`; published to [`kerryhigh/zzt-port`](https://github.com/kerryhigh/zzt-port/commit/d44159ff33418cc43ff27ede00dbe37b4e089c73) with the exact same tree. The shared engine implementation itself was not changed by this checkpoint.
- Raw Pascal capture: [`2026-12-11-e2-06-stat-move-zero-torch.out`](2026-12-11-e2-06-stat-move-zero-torch.out), 2,757 bytes; Git blob `898d612457d82a7a89efcc7b340bad7afade576f`.

`STATMOVE.PAS` controls board/player/tile state and torch ticks, invokes the original `MoveStat`, and captures the output-only `VideoWriteText` callback. Production invokes the real shared `zoo_stat_move` and captures its tile writes. No game loop, clock, RNG, allocator history, numeric pointer equality, renderer, or hardware output was substituted.
