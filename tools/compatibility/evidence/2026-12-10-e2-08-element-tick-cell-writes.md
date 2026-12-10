# E2-08 element tick cell-write callbacks

Date: 2026-12-10  
Evidence: **D+DP**  
Result: the focused current-source Pascal/production comparisons passed. E2-08-AC002 remains partial and E2-08-AC005 remains pending.

## Current-source verification

Two existing focused probes were rerun after the shared production cell renderer changed. Each run rebuilt the reconstructed Pascal units, ran the compiled Pascal callback probe in DOSBox-X, ran the production runtime compatibility suite, compared Pascal output with the current LibZoo callback capture, and checked the pinned Pascal output.

| Probe | Routes and state output | Ordered cell writes | Result |
| --- | --- | --- | --- |
| `-ConveyorTickOnly` | 7/7 routes; 1,015/1,015 output fields | 53/53 writes; 265/265 write tuple fields | exit 0; pin and current production match |
| `-CentipedeTickOnly` | 11/11 routes; 440/440 callback state fields | 36/36 writes; 180/180 write tuple fields | exit 0; pin and current production match |

The conveyor matrix exercises the `ElementConveyorCWTick` call at `ELEMENTS.PAS:524` in routes 1 and 3-7, and the `ElementConveyorCCWTick` call at line 541 in route 2. The Centipede matrix exercises the `ElementCentipedeHeadTick` call at line 260 in the callback routes that redraw tiles. Each event captures x/y, DOS attribute, text length, CP437 byte, and order. The current production renderer's coordinate mapping and cell callback were included in both comparisons.

Each fresh Pascal output matched its existing pinned file byte-for-byte: `CONV-TICK.EXPECTED` is 2,794 bytes (SHA-256 `46e8bd185cafb56e22cec7b79f7148e635baf18aecad364591f74b687e4b4ea0`); `CENTIP-TICK.EXPECTED` is 2,219 bytes (SHA-256 `dc84f7bf77fcfbce2aef7c5f2365cf3adaf226a0b591bfa350f98f0a299a2ac9`). One fresh Pascal session was run for each probe; this does not claim a pair of fresh repeated sessions.

Reproduce:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -ConveyorTickOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -CentipedeTickOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

## Source, capture, and tool identities

| Item | SHA-256 |
| --- | --- |
| Clean reconstructed `ELEMENTS.PAS` | `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71` |
| Current production `zoo_elements.c` | `507f742c07739db55c8a81ab4b151dd85bbbe828bd7cf16f62740e19f43e9aac` |
| Current production `zoo_game.c` | `c7015a92de656529f82463128c7e611660578e9e308709e55f03279eb4af5606` |
| Current `oop_movement.c` capture harness | `a8cb8509069d607abdf57f86a954effbb84cb5035c870dbaeb8241e17f7a325f` |
| Current `oop_movement.wasm` (300,448 bytes) | `7ade0b43507984ceea5188c5153b5499ece5fe418914e0bdfc7d672ace264a88` |
| `CONVPRB.PAS` | `7e4e4cf9493a8dfb6b4cb85d62d5181883020cd8de40cc0ddd4ce31b5e3074c8` |
| `compare-conveyor-tick.js` | `06a05f4c371ef598fe4950d04463b5d14a439375707e6563dcc5595d86cb33b7` |
| `CENTIPR.PAS` | `82528a1333230ac9d10ef1996636e060f82b55b8504b8dd64b0fb2dafc5e2b8c` |
| `compare-centipede-tick.js` | `985d7f0a2fb4752f854ba22e24a6f54dd32f37afe8ef41cb20cdb96ecca05c34` |
| `verify.ps1` | `1861685b28f2b6a3f4e4d57e19f7e1cb595ee22ff4d06e1ce6f59e24d5885f9c` |
| Turbo Pascal 5.5 `TPC.EXE` | `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909` |
| DOSBox-X 2022.09.0 executable | `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6` |

The test checkout was local commit `f05ed2a8cd6e650aa63cf787c631500a00d44324`, tree `563d4a45a2a33b0f020ec67b6b15a81e10bb4542`, published through the GitHub integration as `754ceb62261445848bca07f25f52a33f5d9e6848` with the same tree. Turbo Pascal 5.5 and DOSBox-X 2022.09.0 are external dependencies; their binaries are not part of the repository.

This verifies these three callback cell-write sites only. It adds no acceptance IDs, no E2-10 fixture credit, no clean-suite credit, and no blocker closure. Other gameplay `BoardDrawTile` callers and broader cell/color cross-products remain open.
