# E2-10 F08 replay harness: restore the Pascal caller transition

## Finding

The fresh full Pascal run reached F08 and produced the expected `SAVEIN.PAS` captures. Its production differential stopped at the `restored SAV state` checkpoint: Pascal had board/player/stat count `2`, `(23,17)`, `2`, while the production harness had board/player/stat count `0`, `(1,5)`, `0`.

This was a replay-harness mismatch. `SAVEIN.PAS` assigns `ReturnBoardId := World.Info.CurrentBoard` after each successful `WorldLoad` and before calling `BoardChange`. The production harness had omitted that caller-owned assignment for both the SAV restore and the subsequent ZZT reload. The engine load routines were not changed, and the reconstructed Pascal source and fixture were left untouched.

## Correction and verification

`tools/runtime-compat/oop_movement.c` now copies the loaded `current_board` into `return_board_id` before each corresponding `zoo_board_change`, matching the source fixture's operation order.

The replay used Turbo Pascal 5.5 and DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`) for the direct fixture capture. The production verification used Node v22.19.0, Android NDK 27.2.12479018 / Clang 18.0.3, and Python 3.13.7.

The focused production runtime suite passed with `tools/runtime-compat/verify.ps1` (exit 0). The existing fresh-run Turbo Pascal 5.5 capture was then compared against the rebuilt production harness with `tools/pascal-compat/compare-integrated-gameplay.js` (exit 0):

- 17 checkpoints and 58,328 state fields matched.
- One logical sound event and 66 event fields matched.
- 6,006 ordered playfield changes and 24,024 event fields matched.
- Identical-value redraws remained separately classified: Pascal 834, production 835.
- The generated save matched 896 stable bytes; 684 undefined or pointer positions were classified, with none differing.
- The loaded-file round trip matched 1,562 preserved bytes; 24 process-pointer positions were classified.
- Pascal and production both loaded the SAV and ZZT world successfully.

This focused rerun does not earn a full clean-suite pass or new acceptance-case closure. The complete Pascal runner must be rerun from a fresh stage to verify F01–F10 and the remaining final gates together.
