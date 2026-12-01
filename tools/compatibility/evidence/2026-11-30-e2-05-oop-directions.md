# E2-05 OOP direction parser differential

## Result

The focused direct Pascal/production comparison passed on 2026-11-30: **28/28 `OopExecute` cases and 420/420 stable state fields matched**. The matrix exercises all 19 direction words already present in the frozen OOP token inventory: `N/NORTH`, `S/SOUTH`, `E/EAST`, `W/WEST`, `I/IDLE`, `FLOW`, `SEEK`, `RND`, `RNDNS`, `RNDNE`, `CW`, `CCW`, `RNDP`, and `OPP` (including nested turn/random modifiers).

The direct compiled-Pascal output is retained in [`2026-11-30-e2-05-oop-directions.out`](2026-11-30-e2-05-oop-directions.out): 1,040 bytes, SHA-256 `f872bff3b70ce969107300ca37a8e0f54ac971892b85f7be685fa315f1fb6bb4`. The focused runner checks all 28 rows and pins the entire output before running the comparator.

The captured fields are interpreter position, `DataPos`, `StepX/StepY`, object `Cycle/P2/X/Y`, both 16-bit halves of `RandSeed`, energizer ticks, player coordinates, and script length. `SEEK` includes both seeded random-axis outcomes and energizer reversal; `RND`, `RNDNS`, `RNDNE`, and `RNDP` include controlled seed variants. All cases execute through the real Pascal `OopExecute` routine using `#WALK` scripts.

## Reproduction and toolchain

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopDirectionsOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\path\to\dosbox-x.exe'
```

The command exited **0**. It freshly compiled the reconstructed Pascal engine and `OOPDIR.PAS` using Borland Turbo Pascal 5.5, rebuilt and passed the runtime compatibility suite, then compared the direct capture against `zoo_oop_execute` linked with the actual production `zoo_game.c` direction helpers. The production WASM artifact was 73,563 bytes, SHA-256 `e21b91336f80cad11af321f94e5ac81a807a018de49b13a58deddc14da4e6575`.

- Turbo Pascal `TPC.EXE`: SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`.
- DOSBox-X 2026.10.01 executable: SHA-256 `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`.
- Node.js: v22.19.0.
- Runtime harness compiler: Android NDK 27.2.12479018, Clang 18.0.3.
- Untouched reconstructed `OOP.PAS`: SHA-256 `d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`.

An initial comparison used the existing `oop_label.c` harness and disagreed on `SEEK`: that harness deliberately stubs `zoo_calc_direction_seek` for other isolated probes. The result was a harness-scope mismatch, not a production-engine differential. The final replay moved the matrix into the full production-source harness that compiles `zoo_game.c`, reran the direct Pascal probe, and matched all fields. The OOP/gameplay Pascal routines were not modified.

## Scope accounting

This evidence adds `D+DP` coverage to the 19 existing direction-token inventory rows and uses `S` to map their source branches to the 28 fixed cases. It adds no acceptance ID, closes no top-level acceptance criterion, and receives no integrated replay credit. E2-05 remains open; all command words, aliases, parser edges, and full command-state comparisons are not yet covered.
