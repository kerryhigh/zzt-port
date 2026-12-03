# E2-09 EditorSetAndCopyTile differential

## Result

The direct compiled-Pascal `EditorSetAndCopyTile` routine and the shared LibZoo placement/copy/paste route match on all nine compared engine fields. The probe also confirms the Pascal clipboard preview coordinates remain `(30,12)`; those coordinates and neighbor redraws are presentation state and are excluded from shared engine semantics. No top-level acceptance case, clean-suite credit, integrated replay credit, or blocker closure is claimed. E2-09-AC001 remains pending; AC002, AC004, and AC005 remain partial. E2-09 remains open.

## Direct Pascal probe

- Source: `third_party/reconstruction-of-zzt/SRC/EDITOR.PAS`, SHA-256 `12907752e967bf49d64a3436ed8e6f9054aaa1c5c97a54d0d4b1d37f4d4c16d1`.
- Probe: `tools/pascal-compat/EDCOPY.PAS`, SHA-256 `57E37C90FF37D3F7EC0AA5604FE2BF261D9BBF56A70138ABD0727D87FBF811DA`.
- Oracle: `tools/pascal-compat/oracle-outputs/EDCOPY.OUT`, SHA-256 `B87FA442B2D3D78667D7F9700698C22E71758D0ECF716DF9361AF1070851FA83`.
- The verifier inserts a hook into a staging copy of `EDITOR.PAS` after the original `EditorLoop` locals are initialized. It invokes `EditorPrepareModifyTile`, the original nested `EditorSetAndCopyTile(30,12,E_NORMAL,$FF)`, and the original `EditorPlaceTile(32,12)` to observe the copied tile through a real follow-on paste. It writes copied element/color, copied-stat flag, dirty state, paste result tile, stat count, and preview coordinates through scratch fields in stat 0.
- Only the input tape/setup and output capture are added to the staged copy. The checked-in Pascal reference remains untouched; the procedure body and its caller semantics are not rewritten. `VideoWriteText` is a no-op because redraw effects are outside E2-09 engine scope.
- One fresh direct Turbo Pascal 5.5 run under DOSBox-X produced the pinned output. The focused verifier compared the regenerated output to the pinned file before production comparison.

## Production differential

- Shared implementation: `zoo_editor_place_tile`, `zoo_editor_copy_tile`, and `zoo_editor_paste_tile` in `third_party/libzoo/src/libzoo/zoo_editor.c`.
- The production harness compiles that shared source and uses the extracted placement and copy adapters from `app/src/main/cpp/native-lib.c`; display callbacks are controlled no-ops.
- `tools/pascal-compat/compare-editor-set-copy.js` compared target tile element/color, modified flag, clipboard element/color, clipboard stat flag, pasted tile element/color, and stat count: **9/9 fields matched; zero differences**.
- The direct Pascal-only `U 30 12` row verifies the preview coordinates. The engine context intentionally carries no preview coordinates, so they are not counted as a production differential field.

## Verification record

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorSetCopyOnly -DosboxExecutable C:\DOSBox-X\dosbox-x.exe`
- Result: exit 0. This runs one compiled-Pascal probe, the complete focused runtime-compatibility suite, and one direct Pascal/production comparator invocation.
- Runtime suite: exit 0; its editor harness now includes a production set/copy/paste self-check using raw color byte `0xFF`.
- Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X executable file version `2022.09.0` (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node `v22.19.0`; Python `3.13.7`; Android NDK `27.2.12479018` / Clang `18.0.3` for the production WASM harness.
- This focused check is not a clean Engine 2.0 suite run and does not add one of the ten integrated replay fixtures.

