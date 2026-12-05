# E2-04 DrawPlayerSurroundings phase-two Breakable differential

Result: **the explicit phase-two Breakable route matches compiled Pascal and the shared production engine: 1/1 route, 21/21 observable state fields, and 247/247 ordered playfield writes (988/988 event fields).** The focused production runtime suite exited 0 on both executions. This adds evidence to the frozen `E2-04-BR-ELEMENTS-1294` source branch; it adds no acceptance ID, integrated fixture, or blocker closure. E2-04-AC003 remains partial.

## Controlled route

`DRAWPH2.PAS` calls the reconstructed `DrawPlayerSurroundings(30, 12, 2)` with a Breakable at `(31,12)` and `RandSeed=7`. The Player is at `(30,12)` and the rest of the board is Solid. The route reaches the `else` arm at `ELEMENTS.PAS:1284` and the true `Element = E_BREAKABLE` branch at line 1294. The Breakable becomes Empty while retaining color `$44`; the route makes no RNG calls. The direct capture includes the final target state, neighboring tile, player/stat fields, logical sound state, and every ordered cell write.

`WorldCreate` and `SoundUninstall` establish the same controlled board and stop the physical DOS timer during capture. Player stat cycle and step fields are explicitly initialized in both implementations. No reconstructed Pascal gameplay source was modified. Production invokes the actual shared `zoo_draw_player_surroundings` routine.

## Comparison

| Measurement | Compiled Pascal | Shared engine | Result |
|---|---:|---:|---|
| `Random(7)` calls | 0 | 0 | match |
| Final RandSeed words | 7 / 0 | 7 / 0 | match |
| Target tile | Empty, color `$44` retained | same | match |
| Stat count / current stat tick | 0 / 0 | 0 / 0 | match |
| Logical sound state | priority -1, stopped, length 0 | same | match |
| Observable state fields | 21 | 21 | match |
| Ordered playfield writes | 247 / 988 fields | same | match |

The nine omitted output slots are the inactive sound queue cursor and eight bytes beyond its zero length. They are not observable for an empty queue and are not compared.

## Verification record

- Direct compiled-Pascal session: 1/1 passed; raw output repeated only within this session, with no cross-session repeatability claim.
- Direct Pascal/production comparison: 1/1 passed, no unexplained mismatches.
- Shared production runtime compatibility suite: 2/2 focused executions exited 0; the final recorded comparison was run after correcting its observable-field count.
- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -DrawSurroundingsPhaseTwoOnly -DosboxExecutable C:\DOSBox-X\dosbox-x.exe`.
- Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`), Node v22.19.0, Python 3.13.7. The proprietary compiler and emulator are external dependencies and are not included in this repository.
- Direct Pascal state output: 87 bytes, SHA-256 `88445D9BBBCD208237DADA1478BE449D270A753FB355A2408810D7FD6D76EEC4`.
- Direct Pascal cell output: 3,127 bytes, SHA-256 `D594A9E3618A4E74586FEEDAED742BAAEBBE292F7F9C46EB97D1AF8BFC9A60E2`.
- Production capture: `build/runtime-compatibility/oop_movement.wasm`, 281,855 bytes, SHA-256 `814E81B7BB8F996E83247F5DEC5B359C2FD8811FDD16ED7EBD3651875CB85D92`.
- Evidence classification: D/DP for the direct compiled-Pascal route and production differential; S for the branch-site/source mapping; P for the runtime suite.
- This is not the clean E2-11 suite, does not count toward E2-10's ten integrated fixtures, and does not close an E2-04 blocker.

Raw direct-Pascal captures: [`state output`](2026-12-05-e2-04-draw-phase2-breakable.out) and [`ordered cell writes`](2026-12-05-e2-04-draw-phase2-breakable-cells.out).
