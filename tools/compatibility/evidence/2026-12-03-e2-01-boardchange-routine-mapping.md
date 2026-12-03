# E2-01 BoardChange routine-source mapping

## Mapping and reused evidence

The frozen routine inventory now maps reconstructed GAME.PAS::BoardChange to shared zoo_board_change, zoo_board_close, and zoo_board_open. The routine's shared semantics are evidenced by existing direct-Pascal/production work; no duplicate Pascal differential was run for this inventory update.

- Reused D/DP evidence: the two-board shared-script transition and save history matched 2,740/2,740 captured fields and normalized save bytes. Six board-edge transition routes matched 60/60 fields. See the linked E2-06 and E2-03 records.
- Separate S/P evidence: the extracted Android editorSwitchBoard adapter now calls actual production zoo_board_change. Its focused regression uses controlled close/open stubs and checks player-tile restoration, same-board reopen, the positive invalid-ID fallback, errors, and redraw ordering. It does not exercise the DOS EditorSelectBoard menu.
- The mapping audit below is source-only and invokes neither Pascal nor production gameplay.

## Current inventory audit

- Command: python tools/compatibility/audit_pascal_routine_inventory.py
- Exit code: 0
- Inventory revision: engine-2.0-initial-freeze-correction-1
- Source declaration sites matched: 326/326 across 223 frozen routine records.
- Routine rows with mapping or explicit scope decision: 114/223.
- Routine rows still requiring mapping or adapter exclusion: 109.
- Partially mapped rows: 3.
- Missing declarations, stale locations, and adapter-scope errors: 0/0/0.
- Audit source base revision: ae3f1777e5989f15126de75722add53dab013d77 with this inventory mapping and evidence file included as worktree changes.

## Limits

This adds no acceptance ID, direct Pascal session, differential invocation, integrated fixture, clean-suite credit, or blocker closure. E2-01-AC001 remains partial; E2-03 BoardChange transition coverage remains partial.
