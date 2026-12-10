# E2-08 paused Player fallback redraw cell writes

**Result:** The paused blink-off redraw and both paused-movement fallback tile writes match direct compiled Pascal in the shared production renderer. Two independent Pascal captures were byte-identical; the current production comparison matched all **7 ordered cell writes / 28 cell fields**, with no capture overflow. This verifies the existing subordinate rows `E2-08-DRAW-GAME-1530`, `E2-08-DRAW-GAME-1551`, and `E2-08-DRAW-GAME-1556`. E2-08-AC002 remains partial and AC005 remains pending. This adds no top-level acceptance case, integrated replay fixture, clean-suite credit, or blocker closure.

## Capture

The pinned [PAUSECE.OUT oracle](2026-12-10-e2-08-paused-player-cell-events.out) is 82 bytes with SHA-256 `C57499DD87D81D2A9751D5B41DFA4E1F81461F406340387A74467DFD37079579`. It was generated twice from fresh DOSBox-X sessions and matched byte-for-byte. Event fields are `(screen x, screen y, DOS attribute, CP437 byte)`:

| # | x | y | attribute | CP437 | Source path |
|---:|---:|---:|---:|---:|---|
| 1 | 9 | 9 | `$0F` | `$20` | Paused blink-off fallback at `GAME.PAS:1530` |
| 2 | 9 | 9 | `$0F` | `$20` | Resume fallback old-cell draw at `GAME.PAS:1551` |
| 3 | 10 | 9 | `$1F` | `$02` | Resume fallback new Player draw at `GAME.PAS:1556` |
| 4 | 9 | 9 | `$0F` | `$20` | Old-position surroundings redraw |
| 5 | 10 | 9 | `$1F` | `$02` | New-position surroundings redraw |
| 6 | 9 | 9 | `$0F` | `$20` | Old-position surroundings redraw |
| 7 | 10 | 9 | `$1F` | `$02` | New-position surroundings redraw |

The direct probe executes the real `GamePlayLoop`, `GameDrawSidebar`, `BoardDrawTile`, and `DrawPlayerSurroundings` paths from the preserved reconstructed Pascal source. Its callback replaces only `VideoWriteText` output with an ordered virtual-cell capture. The staging verifier applies its documented capture and controlled-stop hooks to a disposable source copy; the game source hash remains `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596` (recorded in `reference_source_hashes.sha256`). It seeds the otherwise uninitialized pause blink to false, queues the original right-arrow key `'6'`, creates a controlled board where the stat's current cell is Empty and the destination is Empty, disables wall-clock timing, and stops after the expected new Player cell write. No gameplay routine or expected Pascal output was changed.

The production side reuses `run_player_tick_capture_checks()` and two calls to the actual `zoo_tick`, including the real `zoo_board_draw_tile`, player-surroundings redraw, and video callback. It sets the same paused/missing-Player fixture, input, and blink state, then checks that the stat and Player tile move to `(11,10)`, the prior tile is restored, and the game unpauses. The differential compares all four captured cell fields in order.

## Reproduction

```powershell
.\tools\pascal-compat\verify.ps1 `
  -PausePlayerCellOnly `
  -PascalToolchain 'build\pascal-compat-run\Z' `
  -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

This focused command compiled the staged reconstructed engine and probe with Turbo Pascal 5.5, ran two separate DOSBox-X sessions, checked both captures against each other and the pinned oracle, ran `tools/runtime-compat/verify.ps1`, and invoked `compare-player-tick.js` in `pause-cell-only` mode. The direct comparison reported 7/7 ordered cell writes. The host runtime compatibility suite passed. The compiler was Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X was 2022.09.0 (SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`).

This focused result does not verify every paused state, other movement destinations, modal timing, physical video output, or the full E2-10 replay corpus. It is scoped to these three existing `GameDrawSidebar` `BoardDrawTile` call sites and the surrounding redraws reached by this controlled rightward resume path.
