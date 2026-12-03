# E2-09 supplemental: TextWindowEdit cursor and deletion branches

## Result

A second Scroll editor probe now exercises a broader deterministic `TextWindowEdit` key tape through the real Pascal `EditorLoop`. Two fresh Turbo Pascal 5.5/DOSBox-X sessions repeated the same eight-byte `EDTBRCH.OUT` capture (SHA-256 `553F44FE26314BB60AEBB11E32BD19D8D7CDF2788709C785109824DFB1A23E6E`). The shared LibZoo route matched the final serialized text length and both bytes (**3/3 fields**). The focused runtime suite passed with both the original baseline and the new branch regression enabled.

This remains supplemental E2-09 evidence. No frozen acceptance ID or status changed; AC002 and AC004 remain partial. It adds no clean-suite, integrated-fixture, or blocker-closure credit.

## Direct compiled-Pascal evidence (D)

- `tools/pascal-compat/EDTBRCH.PAS` enters the original `EditorLoop -> EditorEditStat -> EditorEditStatText -> EditorOpenEditTextWindow -> TextWindowEdit` route on a Scroll stat seeded with `OLD`.
- Its deterministic 24-key tape reaches Right/Left, Up/Down, Page Up/Down, insert-mode off/on, overwrite, character Backspace, Delete, two Enter splits, Backspace on a blank line, Ctrl-Y deletion, and Escape. The final `Board.Stats[1].Data` capture is length 2 with bytes `79, 13` (`O`, CR).
- The clean staging copy supplies only the deterministic input tape, controlled Scroll state, and output capture after the original editor routine returns. The reconstructed Pascal gameplay/editor routines are unchanged.
- Two fresh sessions produced the same eight-byte CRLF text capture, `2 79 13`, pinned at `tools/pascal-compat/oracle-outputs/EDTBRCH.OUT`.
- The original `EDTEXT.PAS` tape and `EDTEXT.OUT` pin remain unchanged. A separate baseline-mode run repeated the original capture in two sessions and matched its prior 5/5 fields.

## Source-derived mapping (S)

`TXTWIND.PAS::TextWindowEdit` source order and the input tape identify the branches reached. The capture is final-state only: it does not emit a per-key cursor, line-position, insert-mode, or stat checkpoint, so it does not prove each intermediate transition independently.

## Production differential (DP) and regression (P)

- `tools/pascal-compat/compare-editor-stat-text.js` compares the new direct output to `zoo_window_edit_begin`, `zoo_window_edit_key`, and `zoo_editor_update_stat_text`: **3/3 final fields matched**, with zero unexplained mismatches.
- `tools/runtime-compat/editor_flood_fill.c::run_text_window_edit_branch_checks` also checks the final one-line `O` document, closed-window line count zero, and three Pascal-shaped line-record allocations and releases. These controlled production counters do not compare numeric Pascal pointers or allocator reuse history.
- The original baseline check remains in `run_text_window_edit_checks`; both checks run in `tools/runtime-compat/editor-flood-fill-smoke.js` and the focused runtime suite.
- Commands: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorStatTextBranchesOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'` and the same command with `-EditorStatTextOnly`; both completed successfully. The focused runtime verifier exited 0.
- Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 / Clang 18.0.3 for the WASM production harness.

## Remaining limits

Per-key state comparison, Page Up/Down within long documents, maximum 1,024-line and line-length boundaries, empty-window Escape, malformed editor state, allocation failures, CP437 edge-byte edits, and remaining editor mutations still need the evidence already required by the finite E2-09 inventory. This is not complete editor compatibility.

## Checkpoint provenance

The probe and production regression are local commit `678186b0b9a7a1acb8d0734d811e953022dea66c`, tree `f19ef9a5a63fdfb27c79881d826591bd1d834c7b`, parent `1bcadd64e6bc4ce0a760a6ec14332ce6c54584e6`. The connected GitHub integration published the same tree as [`e958c3e0943b730f10f7aa7504f8a210f266c412`](https://github.com/kerryhigh/zzt-port/commit/e958c3e0943b730f10f7aa7504f8a210f266c412), with remote parent `c8fd4fb91323b8fa84e65283281878782f86f591`; the `main` head, tree, and parent were verified after publication.
