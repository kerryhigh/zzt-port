# E2-04 Ruffian tick branch differential

## Result

The reconstructed Turbo Pascal 5.5 `ElementRuffianTick` and the shared LibZoo production callback match **8/8 cases and 272/272 captured fields** (264 behavioral fields plus eight case identifiers). Evidence is **D+DP**. The focused runtime suite and Ruffian comparator exited 0.

The probe maps the Ruffian callback and its seven existing branch records in the frozen inventory. It does not close E2-04, add an E2-10 fixture, or establish compatibility with the shipped DOS executable.

## Direct cases

| Case | Setup and source path | Result |
|---|---|---|
| 1 `wake` | Seed 1; idle Ruffian; wake threshold passes and `P1 >= Random(9)` selects seek. | Step becomes right; random maxima/results, state and tile colors match. |
| 2 `move-retain` | Seed 85; aligned moving Ruffian; seek check passes, destination is Empty, final stop check is false. | Moves right and keeps its step; under-tile and source/destination tiles match. |
| 3 `move-stop` | Seed 454; `P1=0`; aligned seek comparison is false; destination is Empty and the inclusive stop threshold passes. | Moves right, then clears both step components; Random order and tile/color bytes match. |
| 4 `sleep` | Seed 0; idle Ruffian; `(P2+8) <= Random(17)` is false. | Remains idle; exactly one Random request matches. |
| 5 `wake-random` | Seed 925; wake threshold passes but `P1 >= Random(9)` is false. | Random direction selection follows the source call order and matches. |
| 6 `blocked` | Seed 0; moving Ruffian is aligned, seek check passes, and the destination is Solid. | Ruffian remains in place and clears its step; Solid remains unchanged. |
| 7 `player-attack` | Seed 0; Player is directly east of the moving Ruffian. | Player health becomes 5, damage color/message/timer and active-tick state match. |
| 8 `unaligned-move` | Seed 0; Player is at (20,15), Ruffian at (10,10) with a rightward step. | The alignment predicate is false, so the source skips `Random(9)`, moves, and makes only the later `Random(17)` request. |

Every case captures Random call count, requested maxima and returned values, player and Ruffian coordinates, step direction, under-tile, three affected tiles and colors, health, stat count, player color, message bytes, current stat tick, board time, and `Stats[1].P2`. Case 7 includes the message-timer stat left at `Stats[1]` after the attack path.

## Oracle and instrumentation

- Direct oracle: `tools/pascal-compat/RUFFPRB.PAS`, compiled and executed against the reconstructed Pascal engine using Turbo Pascal 5.5 under DOSBox-X.
- Production callback: `zoo_e_ruffian_tick` in `third_party/libzoo/src/libzoo/zoo_elements.c`, called through the production element table by `tools/runtime-compat/oop_movement.c`.
- Comparator: `tools/pascal-compat/compare-ruffian-tick.js`.
- The Pascal gameplay source was not modified. Probe-only interventions: allocate `IoTmpBuf` before `WorldCreate`; use a `QuietWrite` sink; create deterministic boards and player/creature stats; provide fixed seeds; set `TickSpeed=2` and `TickTimeDuration=4` to match the production callback fixture's initialized running-game clock; capture output to a text file. The production fixture supplies matching scripted Random returns and request maxima.
- An early attack-route difference in `Stats[1].P2` came from the Pascal fixture's uninitialized `TickTimeDuration`, while production explicitly used 4. Initializing the direct fixture to the same value made the route match; this was a probe setup correction, not an engine mismatch.
- The trace writer was split into smaller `Write` calls and flushes each row. This corrected a truncated probe output during early attempts and did not alter gameplay routines.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -RuffianTickOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Result: exit 0. The runner compiled the reconstructed engine and probe, ran the shared runtime compatibility suite, then compared the Pascal trace with production. Turbo Pascal 5.5 `TPC.EXE` SHA-256: `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X file version `2022.09.0`; Android NDK `27.2.12479018`, Clang `18.0.3`; Node `v22.19.0`; Python `3.13.7`.

## Artifacts and source identity

- `RUFFIAN.OUT`: 1,353 bytes; SHA-256 `D61731D5D5FAD1F5AAE9F9380C1C575E429B1D8CE6ECAECD78DA92D13177184F`.
- Production capture `build/runtime-compatibility/oop_movement.wasm`: 196,843 bytes; SHA-256 `59B768B03FA9F1319CF64DCD0DF49C5855D5059CE72ABF86B1B291E390A498D8`.
- Tested production/test source revision: local commit `4bd17a71d74dae48359bdee4d2d090fcad32c71c`, tree `c38999e45ed4e953ad4cf3c3bc081bad79458e49`.
- Reconstructed reference `ELEMENTS.PAS`: SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`.
- Reconstructed reference `GAME.PAS`: SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.
- Production callback source `zoo_elements.c`: SHA-256 `AE2F714BC522959CAC500CB792442EB266A736567FD3AB6E76A727358A73E9DA`.

The oracle is reconstructed Pascal, not an authentic shipped `ZZT.EXE`. This focused callback capture excludes logical sound queue comparison, lethal damage, integrated game-loop effects, and other Ruffian interactions; those remain within E2-04/E2-10.
