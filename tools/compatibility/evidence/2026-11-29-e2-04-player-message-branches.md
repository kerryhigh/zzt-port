# E2-04 ElementPlayerTick message branches

**Status:** E2-04 remains partial. This evidence adds no acceptance ID, integrated replay credit, or blocker closure.

## Direct Pascal and production comparison

`PLAYERBR.PAS` calls the reconstructed Pascal `ElementPlayerTick` after controlled `WorldCreate` setup. It covers nine routes:

1. `MaxShots = 0`, first no-shooting message.
2. `MaxShots = 0`, message already suppressed.
3. Zero ammo, first out-of-ammo message.
4. Zero ammo, message already suppressed.
5. Torch requested in a lit room, first refusal message.
6. Torch requested in a lit room, refusal message already suppressed.
7. Torch requested in a dark room with no torches, first refusal message.
8. Torch requested in a dark room with no torches, message already suppressed.
9. Torch requested while a torch timer is already active.

The probe captures 82 numeric fields per route: player resources and timers, input and remembered direction, all four one-time message flags, stat count and the stat at (0,0), logical sound priority/length, tile (0,0), message length, and all 58 message bytes.

The production harness calls the shared engine's actual `zoo_e_player_tick` callback for the same nine initial states. The Torch routes provide both raw key `t` and `ZOO_ACTION_TORCH` to represent the Pascal key byte and the production logical action. The harness seeds the same board-edge sentinel at (0,0) used by the Pascal-created board. No engine gameplay code or Pascal reference semantics were modified. Pascal's `VideoWriteText` callback is replaced by a no-op and `SoundEnabled` is false; logical sound state remains in the capture.

The focused Turbo Pascal 5.5/DOSBox-X run passed: **9/9 routes and 738/738 captured fields matched**, the runtime compatibility suite exited 0, and the comparator exited 0. The normal clean manifest now compiles the probe, pins its expected Pascal output, and runs the production differential. That full clean manifest has not yet been rerun.

Command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PlayerBranchesOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The verified code checkpoint is local commit `83aca2a6ef94449be9f7fd53a48a2458108684ce`, tree `360bc9a9c507c94e5cdb34dc1677ef1c6ee5c4b1`. Its GitHub mirror is [c6decff](https://github.com/kerryhigh/zzt-port/commit/c6decffba45b13e6b490d5f7d44612e4375657f1).

| Artifact | Bytes | SHA-256 |
| --- | ---: | --- |
| `PLAYERBR.OUT` | 1,896 | `C7A94622EC84EBCA92914038B57B318DCDBCF6B8A37E1389814780D0C9DD5C66` |
| `oop_movement.wasm` production capture | 204,827 | `FFB46B78234DB576A7C4ACEC6196591F28C085BC64FB055F9781AF05934651C4` |
| `PLAYERBR.PAS` | 3,829 | `49FD4289BF963F696F33184D71741ACCF3B2D8B5895B297CAD079778E6F207F4` |
| `compare-player-branches.js` | 2,284 | `058C16F8AFAEE793F8212D9A457A5579776EAECD6340D1DFFB56383C35C6DE55` |
| `oop_movement.c` | 344,803 | `0059D84E78022FA6C307242FE0ED3612B7DA27D723A248D3324DDDE1833B5F14` |
| Unmodified `ELEMENTS.PAS` reference source | 61,379 | `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71` |

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), DOSBox-X file version 2022.09.0, Node v22.19.0, Python 3.13.7, and the configured NDK 27.2.12479018 / Clang 18.0.3 production build.

## Inventory update and limits

The frozen acceptance-case set remains 54 IDs. Six previously unclassified PlayerTick branch rows now have D/DP evidence: `E2-04-BR-ELEMENTS-1358`, `1359`, `1362`, `1363`, `1418`, and `1424`. The existing `1409` row now records both the active-torch skip and timer-expired routes. A separate inventory audit mapped the four board time-limit rows to the existing `TIMLIM.PAS` differential (16/16 checkpoints and 1,584/1,584 fields) documented in [E2-07-AC004 evidence](2026-11-28-e2-07-sound-timer-state.md); it adds no run or comparison count. Three of 40 PlayerTick branch rows remain unclassified, all sound-gated movement branches. Overall callback verification remains partial; exhaustive key dispatch, other callback interactions, and the integrated gameplay gate remain open.

Initial focused attempts exposed harness setup gaps (WASM exports, seeded torch count, board-edge sentinel, and logical Torch action). Those were corrected before the passing comparison; they were not counted as successful comparisons or production behavior defects.

Existing E2-10 F06/F07 evidence stays credited only under E2-10. This direct callback comparison does not claim end-to-end game-loop coverage or prove compatibility with the original shipped executable.
