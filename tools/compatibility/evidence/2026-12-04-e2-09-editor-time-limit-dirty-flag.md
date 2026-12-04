# E2-09 `EditorEditBoardInfo` row-9 time-limit dirty-flag quirk

## Result

The original compiled-Pascal `EditorEditBoardInfo` route changes `TimeLimitSec` from 0 to 123 when row 9 is selected, but leaves `wasModified` false. This is the original editor's row-range check: it sets the flag only when Enter is pressed on rows 1 through 8, even though row 9 then mutates board data. Shared LibZoo produces the same state: time limit 123, max shots 12, dark 0, re-enter 0, dirty 0 (**5/5 fields**). Preserve this quirk. E2-09-AC002 remains partial; the probe does not close an acceptance case or add an integrated fixture.

## Direct compiled-Pascal evidence

- Untouched reference: `third_party/reconstruction-of-zzt/SRC/EDITOR.PAS`, SHA-256 `12907752E967BF49D64A3436ED8E6F9054AAA1C5C97A54D0D4B1D37F4D4C16D1`.
- The original nested `EditorEditBoardInfo` routine is called from the probe program. A staging-copy-only input hook selects row 9, presses Enter, supplies `123` only to the `Time limit?` numeric prompt, then presses Escape. The probe resets the board-info values and `wasModified` before this second route. Pascal gameplay logic is not patched.
- Captured output: `123 12 0 0 0 2 0\r\n` (`TimeLimitSec`, `MaxShots`, `IsDark`, `ReenterWhenZapped`, `wasModified`, input-step count, wrong-title flag).
- Pinned DOS output: `tools/pascal-compat/oracle-outputs/EDBTIME.OUT`, 18 bytes, SHA-256 `8C217D7EE919C8390442CFEE2CEAC1811E6FC16ACC79F08130EF47A146781E79`.
- One direct Pascal execution captured both the existing row-2/3/8 route and this controlled row-9 route. No repeated fresh-DOS capture is claimed for row 9.

## Production differential and suite result

- Production probe uses `zoo_editor_update_board_info` with `mark_modified=false`, then captures the five board-info/dirty fields. The direct comparator verifies the expected row-9 input tape and the five field values.
- The full Turbo Pascal 5.5 / DOSBox-X compatibility runner passed: 176 direct sessions (68 standard and 108 standalone/fixture), 89/89 configured Pascal-to-production comparisons, ten integrated fixtures, 238 checkpoints / 824,821 state fields / 169 logical-cycle checkpoints / 587,560 per-cycle state fields, and zero unexplained comparable mismatches.
- That full run produced and checked the expected EDBTIME route, but its nested runtime-only verifier ran before EDBTIME had been pinned and reported that the board-info differential was skipped. After the raw output was pinned, the focused runtime compatibility suite and an explicit direct comparator invocation both passed, including the row-9 5/5 match. These follow-up invocations are not counted as additional full-suite comparison credit.
- Full-run command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'` (exit 0). Focused runtime command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1` (exit 0).

## Classification and limits

- Evidence class: **D+DP+P**: direct compiled Pascal, direct field comparison, and production regression.
- This is a supplemental verification of one original dialog route. It does not verify other time-limit values, numeric parse failures, row-9 cancel semantics, persistence after closing/saving, or the full editor dirty-save workflow. E2-09 remains open and the frozen acceptance inventory is unchanged.
