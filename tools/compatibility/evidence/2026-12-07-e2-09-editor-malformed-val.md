# E2-09 EditorEditBoardInfo malformed Turbo Pascal Val input

**Date:** 2026-12-07  
**Result:** selected malformed-value differential passed; E2-09-AC002 remains partial  
**Evidence classes:** D, DP, P  
**Local source revision:** `cdb90e07f5b084fdbb8f3d73c4d24f361d125a46` (tree `1abef162ac7f6e727c316c2cf7549f26e9e973eb`)  
**Acceptance inventory:** unchanged; 55 cases total, 2/11 blockers closed.

## Verified behavior

The original compiled Turbo Pascal 5.5 `EditorEditBoardInfo` route receives `12x` at each numeric prompt. `Val` reports error position 3 and clears its destination variable to zero. `EditorEditBoardInfo` still assigns that zero:

- Row 2 (`MaxShots`): the value becomes 0, the preexisting 123-second time limit is preserved, and the Enter route leaves `wasModified` true.
- Row 9 (`TimeLimitSec`): the value becomes 0, the preexisting 37 shots are preserved, and the original row-range quirk leaves `wasModified` false.

The pinned raw DOS capture is `tools/pascal-compat/oracle-outputs/EDBVAL.OUT` (28 bytes, SHA-256 `027C988E162D709E3A475697DEE14668B68EC4BD992EF691631B0992365BBD9B`):

```text
0 123 1 3 2 0 37 0 0 3 2 0
```

The two direct captures were produced in separate fresh DOSBox-X sessions and repeated byte-identically. The focused shared LibZoo comparison matched all 8/8 captured parser/state/dirty values. The complete runner also passed with the malformed route enabled.

## Oracle instrumentation

The untouched staged Pascal gameplay code retains both original `Val` calls and all following assignments. `tools/pascal-compat/verify.ps1` creates a disposable verification copy, supplies deterministic `12x` prompt input for the two selected routes, and adds a capture of the existing `i` error result immediately after each original `Val` call. The hook does not alter the `Val` call, its destination, branch order, assignments, dirty-flag logic, or editor routine. `EDBINFO.PAS` sets the selected initial field values and writes the final state after the original editor route returns. No gameplay source was changed to make the production result agree.

The production helper `zoo_editor_parse_pascal_val` parses into a 32-bit carrier; `zoo_editor_update_board_info` then performs the existing byte and signed-word narrowing. It must not clamp values to each destination field's nominal range. Existing direct `EDBOOR` evidence already verifies that behavior (`MaxShots=256` becomes 0, `MaxShots=-1` becomes 255, and `TimeLimitSec=32768` becomes -32768), along with the eight-digit prompt maximum. The normal numeric prompt accepts digits only and is eight characters wide, so its reachable values fit the carrier. The malformed-input comparison is in `tools/pascal-compat/compare-editor-board-info.js` and the actual shared-engine harness is `tools/runtime-compat/editor_flood_fill.c`.

## Verification record

- Direct Pascal repeatability: 2/2 fresh sessions, identical pinned output.
- Focused direct Pascal/production comparison: 8/8 fields; exit 0.
- Production runtime compatibility suite: exit 0.
- Full reused-stage Pascal runner: exit 0; 182 direct Turbo Pascal sessions (72 standard and 110 standalone/fixture), 89/89 configured comparisons, runtime suite exit 0, all 10 existing integrated fixtures (238 checkpoints, 824,821 snapshot fields, 169 logical cycles), and 0 unexplained comparable mismatches.
- Windows native build and CTest: passed; 3/3 CTest checks.
- Android `assembleDebug`: passed for `arm64-v8a` and `x86_64`.

Toolchain: Turbo Pascal 5.5; DOSBox-X 2022.09.0; Node.js v22.19.0; Python 3.13.7; Gradle 8.11.1; Android NDK 27.2.12479018 / Clang 18.0.3; Visual Studio 2022 MSBuild 17.14.19 / Windows SDK 10.0.26100.0.

The full runner reused existing staging directories. It is regression evidence, not the E2-11 fresh-staging final gate. No integrated fixture, acceptance case, or blocker was added or closed. E2-09-AC002 remains partial: other malformed numeric forms and exact `Val` error positions beyond this malformed-character case are not directly covered by this probe. The production probe directly exercises the shared parser and state-update routines; it does not reproduce a platform prompt UI.

## Publication status

The local implementation checkpoint is committed as `cdb90e07f5b084fdbb8f3d73c4d24f361d125a46`. The connected GitHub integration accepted blobs up to this change but returned the hash of only the first 40,000 bytes for the 597,878-byte `tools/pascal-compat/verify.ps1` blob. The proposed remote tree therefore did not match the local commit tree and was not published. Remote `main` remains at the prior verified checkpoint until the integration can publish the full required blob.
