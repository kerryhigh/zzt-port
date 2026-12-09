# E2-03 / E2-06 current source mapping: BoardPrepareTileForPlacement

## Result

The focused current-checkout Pascal/production comparison matched **67/67 fields across five calls** to `GAME.PAS::BoardPrepareTileForPlacement`. Two fresh Pascal captures were byte-identical to each other and to the pinned oracle. The production runtime compatibility suite passed. This supports a partial shared-path mapping; E2-03-AC001 and E2-06-AC001/AC003/AC004 remain partial, with no integrated-fixture, clean-suite, or blocker-closure credit.

The five calls cover refusal to modify the player stat while still redrawing, object-stat removal and link/tick adjustment, solid clearing, preserving placeable Water, and removing a zero-length script alias while retaining the surviving positive-length script through a later `AddStat` allocation.

## Current-source verification

Command:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BoardPrepareOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

Exit code: **0**. The runner compiled the reconstructed engine and `STATPREP.PAS`, executed two fresh direct Pascal captures, checked the captures byte-for-byte for repeatability, ran the production runtime suite, and compared the selected state against the current production harness.

| Evidence | Result |
|---|---:|
| Turbo Pascal/DOSBox-X sessions | 4/4 passed (engine compile, probe compile, two capture runs) |
| Fresh direct Pascal captures | 2/2 identical |
| Pascal-to-production differential invocations | 1/1 passed |
| `BoardPrepareTileForPlacement` calls | 5/5 matched |
| Captured fields | 67/67 matched |
| Production runtime suite | 1/1 passed |
| Unexplained mismatches | 0 |

Each fresh output was 172 bytes, SHA-256 `e935d947480ad58213310d679dc696b14c7b65fbf23d6c0d673440341171a8a0`. Both outputs were byte-identical to the retained [`2026-12-02-e2-06-board-prepare-alias.out`](2026-12-02-e2-06-board-prepare-alias.out), so no duplicate oracle artifact was added. The production `oop_movement.wasm` capture was 288,917 bytes, SHA-256 `9e11ccdf1b7fa82f34add8c41b4f79ec155190804e4f7bbf5073f42a2d8804c0`.

## Mapping and remaining limits

| Pascal routine | Shared production path | Verified portion |
|---|---|---|
| `BoardPrepareTileForPlacement` (`GAME.PAS:986`) | `zoo_game.c::zoo_board_prepare_tile_for_placement` | Five controlled player/object/solid/water/zero-length-alias calls |

The zero-length alias route compares logical alias relationships and bytes, not numeric host pointer values. This evidence does not cover all board-cleanup contexts, allocator histories, target elements, board-edge inputs, stat ordering states, allocation failures, or the full editor workflow. `AddStat`, `RemoveStat`, and `MoveStat` remain separate routines with their own finite acceptance coverage; the shared E2-06 histories are still partial.

## Oracle controls and provenance

The reference `GAME.PAS` gameplay implementation is compiled unchanged. The probe uses deterministic scenario setup, allocates the original `IoTmpBuf`, and replaces only `VideoWriteText` with a counter so redraw behavior is observable without screen output. Its original `New`, `AddStat`, alias setup, and target routine calls remain active. No Pascal gameplay routine or expected oracle output was modified.

Reference `GAME.PAS` SHA-256: `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`. Current `zoo_game.c` SHA-256: `7b72235ba2f1e87c793fc5a307827ec29d85ad48f4a89939a7bd46c781798cf9`.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Node.js 22.19.0; Python 3.13.7; Android NDK 27.2.12479018 / Clang 18.0.3. Proprietary toolchain binaries are external and are not included in the repository.

The tested local source revision was `7010f0c29d600408640a35ace62b616a190138fe`, tree `a979aac07ab6f4e9a6bf3bf2fee21d0bd1ce6976`. Its production-source checkpoint is publicly available at [`5997b8e0af260e2b54ccbe3882da90df34e0b8bb`](https://github.com/kerryhigh/zzt-port/commit/5997b8e0af260e2b54ccbe3882da90df34e0b8bb), with the same tree. This mapping record follows that checkpoint.
