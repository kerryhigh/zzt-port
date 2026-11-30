# E2-04 Duplicator and Pusher callback branch matrix

Status: **focused direct compiled-Pascal/production differential passed; branch outcomes source-mapped**. E2-04 and E2-04-AC003 remain partial.

## Direct verification

The focused runner rebuilt the reconstructed Pascal engine units with Turbo Pascal 5.5, compiled and ran `PUSHDUP.PAS` in DOSBox-X, ran the production runtime compatibility suite, compared callback captures, and checked the direct output against `PUSHDUP-TICK.EXPECTED`.

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PusherDuplicatorTickOnly -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'`
- Result: exit 0; Pascal engine build 0; direct Pascal run 0; runtime compatibility suite 0; production differential 0; expected output pin matched.
- Cases and captured numeric fields: **12/12** and **732/732** (61 fields per case). Eight cases exercise `ElementDuplicatorTick` (488 fields); four exercise `ElementPusherTick` (244 fields).
- Duplicator routes: cooldown; Object stat copy; Boulder tile copy without a stat; stat-count boundary at `MAX_STAT - 1`; stat-add attempt at `MAX_STAT`; source Player stat index 0; blocked Solid target; and player-touch callback route.
- Pusher routes: recursive Pusher/Boulder chain into Empty; the same chain blocked by Solid; a successful chain whose predecessor mismatches `StepX`; and a successful chain whose predecessor has matching `StepX` but mismatching `StepY`.
- The StepY route specifically prevents a regression where the source predicate accidentally checks `StepX` but omits its `StepY` operand. The previous eleven output rows were byte-for-byte unchanged when this route was added.
- Snapshots include the two existing stat records and candidate new stat, tiles 9–14, and sound queue state/bytes. The probe does not capture ordered `VideoWriteText` events or internal Pascal branch booleans.

The Pascal probe invokes the reconstructed engine's actual tick callbacks. No reference gameplay semantics were changed. For the deferred player-touch continuation, the production harness compiles the real LibZoo `zoo_callstack.c` under the test-only `ZZT_TEST_CALLSTACK` gate, uses a controlled bump allocator, enables the real stack for that route, and calls the real `zoo_tick` to drain the deferred continuation. The wrapper and allocator control the test environment; they do not replace the game callback or alter its semantics.

## Source-mapped branch outcomes

`D+DP` denotes direct compiled-Pascal output and a production differential. `S` denotes fixture-to-predicate mapping derived from the documented Pascal source and controlled inputs. Branch predicates are not separately instrumented, so this table does not claim direct observation of Pascal boolean values.

| Frozen inventory ID | Source condition | True route(s) | False route(s) |
| --- | --- | --- | --- |
| `E2-04-BR-ELEMENTS-0968` | `P1 <= 4` | 1 | 2–8 |
| `E2-04-BR-ELEMENTS-0973` | tile behind the duplicator is `E_PLAYER` | 8 | 2–7 |
| `E2-04-BR-ELEMENTS-0977` | tile behind is not `E_EMPTY` | 7 | 2–6 |
| `E2-04-BR-ELEMENTS-0980` | tile behind is `E_EMPTY` | 2–6 | 7 |
| `E2-04-BR-ELEMENTS-0982` | `sourceStatId > 0` | 2, 4, 5 | 3, 6 |
| `E2-04-BR-ELEMENTS-0983` | `Board.StatCount < MAX_STAT + 24` | 2, 4, 5 | No valid-board false route; see note below |
| `E2-04-BR-ELEMENTS-0990` | `sourceStatId <> 0` in the `else if` | 3 | 6 |

The same probe maps all four frozen `ElementPusherTick` branch rows:

| Frozen inventory ID | Source condition | True route(s) | False route(s) |
| --- | --- | --- | --- |
| `E2-04-BR-ELEMENTS-1146` | target tile is not walkable | 1–4 | 1 (recursive rear-Pusher tick sees the vacated tile) |
| `E2-04-BR-ELEMENTS-1153` | target tile is walkable after the push attempt | 1, 3, 4 | 2 (the Boulder remains blocked by Solid) |
| `E2-04-BR-ELEMENTS-1157` | tile two steps behind is a Pusher | 1, 3, 4 | 1 (recursive rear-Pusher tick has no Pusher behind it) |
| `E2-04-BR-ELEMENTS-1159` | predecessor Pusher `StepX` and `StepY` both match this Pusher | 1 | 3 (StepX mismatch), 4 (StepX matches; StepY mismatch) |

