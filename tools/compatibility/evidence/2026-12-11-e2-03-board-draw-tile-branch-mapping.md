# E2-03 source-branch mapping for `BoardDrawTile`

Date: 2026-12-11  
Evidence class: D+DP+S. This reuses existing focused Pascal/production captures; it is source-inventory mapping evidence, not blocker-closure evidence.

## Frozen branch rows

This mapping attaches existing direct evidence to six previously unclassified branch rows: `E2-03-BR-GAME-0371` (`not Board.Info.IsDark`), `E2-03-BR-GAME-0378` (empty element), `E2-03-BR-GAME-0380` (`HasDrawProc`), `E2-03-BR-GAME-0383` (element/text threshold), `E2-03-BR-GAME-0387` (white text), and `E2-03-BR-GAME-0389` (monochrome text).

## Direct Pascal and production evidence

The current `tools/pascal-compat/verify.ps1 -BoardTileOnly` run compiles untouched `GAME.PAS`/`ELEMENTS.PAS`, executes the real `BoardDrawTile` routine in two fresh DOSBox-X sessions, and compares the first output against the production `zoo_board_draw_tile`. The full case set covers all 54 element IDs crossed with every byte color, every playable `(x,y)` coordinate for every element, and monochrome, darkness, torch, ForceDarknessOff, and array-fringe routes. Both fresh Pascal outputs repeated byte-identically. The D/DP comparison matched **94,841/94,841 cases** and **853,569/853,569 values**.

The direct Pascal capture is retained as [`TILEOUT.OUT`](../../pascal-compat/oracle-outputs/TILEOUT.OUT), 3,328,600 bytes, SHA-256 `32EE13151520FD6B73A3517F433B8A3FD393F7397B734643D0129D9E11F029E0`. `verify.ps1 -BoardTileOnly` now checks the fresh capture against this pin before invoking the production comparator.

After adding this pin check, the focused verifier was rerun on 2026-12-11 and exited 0. The pinned output, two fresh captures, and current production differential all matched; the shared runtime suite also passed. The verified `verify.ps1` SHA-256 is `a852FD907A720B57A72404AE556E686161114AC2D0C165B50FA4D21879C08616`.

For the ForceDarknessOff transition not present in the standard board-tile matrix, the existing `ELMODE.PAS` comparison directly calls `InitElementsEditor`, `InitElementsGame`, and `BoardDrawTile`. Its two D/DP comparisons matched 55/55 fields each, including dark-board game/editor/game transitions and a non-default stored Invisible tile color. The probe changes only the VideoWriteText output capture and controlled initial state; it does not instrument or alter gameplay semantics.

## Source-route interpretation

- Line 371 has both outcomes: lit board takes `not IsDark`; dark-board cases reach the false outcome, with visibility, torch, and editor ForceDarknessOff routes separately controlled.
- Line 378 has the Empty route and nonempty routes across the full element sweep.
- Line 380 has both draw-callback and no-draw-callback element definitions.
- Line 383 has element IDs below and at/above `E_TEXT_MIN`.
- Line 387 has `E_TEXT_WHITE` and other text colors.
- Line 389 has both monochrome attribute selection and color-mode selection for non-white text; the white-text route is handled by the preceding condition.

The boolean route assignments are S-class mappings from the unmodified Pascal source plus controlled fixtures. Captured characters, attributes, coordinates, and tile fields are D/DP evidence.

## Provenance and limits

The untouched Pascal units match their pinned hashes: `GAME.PAS` `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596` and `ELEMENTS.PAS` `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`. Production `zoo_game.c` is `55DD4C650FC531D9B29AA4E50C0392F8A6247E3B1567A0D862CEF21CCF510F21`; the focused production capture was `build/runtime-compatibility/oop_movement.wasm`, 314,988 bytes, SHA-256 `C02D3471B45ECE155868091660030A657F5D59E14964CC478794047EF564F7FE`.

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`), Node.js 22.19.0, Python 3.13.7, and PowerShell 7.6.9.

This maps only these six frozen source branch rows. It does not complete E2-03 or E2-08, replace the integrated game-loop/cell-event matrix, or add acceptance IDs, E2-10 fixtures, clean-suite credit, or blocker-closure credit.

Reproduce with:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe' `
  -BoardTileOnly
```
