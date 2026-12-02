# E2-01 text-window routine mappings — 2026-12-02

**Result:** Two `TXTWIND.PAS` source routines now point to their shared LibZoo routes and an existing direct-Pascal differential. This reuses D+DP evidence already recorded for E2-06; no test cases or acceptance IDs were added, and no probe was rerun for this mapping update.

## Reused evidence and provenance

- Untouched reference source: `third_party/reconstruction-of-zzt/SRC/TXTWIND.PAS`, SHA-256 `f389f2e73cc764933ac16f7a247841b955af4b7519025d96586fb0a04a9c509a`, preserved in `tools/compatibility/reference_source_hashes.sha256`.
- The current production `zoo_window.c` and `BINDWLF.PAS` Git blobs match the blobs at tested code/test revision `58addb2e2eb00936aa2db9b8f4153d0eebe87601`.
- Direct Pascal fixture: `tools/pascal-compat/BINDWLF.PAS`; differential: `tools/pascal-compat/compare-bind-window-lifetime.js`; runner: `tools/pascal-compat/verify.ps1 -BindWindowLifetimeOnly`.
- The prior D run used Turbo Pascal 5.5 in two fresh DOSBox-X sessions. Captures were byte-identical at 262 bytes each. The production differential matched 98/98 fields across source allocation lengths 50 and 51. It compared only within-process allocation identity predicates, never numeric host pointers.
- Full allocation-lifetime findings and run details: [`2026-12-02-e2-06-bind-window-lifetime.md`](2026-12-02-e2-06-bind-window-lifetime.md).

## Routine mappings

| Pascal routine | Shared implementation | Evidence exercised |
| --- | --- | --- |
| `TextWindowAppend` (`TXTWIND.PAS:212`) | `zoo_window_append_pascal` and `zoo_board_data_heap_alloc` in `zoo_window.c` / `zoo_game.c` | `BINDWLF.PAS` initializes a window, appends three 50-character lines after controlled 50/51-byte script allocations, then checks visible bytes and alias relationships. |
| `TextWindowFree` (`TXTWIND.PAS:221`) | `zoo_window_close` and `zoo_board_data_heap_release` in `zoo_window.c` / `zoo_game.c` | The same fixture executes Pascal's descending `Dispose` sequence before a following `AddStat`; 98/98 DP fields match after the production first-fit correction. |

These mappings cover the evidenced allocation and free routes only. Text-window drawing, selection, editing, file parsing and saving, printing, and broader open/close paths remain unclassified or partial. `TextWindowInitState` is deliberately not mapped here because the production fixture zeroes its C window directly rather than exercising an equivalent shared initialization routine.

E2-01-AC001 remains partial: 105/223 routine records are mapped or explicitly scoped, with 118 remaining. E2-06 acceptance cases remain partial.
