# E2-09 EditorPlaceTile copied-stat differential

## Result

The original nested Pascal `EditorPlaceTile` copied-stat branch and the shared LibZoo copy/paste API match on all 24 captured tile, stat, and script fields. The comparison mutates the pasted script's first byte and confirms that the source script remains unchanged. The existing plain-tile capture also passed in the same run (9/9 fields). This is focused D/DP evidence plus a production runtime regression pass; it adds no top-level acceptance completion, clean-suite credit, integrated replay credit, or blocker closure. E2-09 remains open.

## Direct compiled-Pascal probe

- Reference: `third_party/reconstruction-of-zzt/SRC/EDITOR.PAS`, SHA-256 `12907752e967bf49d64a3436ed8e6f9054aaa1c5c97a54d0d4b1d37f4d4c16d1`.
- Probe: `tools/pascal-compat/EDCOPY.PAS`, SHA-256 `C04DF8D014040C513515599FC14449882BCB41462BA061A4CD57DD2B010EFCA1`.
- Pinned output: `tools/pascal-compat/oracle-outputs/EDCOPY.OUT`, SHA-256 `C2F4CE5C6E79C8514E677F8F130153D95C48DC3C929D58B3C4FBD9650296B85D`.
- The probe first runs the existing plain-tile set/copy/paste scenario. It then creates a script-bearing Object stat through Pascal `AddStat` and runs the real `EditorPlaceTile(34,12)` routine from a second `EditorLoop` call.
- At the staged boundary, clipboard fields are seeded to represent the successful result of `EditorEditStat`: `copiedTile`, `copiedStat`, `copiedHasStat`, `copiedX`, and `copiedY`. The editor cursor is set to `(34,12)`, matching the original loop's normal call to `EditorPlaceTile(cursorX,cursorY)`. This controlled setup does not execute or verify the UI/settings flow inside `EditorEditStat`.
- The original `EditorPlaceTile`, `EditorPrepareModifyStatAtCursor`, `EditorPrepareModifyTile`, `BoardPrepareTileForPlacement`, and `AddStat` bodies execute in the compiled Pascal reference. The source object script is `A`, CR, NUL, `Z`; after paste, the new script byte 0 is changed to 204. The captured source byte remains 65, and the pasted script is `[204,13,0,90]` with `DataPos=0`, `DataLen=4`.
- Only the staged input setup and scratch-output capture are added. Reconstructed Pascal gameplay routines remain untouched. `VideoWriteText` is a controlled no-op because redraw presentation is outside this semantic comparison.
- One fresh Turbo Pascal 5.5 compile/run under DOSBox-X regenerated the pinned five-row output exactly.

## Production differential

- Production source: `third_party/libzoo/src/libzoo/zoo_editor.c` (`zoo_editor_copy_tile`, `zoo_editor_paste_tile`, `zoo_editor_prepare_tile`) and `third_party/libzoo/src/libzoo/zoo_game.c` (`zoo_stat_add`).
- The WASM harness compiles and calls those shared production functions directly. This copied-stat case does not route through Android JNI.
- `tools/pascal-compat/compare-editor-set-copy.js` matched the 24 copied-stat and script fields with zero differences. The plain-tile scenario in that invocation also matched 9/9 fields.
- The full focused production runtime compatibility suite exited 0, including the shared editor stat-copy/deep-copy self-check. The compiler emitted no warning on the recorded run.

## Verification record

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorSetCopyOnly -DosboxExecutable C:\DOSBox-X\dosbox-x.exe`
- Result: exit 0; one direct Pascal session, one D/DP comparison invocation, and the focused runtime compatibility suite exited 0.
- Toolchain: Turbo Pascal 5.5, `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0, executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node `v22.19.0`; Python `3.13.7`; Android NDK `27.2.12479018` / Clang `18.0.3` for the host WASM production harness.
- Tested from local base revision `89b19e6863046c69638735681f90f3506612c672` with the probe, comparator, harness, and verifier changes in the worktree. The changed probe and oracle hashes above identify the tested direct evidence inputs.
- This is not a clean Engine 2.0 suite run or one of the ten integrated fixtures. It does not close E2-09-AC001/AC002/AC004/AC005; broader editor inventory and other mutations remain mandatory.
