# E2-04 PlayerTick Torch modulo-40 sidebar update

**Result:** direct compiled-Pascal and production comparison passed on both sides of the existing `ELEMENTS.PAS:1466` branch. E2-04-AC001 remains partial.

## Boundary routes

The probe uses a stable player state with two torches and no other active timers. It runs `ElementPlayerTick` with `TorchTicks=41` and `TorchTicks=42`. The routine decrements before evaluating the modulo predicate:

- 41 becomes 40, so `GameUpdateSidebar` runs.
- 42 becomes 41, so no sidebar update runs.

The Pascal callback captures whether the tick wrote sidebar output. Production captures whether its sidebar callback ran. Each route also compares player position, deltas, direction, timer, torch count, health, player tile, pause state, and queued sound state (15 fields per route; 30 per invocation).

- Direct compiled-Pascal sessions: **2/2 passed**, with byte-identical 229-byte captures.
- Production differential invocations: **2/2 passed**, **2/2 routes and 30/30 fields per run**.
- Focused runtime compatibility suites: **2/2 passed**, exit codes `0, 0`.
- Capture SHA-256: `CD477DFF5C5BDADA31F9F5814F66310B3218A6580CCBCC0AD8F2C14E6EE300FE`; [capture 1](2026-12-09-e2-04-player-torch-mod40-1.out), [capture 2](2026-12-09-e2-04-player-torch-mod40-2.out).
- [Machine-readable evidence](2026-12-09-e2-04-player-torch-mod40.json).

## Evidence boundary

The direct Pascal probe calls the unchanged `ElementDefs[E_PLAYER].TickProc(0)`. The only output intervention is a `VideoWriteText` callback that records whether sidebar writes occurred; deterministic world/player/timer state is set before each route. The production probe calls the shared PlayerTick and counts its existing sidebar callback. The mapping from the captured update to the source predicate is source-derived (S); the raw behavior is direct Pascal (D) and direct production comparison (DP).

This adds evidence only to frozen branch row `E2-04-BR-ELEMENTS-1466`; it creates no new acceptance ID or integrated fixture. The previously recorded integrated dark-room timer route remains evidence for I. E2-04-AC001 remains partial, and this work adds no clean-suite or blocker-closure credit.
