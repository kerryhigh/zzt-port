# E2-03 current-source mapping: transition drawing routines

**Date:** 2026-12-11  
**Evidence class:** D + DP + S  
**Acceptance status:** E2-03-AC001 and linked E2-08-AC002/AC005 remain partial; no acceptance case was closed.

## Mapping and current-tree rerun

The frozen `GAME.PAS` routines map as follows:

| Pascal routine | Shared LibZoo implementation | Captured path |
| --- | --- | --- |
| `TransitionDrawToFill` | `zoo_board_draw_fill_transition` | `#219` fill using colors `$44` and `$05` |
| `TransitionDrawToBoard` | `zoo_board_draw_transition`, `zoo_board_draw_border`, `zoo_board_draw_tile` | transition-order writes, borders, and board tiles |
| `TransitionDrawBoardChange` | composed fill then board draw calls | selected fill and board-change capture sequence |

The current-tree `TransitionCellsOnly` verifier passed: **2/2** ordered route groups, **4,670/4,670** ordered writes, and **18,680/18,680** coordinate/attribute/glyph fields matched direct compiled Pascal. Two fresh Turbo Pascal 5.5/DOSBox-X sessions repeated byte-identically. The shared runtime compatibility suite passed with exit code 0. The current capture is 166,688 bytes, SHA-256 `53a87c7cdac129fa38f9751ca7124330ea25c6dc3b7ebd0fa191c1af9518b5ae`; it matches the committed raw oracle capture at [`2026-12-10-e2-08-transition-cell-events.out`](2026-12-10-e2-08-transition-cell-events.out).

Command:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TransitionCellsOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

## Source and scope limits

The current `zoo_board_draw_transition` and `zoo_board_draw_fill_transition` function bodies match their bodies at the prior evidence revision `64c7a756033f6bfa73bbff5afb35f84bd715bdd3` (SHA-256 `3e4f261d0c3bf0502f13bce4f6991d672dede3e76f2202180ab019dcff2e803c` and `b721dabae5173f1e3fbc07e79110b029c55f337f50e8cf31e28c8f81465e3287`). `zoo_board_draw_border` is also unchanged. `zoo_board_draw_tile` gained an editor-only Invisible branch after that revision; the current-tree rerun uses a normal game-mode board and contains no Invisible tile, so this specific path is not exercised by the transition matrix. It remains open for an editor-transition probe.

The Pascal probe leaves gameplay routines untouched, uses a capture-only `VideoWriteText`, creates a controlled board, and supplies a deterministic permutation. It verifies cell output, not transition-table RNG generation or the broader board change/restore call graph. The shared source and test were built at revision `41244d7c0866f525361835bc7b4ba18b7d0a0159` (tree `4e2f7a7bc267262c99b0f656fe88f6a9901e41b8`).

This mapping adds no acceptance case and gives no E2-10 integrated replay or E2-11 clean-suite credit. The ten-fixture integrated corpus remains separately tracked. Machine evidence records hashes, counts, toolchain, fixture paths, and current-source differences.
## Published checkpoint

This evidence, inventory, and generated progress report were published to [`kerryhigh/zzt-port`](https://github.com/kerryhigh/zzt-port) on `main` in commit [`172f9dbc7b9a9f46d0c8b952a6a394ea60662c9a`](https://github.com/kerryhigh/zzt-port/commit/172f9dbc7b9a9f46d0c8b952a6a394ea60662c9a) (tree `3c21cf489f4846df41533422597eaed578dce15e`). The connected GitHub integration confirmed the branch ref, commit parent `192ed9d9f95bc2bdc84c24bbed43c61141e4b055`, and remote file blob hashes.
