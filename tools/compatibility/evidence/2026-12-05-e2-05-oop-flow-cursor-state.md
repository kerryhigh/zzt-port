# E2-05 AC002: OOP flow-control aliased cursor and state comparison

Date: 2026-12-05 UTC  
Status: supplemental direct-Pascal/production evidence; AC002 remains partial.  
Evidence class: D+DP, with separate production-only runtime regressions (P).

## What was compared

The existing eleven-case `OOPFLOW.PAS` probe now passes `Board.Stats[1].DataPos` by reference to the reconstructed `OopExecute`, matching the cursor alias used by the production OOP harness. The cases cover two IDLE calls, END, ENDGAME, LOCK/UNLOCK across two calls, RESTART, blocked/open GO, and blocked/open TRY. The Pascal rows are compared against the actual `zoo_oop_execute` implementation with the same object `data_pos` field passed by reference.

Each case captures 27 fields: cycle and aliased cursor; object position, parameters, step, script length, and under-tile; world counters and board clock; current board and stat count; and element/color for the object and adjacent tiles. Both focused runs matched all 11 rows and 297 state fields per run. The second run matched the pinned direct-Pascal output byte for byte. The complete shared runtime compatibility suite passed on both runs.

Pinned direct-Pascal output: [`2026-12-05-e2-05-oop-flow-cursor-state.out`](2026-12-05-e2-05-oop-flow-cursor-state.out), 735 bytes, SHA-256 `981E5577FF00D0B77CE5A6F6545C8A2C62037629BFCEAA48DA5BAFE5E2A2E1F5`.

## Reproduction and result

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopFlowOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

Two independent invocations passed: D 2/2 direct compiled-Pascal sessions; DP 2/2 production comparisons, each covering 11/11 cases and 297/297 fields; and P 2/2 complete shared runtime-suite runs. The second run also checked the pinned output hash and rows. Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node.js 22.19.0; Python 3.13.7. The production comparison used `oop_label.wasm` SHA-256 `EEF1E847C3540422A367341B00D18AF2DC8E6A089EF51CB5F62332B617280A5A`.

Reference gameplay source was not modified. `OOP.PAS` SHA-256 is `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`; `ELEMENTS.PAS` SHA-256 is `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`. Instrumentation controls only deterministic fixture setup and display output and captures selected state. Production uses its real `zoo_oop_execute` implementation. No expected Pascal values or reference gameplay semantics were changed.

## Limits

This expands only the existing flow-control probe and adds no acceptance ID. It does not cover complete board state, cell-write traces, sound/RNG state, all OOP commands, or compound parser interactions. It does not exercise the integrated game loop and earns no E2-10 fixture or clean-suite credit. AC002 remains partial; E2-05 remains open.
