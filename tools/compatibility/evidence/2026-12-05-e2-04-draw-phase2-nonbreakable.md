# DrawPlayerSurroundings phase-two non-Breakable route

This is supplemental direct compiled-Pascal and production differential evidence for `E2-04-AC003` and source branch `E2-04-BR-ELEMENTS-1294`. It records the false outcome of the existing `if Element = E_BREAKABLE then` condition when `DrawPlayerSurroundings(30,12,2)` inspects a Solid at `(31,12)`. It adds no acceptance ID, integrated replay credit, or blocker-closure credit.

## Result

- Direct Turbo Pascal 5.5 sessions: 2/2 passed; both runs reproduced the pinned Pascal and cell outputs byte-for-byte.
- Direct Pascal/production differentials: 2/2 passed; 21/21 observable state fields matched in each. Nine inactive sound cursor/byte fields were excluded because sound was inactive.
- Random calls: 0.
- Ordered `VideoWriteText` cell events: 247/247 matched (988/988 event fields).
- Focused shared runtime compatibility suite: 2/2 executions exited 0.
- Unexplained mismatches: 0.
- The target was initialized as `E_SOLID` with color `$44`; the probe enters phase 2 and exercises the conditional's false outcome. The comparison confirms the Pascal and shared production traces agree for this setup.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -DrawSurroundingsPhaseTwoNonBreakableOnly -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

The probe setup fixes the board, player, target tile, seed, tick state, and sound state. Its `VideoWriteText` hook records ordered cell writes and its output routines capture state; the reconstructed `ELEMENTS.PAS` gameplay implementation was not changed. Production uses `third_party/libzoo/src/libzoo/zoo_elements.c::zoo_draw_player_surroundings`, driven by `tools/runtime-compat/oop_movement.c::run_draw_phase2_nonbreakable_check`.

The reconstructed reference source `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS` has SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; the probe `DRAWPH2F.PAS` has SHA-256 `410E0DB046FCD5434228D304196B2EB055C77A8B371A49D6906A19340C9E5404`. The first focused run used local checkpoint `5a2d40a4c684d07ceebd4c0d96fc9cf6e2f3475d`; the repeated run used the comparator's corrected failure label, committed as `0291525bce8ea613eb07c361745912f632bad98f`. That code tree is `e587cc8164593e7f67af9955e915947a987df392` and is published on `main` as [GitHub commit `575456d9e208b9d2c4cf2e7c27e650cf3c21476a`](https://github.com/kerryhigh/zzt-port/commit/575456d9e208b9d2c4cf2e7c27e650cf3c21476a), mapped from local parent `5a2d40a4c684d07ceebd4c0d96fc9cf6e2f3475d` to remote parent `c548bc098a9d71479ed0cd314b1b214f52af13f3`.

## Pinned direct-Pascal output

The files are raw DOS output bytes and are protected from line-ending conversion by `.gitattributes`.

| Output | Bytes | SHA-256 |
|---|---:|---|
| `2026-12-05-e2-04-draw-phase2-nonbreakable.out` | 88 | `61AD8360A8C6D6439A75855476987902EBF85855A3A4362C60D4BBCB3D9043F7` |
| `2026-12-05-e2-04-draw-phase2-nonbreakable-cells.out` | 3,128 | `B0D09693D0967085DA8B4761B5EE4E1233D5E5A24FFA9C51E043706FEF4FDC01` |

## Evidence limits

This verifies one fixed phase-two false-branch route. Other phase values, coordinates and bounds, neighboring-cell contents, broader callback interactions, integrated game-loop callers, and comparison against an authentic shipped `ZZT.EXE` remain unverified. `E2-04-AC003` and E2-04 remain partial.

Toolchain: Borland Turbo Pascal 5.5 (proprietary, not redistributed); DOSBox-X file version 2022.09.0; Node.js v22.19.0; Python 3.13.7. Oracle instrumentation and interventions are confined to deterministic setup and output capture in the probe; no reference gameplay semantics were changed.
