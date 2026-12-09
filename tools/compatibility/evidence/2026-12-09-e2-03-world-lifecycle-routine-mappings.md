# E2-03 source routine map: world load, save, and unload

**Date:** 2026-12-09  
**Evidence:** direct compiled Pascal (**D**), direct Pascal/production comparison (**DP**), production regression (**P**), and source mapping (**S**)  
**Acceptance scope:** E2-03-AC001 and E2-03-AC004 remain partial; the 58-case frozen inventory is unchanged.

## Current-source load and unload recheck

The current source was rerun through `-BindWorldUnloadMultiOnly`. `BUNML.PAS` and `BUNMA.PAS` each ran in two fresh DOSBox-X sessions. Both pairs of Pascal outputs and generated worlds were byte-identical to each other and to their checked-in captures. The production comparison matched all 69/69 active-board fields and all 42/42 inactive-board fields. The complete shared runtime suite also exited 0.

| Route | Direct Pascal capture | Generated world | Production comparison |
|---|---|---|---:|
| Two-board active alias | `2026-12-02-e2-06-bind-world-unload-multi.out`, 186 bytes, SHA-256 `66759ebf1d8d8afc2e49e627105645d9a27c6d4b1aa0e6031ab40155306d5e75` | `2026-12-02-e2-06-bind-world-unload-multi.zzt`, 1,166 bytes, SHA-256 `ca0ba203ba8fe4c37d677e18947787de283afd08d28d23418394522f8388eb18` | 69/69 fields |
| Two-board inactive alias | `2026-12-02-e2-06-bind-world-unload-inactive.out`, 117 bytes, SHA-256 `773222f6fc0f141b3619917db843fa53a23ab5b793d21b3c695787e7ed4726e4` | `2026-12-02-e2-06-bind-world-unload-inactive.zzt`, 1,268 bytes, SHA-256 `6ea5f9ab42f4163ec002f5ee3746660c1438c18a725eba4967dd296a87f068aa` | 42/42 fields |

The routes exercise original Pascal `WorldLoad`, which calls `WorldUnload` before reading the replacement world, opening its current board, and then changing boards. They compare logical alias identity and selected live script bytes; they do not compare numeric host pointers or inspect freed script storage. This rerun is important because the current production world I/O implementation changed after the original 2026-12-02 captures to model DOS zero-length pointer aliases. No new acceptance case or unique route was added.

## Routine mappings

| Pascal routine | Shared production path | Evidence reused or refreshed | Remaining limit |
|---|---|---|---|
| `GAME.PAS::WorldUnload` (`682-690`) | `zoo_game_io.c::zoo_world_close`, which closes the active board and releases stored board buffers | Current-source BUNML/BUNMA direct captures and 69/69 + 42/42 differentials | Controlled active/inactive alias histories only; freed-memory contents and other allocation histories are not compared. |
| `GAME.PAS::WorldLoad` (`691-761`) | `zoo_game_io.c::zoo_world_load`, `zoo_io_world_read`, and `zoo_board_open` | Current-source BUNML/BUNMA reload routes; existing title/lifecycle and file-boundary captures remain linked from the frozen inventory | DOS file selection, progress output, `LoadedGameFileName`, high-score file handling, malformed-input matrices, and every caller transition are not established by these two routes. |
| `GAME.PAS::WorldSave` (`763-814`) | `zoo_game_io.c::zoo_world_save`, `zoo_io_world_write`, `zoo_board_close`, and `zoo_board_open` | Existing `EditorLoop` save-gate route executes original Pascal `WorldSave` and matches the complete 835-byte `.ZZT` file against shared LibZoo; existing direct `.SAV` route supplies separate filename/outcome evidence | Save failure/close ordering, all serialized boundaries, and all caller transitions remain incomplete. No Pascal or DP run was added for WorldSave in this checkpoint. |

All three are partial routine mappings, not acceptance closures. `WorldLoad` includes DOS file and high-score workflow outside the shared serializer API; the frontend must continue to supply file handles and prompts. `WorldSave` similarly leaves path selection and host file operations to its caller.

## Provenance and reproduction

- Tested local source revision: `6960e1005cbd14b49f8a98b1e46631eab4dcec5a`, tree `cd2fbc6e01de7d66b6a0c0023b85c3bdda1a7a41`.
- Published source mirror: `0485319e33ef0a95f653f817e78a419d88c6431b`, with the same tree; the connected GitHub integration verified the published branch and blobs.
- Untouched reconstructed `GAME.PAS` SHA-256: `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`.
- Current `zoo_game_io.c` SHA-256: `78d059e98a03ab98eb56509537d871a1aa8e534723603500fbaeb9f0e9680644`.
- Current function-body SHA-256: `zoo_world_close` `f11206d1ef5f85c332d5bc3fc6fc23499a8748f9e8b9c8c24bac4b13dde0a6c3`; `zoo_world_load` `02e62de557653fb1339dc7dd0cbb526e3b0be8822d1d98249dbe30c278f57946`; `zoo_world_save` `4b0882fa2bb2a5af9babe9ba4c8405e907e0df6dc871a56478b8e8632351cd34`.
- Current direct recheck: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`), DOSBox-X 2022.09.0, Node.js v22.19.0, Python 3.13.7. The shared runtime harness used Android NDK 27.2.12479018 Clang targeting `wasm32-unknown-unknown` through `tools/runtime-compat/verify.ps1`.
- Reused WorldSave comparison: current `zoo_world_save` body hash matches its tested source revision; see [the editor save-gate differential](2026-12-03-e2-09-editor-save-gate-worldsave.md), which compared 835/835 complete `.ZZT` bytes.

Oracle interventions were the existing controlled board/stat/script setup, fixed `RandSeed := 0`, a quiet `VideoWriteText` callback, and output capture. The Pascal gameplay routines were not replaced or changed. The exact current-source command exited 0:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindWorldUnloadMultiOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

This is source-to-production mapping and a current-source recheck of existing routes. It does not close E2-03, E2-06, or any frozen acceptance case.
