# E2-09 `EditorEditBoardInfo` row-3 and row-8 toggle differential

## Result

The original nested Pascal `EditorEditBoardInfo` routine and the shared LibZoo board-info API agree on the observable dark-board, editor-dirty, and re-enter-when-zapped fields: **3/3**. The injected selection tape enters row 3 and row 8, then escapes; it also confirms the `Board Information` title and exactly three key events. Two fresh DOSBox-X sessions repeat the same 10-byte direct-Pascal output. This covers the two simple toggle branches only. E2-09-AC002 remains partial; there is no acceptance-case completion, E2-10 fixture credit, or blocker closure.

## Direct compiled-Pascal probe

- Reference: `third_party/reconstruction-of-zzt/SRC/EDITOR.PAS`, SHA-256 `12907752e967bf49d64a3436ed8e6f9054aaa1c5c97a54d0d4b1d37f4d4c16d1`.
- Probe: `tools/pascal-compat/EDBINFO.PAS`, SHA-256 `319C30B31B45661BF11D11C67F031420E5A52564537DDBC2C859AB6FE7148A6C`.
- Pinned output: `tools/pascal-compat/oracle-outputs/EDBINFO.OUT`, 10 bytes, SHA-256 `162ED4916FC56B9BFA588B0496697D785259FEC81CF4432D4F3204A7CBA447ED`; row is `1 1 3 0 1` (dark, dirty, three injected keys, correct title, re-enter).
- `EDBINFO.PAS` calls the original `EditorLoop`. The staging script supplies Enter on text-window row 3, Enter on row 8, then Escape. These are the original dark-board and re-enter-when-zapped toggles.
- The staging copy adds only deterministic `TextWindowSelect` input delivery and captures the local `wasModified` value after the original routine returns. `EditorEditBoardInfo` and its board mutation logic are compiled from the untouched reconstructed Pascal source. The first expanded run timed out at the 30-second session limit with DOSBox-X set to 3,000 cycles; it produced no output and is not counted. The probe now uses `cycles=max` for fast deterministic completion; two fresh sessions passed with byte-identical output. The TP 5.5 compiler and DOSBox-X binaries stay outside the repository.

## Production differential

- Shared implementation: `third_party/libzoo/src/libzoo/zoo_editor.c::zoo_editor_update_board_info`, called through the platform-independent editor API. The Android JNI and Java calls use that same shared implementation.
- Comparator: `tools/pascal-compat/compare-editor-board-info.js`; it compares two selected toggle branches and matches dark/dirty/re-enter state **3/3**, with the board-info title and three-key input assertions passing. The full Pascal/production compatibility verifier also passed on the updated harness: 175 direct sessions, 84/84 output pins, 89/89 configured comparisons, and all ten integrated gameplay fixtures.
- These toggle cases do not cover the other board properties, range limits, name handling, or the broader editor mutation inventory. The full run is not the final E2-11 release gate because E2-01 through E2-09 are not all closed.

## Verification limits

- Evidence class: **D+DP**, with focused production regression coverage (**P**).
- This supplements E2-09-AC002 only. It does not meet the acceptance requirement to compare every editor operation and relevant file/state effect. The frozen acceptance inventory and its denominators are unchanged.
- The board-info route is not one of the ten E2-10 fixtures and does not satisfy E2-11's eventual final clean-verification gate.