Pusher route numbers refer to the four `pusher-tick` rows, separately from Duplicator route numbers. Route 1 also enters recursive rear-Pusher callbacks, which can take different predicate outcomes from the initiating callback. `D+DP` compares final callback state and sound; `S` maps each controlled route to source predicates. These captures do not expose internal Pascal branch booleans.

Route 1 is the Duplicator cooldown path and does not reach later Duplicator conditions. Route 8 takes the player-touch arm and does not reach the following empty-tile/stat-copy branches. Route 7 exercises the non-empty target and its blocked-push continuation. For the `sourceStatId` outcomes, case 3 has no source stat (`-1`) and case 6 resolves to the Player's stat index 0.

The false outcome of the `MAX_STAT + 24` guard was not forced using an invalid board. The reconstructed source defines `MAX_STAT` as 150, and `AddStat` enforces the production stat-count limit; the focused valid-board cases remain below 174. The true route is directly differential-tested, while the unreachable false route remains source-derived and is still outstanding for strict branch completion.

## Reproducibility and limits

- Reconstructed Pascal source: `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS`, SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Production callback source: `third_party/libzoo/src/libzoo/zoo_elements.c`, SHA-256 `4eefe794f77c28219ebe4090e39b2ba61173b514808351df88b465e5d3894747`; call-stack implementation: `third_party/libzoo/src/libzoo/zoo_callstack.c`, SHA-256 `b4b6bce17d8798e257d9ee002d19b1e0dcb61288d7650630a6404a639604873a`.
- Probe: `tools/pascal-compat/PUSHDUP.PAS`, SHA-256 `17b7d375d1490f364df1a23696c18a79266b6e5a172d55c0af0882c6cccd0eff`.
- Comparator: `tools/pascal-compat/compare-pusher-duplicator-tick.js`, SHA-256 `c83d8207b3ae21cdc5389b76e3c50bcc5858030712b95791f4624b68f2be9480`.
- Runtime harness and runner: `tools/runtime-compat/oop_movement.c`, SHA-256 `da62137748ff118c9ea2feea2569027301635be0d4efe905c180b60c75013607`; `tools/runtime-compat/verify.ps1`, SHA-256 `f679715577fc9f4ac83267d70870afd3b679e5256503f641f365d3b96eece6b8`.
- Pascal runner: `tools/pascal-compat/verify.ps1`, SHA-256 `becc208aaa366a429d0a26f51f35e0a65b51103562f2ba4147c3bd52b1e31eab`.
- Direct Pascal output and expected pin: 2,065 bytes, SHA-256 `ded01f42d93a1b654294af93ff1bbfab444f7f7f13156f368aa97fb63f87f3cc`; expected-file Git blob `34dcc9f3ecc6cf0e4c5e681b0e10b909d1e4af90`.
- Production WebAssembly capture: 220,899 bytes, SHA-256 `7bdb4c2b6e9c6d71c6375cf7ad2c55fe7a54d452b1f3d2692879ff3b301a8e87`.
- Toolchain: Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0 SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node `v22.19.0`; Python `3.13.7`; Android NDK `27.2.12479018` / Clang `18.0.3`.
- Tested local source commit/tree: `ff2ecef7663d84cee403f4d29b021734ef1ab6a0` / `4e64111ffea8955d254ccf5d062990dc911ec011`. Published mirror commit: `45848243232bb9daba6bf2a97f9ce8ae91d7c9a1`, with the same tree, verified through the connected GitHub integration.

This work adds no frozen acceptance IDs, integrated replay fixture credit, clean-suite credit, or blocker closure. Full callback and caller coverage, ordered display-write checks, integrated Duplicator/Pusher gameplay, the valid-board-unreachable guard outcome, and comparison with an authentic shipped `ZZT.EXE` remain outstanding under E2-04.
