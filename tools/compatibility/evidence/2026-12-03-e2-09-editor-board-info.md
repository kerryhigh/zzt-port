# E2-09 `EditorEditBoardInfo` row-3 toggle differential

## Result

The original nested Pascal `EditorEditBoardInfo` routine and the shared LibZoo board-info API agree on the observable dark-board and editor-dirty fields: **2/2**. The injected selection tape also confirmed the `Board Information` title and exactly two key events. This is one selected toggle path. E2-09-AC002 remains partial; there is no top-level acceptance completion, clean-suite credit, integrated replay credit, or blocker closure.

## Direct compiled-Pascal probe

- Reference: `third_party/reconstruction-of-zzt/SRC/EDITOR.PAS`, SHA-256 `12907752e967bf49d64a3436ed8e6f9054aaa1c5c97a54d0d4b1d37f4d4c16d1`.
- Probe: `tools/pascal-compat/EDBINFO.PAS`, SHA-256 `319C30B31B45661BF11D11C67F031420E5A52564537DDBC2C859AB6FE7148A6C`.
- Pinned output: `tools/pascal-compat/oracle-outputs/EDBINFO.OUT`, SHA-256 `A29FB63C23F4EB7C1354CD75F9114CD7B77445059AC74002A1E9251CBA82B057`; captured row is `1 1 2 0` (dark flag, dirty flag, key count, wrong-title flag).
- `EDBINFO.PAS` calls the original `EditorLoop`. The staging script supplies Enter on text-window row 3, followed by Escape. Row 3 is the original dark-board toggle.
- The staging copy adds only deterministic `TextWindowSelect` input delivery and captures the local `wasModified` value after the original routine returns. `EditorEditBoardInfo` and its board mutation logic are compiled from the untouched reconstructed Pascal source. The probe uses the normal TP 5.5 / DOSBox-X staging toolchain; proprietary toolchain files stay outside the repository.

## Production differential

- Shared implementation: `third_party/libzoo/src/libzoo/zoo_editor.c::zoo_editor_update_board_info`, called through the platform-independent editor API. The Android JNI and Java calls use that same shared implementation.
- Comparator: `tools/pascal-compat/compare-editor-board-info.js`; it matched dark/dirty state **2/2** and checked the board-info title and two-key input assertions.
- The focused runtime compatibility suite also passed. This selected toggle does not cover the other board properties, range limits, name handling, or the broader editor mutation inventory.

## Verification limits

- Evidence class: **D+DP**, with focused production regression coverage (**P**).
- This supplements E2-09-AC002 only. It does not meet the acceptance requirement to compare every editor operation and relevant file/state effect. The frozen acceptance inventory and its denominators are unchanged.
- It is not a clean Engine 2.0 suite run or an E2-10 integrated fixture.
