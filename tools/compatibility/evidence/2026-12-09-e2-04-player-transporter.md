# E2-04 PlayerTick transporter delta continuation

**Result:** direct Turbo Pascal and production comparison passed for this route. The existing branch row `E2-04-BR-ELEMENTS-1393` is verified for transporter-consumed deltas. E2-04-AC001 and blocker E2-04 remain partial.

## Route and capture

The probe creates a player at `(10,10)`, a forward transporter at `(11,10)`, a reverse-facing transporter at `(12,10)`, and an empty exit at `(13,10)`, then runs the real `ElementPlayerTick` with input delta `(+1,0)`. `ElementTransporterTouch` transports the player to `(13,10)` and clears both movement deltas. The post-touch `ELEMENTS.PAS:1393` movement condition therefore sees `(0,0)` and does not perform another step.

Each capture compares 23 fields: player position, input deltas, player direction, stat count, element/color for columns 10–15, player under-tile element/color, and sound priority/buffer length.

- Direct compiled Pascal sessions: **2/2 passed**.
- Production differential invocations: **2/2 passed**, **23/23 fields each**.
- Focused runtime compatibility suites: **2/2 passed**, exit codes `0, 0`.
- The two raw 126-byte captures are identical (SHA-256 `0827BF270BD3B9A44C5ACA435C1F28C9088AE531E2D336FE3C9B58EFF982224D`): [capture 1](2026-12-09-e2-04-player-transporter-1.out), [capture 2](2026-12-09-e2-04-player-transporter-2.out).
- [Machine-readable evidence](2026-12-09-e2-04-player-transporter.json).

## Evidence boundary

The Pascal probe invokes `ElementDefs[E_PLAYER].TickProc(0)` unchanged. Its only output intervention is the no-op `VideoWriteText` callback; `WorldCreate` and `AddStat` establish the deterministic board. The production harness invokes the actual transporter touch callback and PlayerTick continuation. The branch-to-route mapping is source-derived (S); the captured behavior is direct Pascal (D) and direct production comparison (DP).

No new acceptance ID, E2-10 fixture credit, clean-suite credit, or blocker closure is claimed. This probe covers the route where transporter touch consumes movement deltas; other PlayerTick branches and integrated interactions remain outstanding.
