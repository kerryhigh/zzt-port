# E2-04 `ElementMove` branch differential

**Date:** 2026-12-09  
**Result:** passed focused compiled-Pascal/production comparison (**D+DP**, with **P** runtime and **S** route mapping); E2-04 remains partial.  
**Frozen source branch:** `E2-04-BR-ELEMENTS-0884`, `if statId >= 0 then begin` (`ELEMENTS.PAS:884`).

## Result

The new `ELMOVE.PAS` probe calls the original `ElementMove(11,10,12,10)` with two controlled board states:

| Route | Source setup | Expected source branch |
|---|---|---|
| `stat-present` | An Object tile at (11,10) has stat 1; player stat 0 is elsewhere. | `statId >= 0`: call `MoveStat`. |
| `tile-only` | A Boulder tile at (11,10) has no stat; `StatCount` is zero. | `statId < 0`: copy the tile, draw the destination, clear the old element, then draw the source. |

Two fresh Turbo Pascal 5.5/DOSBox-X sessions produced byte-identical `ELMOVE.OUT` captures. The production harness calls the actual shared `zoo_elements.c::zoo_element_move` body, including the real `zoo_game.c::zoo_stat_get`, `zoo_game.c::zoo_stat_move`, tile-copy, and `zoo_game.c::zoo_board_draw_tile` paths. The direct comparison matched **2/2 routes and 68/68 values**, including stat/tile state and ordered cell writes. The shared runtime compatibility suite also passed and now asserts both production branches. The source branch assignments are based on the explicit controlled setups and unmodified Pascal source; the reference predicate itself is not instrumented.

This verifies the two routine-local `ElementMove` branches only. It adds no frozen acceptance ID, no E2-10 integrated fixture, no clean-suite credit, and no blocker closure. Other caller paths and integrated gameplay remain covered by the existing partial E2-04 acceptance criteria.

## Reproduction

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -ElementMoveOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

The focused mode freshly compiles the reconstructed Pascal engine and probe, runs two independent direct-Pascal sessions, checks the pinned raw oracle bytes, runs `tools/runtime-compat/verify.ps1`, and compares against the shared production capture. Final focused command exit code: **0**. Runtime suite exit code: **0**.

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0; Android NDK 27.2.12479018 / bundled Clang for the shared WASM harness; Node v22.19.0.

## Pinned evidence

- Direct Pascal oracle: [`ELMOVE.OUT`](../../pascal-compat/oracle-outputs/ELMOVE.OUT), 214 bytes, SHA-256 `821e2629e156a1ee16ff397de3c41cfa8db41437fe63e9e12a1fb8b9ba74e28c`, Git blob `a5f4bd5faf1a603ba0ff4fcbe586538bc319eea1` (two CRLF rows preserved).
- Reconstructed `ELEMENTS.PAS` SHA-256: `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Production `zoo_elements.c` SHA-256: `09d754012504974ab46ca6349b94454ee3a8220d31c4b45a838b95c7268711e8`. Supporting `zoo_game.c` SHA-256: `7b72235ba2f1e87c793fc5a307827ec29d85ad48f4a89939a7bd46c781798cf9` (contains `zoo_stat_get`, `zoo_stat_move`, and `zoo_board_draw_tile`).
- Probe `ELMOVE.PAS` SHA-256: `52e25fe7ea468b05749fba54b55a804c1e7182567ed73df8416b82767495f86e`.
- Comparator `compare-element-move.js` SHA-256: `36e0dacec7c17773d624d86ab8825d55b3fb6e8c08b828116482e36550d4b975`.
- Production capture `oop_movement.wasm`: 288,917 bytes, SHA-256 `9e11ccdf1b7fa82f34add8c41b4f79ec155190804e4f7bbf5073f42a2d8804c0`.
- Implementation commit: local `7d146289943616febd262a7667c39f6e51bcb36b`, tree `2359cf188f8c8c406f71edb054e229119575d9c0`; published through the connected GitHub integration as [`4d1b6b169f2c8dd879e521a3ad9041c3ee9176e3`](https://github.com/kerryhigh/zzt-port/commit/4d1b6b169f2c8dd879e521a3ad9041c3ee9176e3), with matching tree and parent `e94b63221467583d800c2b33829e971a02934506`.

The routine-local branch row is now mapped; E2-04-AC001 and Engine 2.0 remain open.
