# E2-05 literal `#THEN` and production-only OOP command checks

> **Superseded OOP harness note (2026-12-01):** The production-only `#BECOME`
> color-retention claim below was a false positive because this OOP-only WASM
> harness left `zoo_board_damage_stat` and `zoo_stat_remove` as zero-return
> imports. A direct compiled-Pascal differential then exposed the missing
> production path. The harness now compiles those source-extracted routines;
> successful `#BECOME` and `#DIE` match Pascal after actual stat removal. The
> corrected output, scope, and source hashes are recorded in the
> [BECOME/DIE differential](2026-12-01-e2-05-oop-become-die-and-stat-removal.md).
> The prior rows and results below document what was tested at that checkpoint,
> not current P-only status.

> **Follow-up correction (2026-12-01):** A direct two-checkpoint
> `#ZAP`/`#RESTORE` differential now confirms that one `#ZAP FOO` call changes
> only the first matching marker in the current object, while `#RESTORE FOO`
> restores all matching apostrophe lines. The prior production-only test saw
> only its final state and overstated the number of labels changed by `#ZAP`.
> Use the [direct ZAP/RESTORE evidence](2026-12-01-e2-05-oop-zap-restore-differential.md)
> for current behavior and counts.

## Scope and result

The literal `#IF ... THEN` separator now has a direct compiled-Pascal probe
and a current-production comparison. The true and false condition cases both
matched across all 14 captured fields. This maps the `THEN` source token only;
it does not close E2-05, create an acceptance case, or add an E2-10 fixture.

The complete production runtime compatibility suite also passed after adding
the focused literal-`THEN` regression. Its existing OOP checks provide P-only
evidence for successful `#BECOME`, `#DIE`, `#ZAP`, `#RESTORE`, and
`#THROWSTAR` behavior, plus the pointer-retention aspect of `#BIND SELF`.
These production regressions are not direct Pascal differentials and do not
replace the still-required D/DP evidence for the pending routes.

## Direct Pascal differential

`tools/pascal-compat/OOPTHEN.PAS` configures an object script containing
`#IF ENERGIZED THEN #CYCLE 7`, then runs it with EnergizerTicks set to one
and zero. It captures case ID, input EnergizerTicks, resulting Cycle, script
cursor position, DataPos, P1, and P2. The result is:

| Case | Energized | Cycle | Cursor | DataPos | P1 | P2 |
|---:|---:|---:|---:|---:|---:|---:|
| 1 | 1 | 7 | -1 | 0 | 77 | 2 |
| 2 | 0 | 3 | -1 | 0 | 77 | 2 |

Direct compiled-Pascal output: 2/2 cases. Current production differential:
2/2 cases and 14/14 fields matched. The comparator is
`tools/pascal-compat/compare-oop-then.js`; it invokes the real production OOP
dispatcher through `run_oop_then_separator_checks` in
`tools/runtime-compat/oop_label.c`.

Pinned output: `2026-12-01-e2-05-oop-then.out`, 34 bytes, SHA-256
`71f83826d3ad03391a4a385796c09c98d1e9edc6cef6599fd5e0c933b8d25273`.
The untouched reconstructed reference `OOP.PAS` SHA-256 is
`d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`.
No reference gameplay source was modified. The probe changes only deterministic
setup, suppresses video writes, and captures state after `OopExecute`; it does
not instrument or alter the reference routine's semantics.

## Production-only command regressions

The production runtime suite exercises these existing routes:

| OOP route | Production-only behavior checked | Direct D/DP status |
|---|---|---|
| `#BECOME SOLID` | Replaces the object tile with Solid while retaining color `0x2A`. | Successful route pending; malformed-tile route already has D/DP. |
| `#DIE` | Replaces the object's tile with Empty and sets color to `0x70`. | Pending. |
| `#ZAP FOO` / `#RESTORE FOO` | Mutates and restores repeated matching labels in object code. | Pending. |
| `#THROWSTAR FLOW` | Requests one Star from the stat's position using its movement vector and FLOW parameter, then stops the current instruction line. | Pending. |
| `#BIND SELF` pointer behavior | Retains the self-bound script pointer and length, executes the following `#CYCLE 7`, and records no self-buffer free. Pointer identity is production-only evidence under the nondeterminism contract. | Selector behavior has D/DP; pointer-retention checks are P-only. |

These checks run in the full `tools/runtime-compat/verify.ps1` suite. The run
completed with exit code 0 after rebuilding `oop_label.wasm`; no runtime
compatibility failure was reported. These are production regressions (P), not
oracle matches (D/DP).

## Reproduction record

- Focused Pascal command: `tools/pascal-compat/verify.ps1 -OopThenOnly` with
  Borland Turbo Pascal 5.5 and DOSBox-X 2026.10.01; exit code 0.
- Direct Pascal probe sessions added: 1; output cases: 2.
- Current production differential invocations: 1; result: 2/2 cases and
  14/14 fields matched.
- Full production runtime compatibility command:
  `powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1`;
  exit code 0.
- Tool versions: Borland Turbo Pascal 5.5; DOSBox-X 2026.10.01;
  Node.js v22.19.0; Python 3.13.7.
- DOSBox-X executable SHA-256:
  `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`.
- Turbo Pascal `TPC.EXE` SHA-256:
  `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- Oracle source hash: `OOP.PAS` as listed above. Probe SHA-256:
  `31ef317a6dcc914ccd91bfbba7bf8696d10a0cf9ea2d85f8f8aed0a7f987c929`.
- Comparator SHA-256:
  `e8f9b5e52d5030c4ce997e1242e72739a2c294e7d8294c70414dfb0e2f6b9691`.
- Production capture: `build/runtime-compatibility/oop_label.wasm`, 63,327
  bytes, SHA-256
  `2b38827bce91a246c10ee9333acd9e0a7d16cb0312f840093403bcb29285b86d`.
- Runtime harness and runner SHA-256 values:
  `oop_label.c` `2ceb27e1c05c14f3833618572cb0fd4f623ef4a7a46474c353c00d229d1e112d`;
  `run.js` `3d4a2b68a9c70361db6b85016715479bba5dfde2c4ff443f6372920060c3be81`.

The source inventory remains finite and unchanged at 122 token rows. It now
has 118/122 rows with D+DP and source mappings, seven rows with P regression
evidence, and four remaining token rows without D/DP: `DIE`, `RESTORE`,
`THROWSTAR`, and `ZAP`. Successful `#BECOME` also still needs direct D/DP
verification. No unexplained mismatch was found; this focused work adds no
acceptance ID, acceptance closure, integrated fixture credit, or blocker
closure.
