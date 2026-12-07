# E2-09 shared editor engine path

## Change

`zoo_editor_flood_fill` now owns both the original 256-entry byte-indexed traversal and the editor-mode mutation choice in platform-neutral LibZoo. It accepts the shared editor context and routes each visited cell to `zoo_editor_paste_tile` for clipboard mode or `zoo_editor_place_tile` for normal/pattern-color placement. The Android JNI entry point retains its input/readiness checks and now delegates to that shared API; the former Android `editor_flood_fill_apply` callback has been removed.

The runtime differential harness calls shared LibZoo APIs directly for flood fill, place/copy/paste, clear-board, and board-change checks. The verifier no longer extracts Android placement/flood-fill functions into the harness. Clear and board-change harness calls use `zoo_editor_clear_board` and `zoo_board_change` directly. This updates the existing E2-09-AC004 path requirement; it adds no acceptance case or integrated fixture.

## Evidence

- **S:** `EDITOR.PAS::EditorFloodFill` (source location already frozen at `EDITOR.PAS:588`) traverses the board and invokes the editor placement operation for each selected tile. The frontend-specific drawing work has no mutation role in the shared operation.
- **D:** The full Turbo Pascal 5.5/DOSBox-X runner compiled and passed the existing `EDITORFL`, `EDFLDOVR`, `EDFLDQ17`, and `EDFLDFUL` probes. These preserve the enclosed-area, 792-cell queue-wrap, dense 289-cell, and 1,334-cell full-board cases. Pinned raw Pascal outputs were checked unchanged.
- **DP:** The configured editor flood-fill comparator passed against the direct LibZoo runtime harness on all four existing maps. The full runner reported 89/89 configured direct Pascal/production comparisons, zero failures, and zero unexplained comparable mismatches.
- **P:** `tools/runtime-compat/verify.ps1` passed with exit code 0. Its shared editor checks cover the four maps, placement refusal/player protection, tile and script copy/paste, stat limits, clipboard behavior, and editor clear/board-change routes. No Android JNI mutation helper is compiled into or called by this harness.

Full regression command:

```text
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

It exited 0 after 182 direct Turbo Pascal 5.5 sessions, 89/89 configured comparisons, 10/10 existing integrated fixtures (238 checkpoints, 824,821 state fields, 169 logical cycles), and the runtime compatibility suite. It reused existing staging directories and does not satisfy E2-11's fresh-staging final gate.

The shared-engine consumers still build: Windows Release x64 and its CTest suite passed 3/3; Android `:app:assembleDebug` passed for `arm64-v8a` and `x86_64`. These builds verify integration only and add no gameplay-comparison count.

## Scope status

E2-09-AC004 is complete: the tested editor mutation behavior now enters through shared platform-neutral production APIs. E2-09 as a release blocker remains open because the broader Editor.PAS operation inventory, remaining state/file branches, and required integrated editor/gameplay evidence are still incomplete. No E2-10 fixture, E2-11 clean-suite credit, or blocker closure is claimed.

The reused-stage run observed the already documented malformed-world case where Pascal exposes stale board-name bytes beyond a zero-length board record and LibZoo exposes an initialized empty name. Those out-of-record allocator-dependent bytes remain excluded by the existing nondeterminism contract; they are not reported as an unexplained comparable mismatch.

Machine-readable run details are in [`latest_verification.json`](../latest_verification.json), and generated blocker counts are in [`COMPATIBILITY_PROGRESS.md`](../../../COMPATIBILITY_PROGRESS.md).
