# E2-05 AC002: `#IF THEN` aliased cursor and state comparison

Date: 2026-12-04 (local; verification completed 2026-12-05 UTC)  
Status: supplemental direct-Pascal/production evidence; AC002 remains partial.  
Evidence class: D+DP.

## What was compared

The direct compiled-Pascal probe runs `#IF ENERGIZED THEN #CYCLE 7` with Energizer on and off. It passes `Board.Stats[1].DataPos` by reference to the original `OopExecute`, matching the cursor alias supplied by `ElementObjectTick`. The production harness passes `&stats[1].data_pos` to `zoo_oop_execute` for the same two outcomes.

Each row captures 27 fields: cycle, aliased `DataPos`, object position and parameters, script length, world counters and clock, current board, stat count, and the object, adjacent, and player tile element/color pairs. The true branch sets Cycle to 7; the false branch preserves Cycle 3. In both cases the original interpreter leaves the aliased `DataPos` at -1. All 54 fields matched in each of two focused runs. The second run matched the pinned direct-Pascal output byte for byte and ran the complete shared runtime compatibility suite successfully.

Pinned direct-Pascal output: [`2026-12-04-e2-05-oop-then-cursor-state.out`](2026-12-04-e2-05-oop-then-cursor-state.out), 136 bytes, SHA-256 `BBBE87BF2715FA1C53622BFE2406BB02358B402E8BAF894E10DE8332FF6CD591`.

## Reproduction and result

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopThenOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

Two independent invocations passed: each compiled and ran the direct Pascal probe, compared both true/false outcomes against production (54/54 fields), and passed `tools/runtime-compat/verify.ps1`. The second invocation also checked the pinned output hash and rows. Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node.js 22.19.0; Python 3.13.7. The compared production WASM SHA-256 was `9A294F5FB40537732DAB78A040B4F2D7E90ACC6EBE8D05A10FCBC36ACFB44EDC`.

Reference gameplay source was not modified. `OOP.PAS` SHA-256 is `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`; `ELEMENTS.PAS` SHA-256 is `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`. Instrumentation is limited to a deterministic two-case setup, silenced Pascal display writes, state capture, and the matching production test harness.

## Limits

This verifies the existing `#IF THEN` separator route and its real `DataPos` alias only. It adds no acceptance ID, integrated replay fixture, complete-suite or clean-suite credit, and no blocker closure. E2-05 AC002 still requires the wider per-command cursor/state matrix and its frozen parser, malformed-input, lock, recursion, termination, RNG/sound, and compound-interaction coverage.
