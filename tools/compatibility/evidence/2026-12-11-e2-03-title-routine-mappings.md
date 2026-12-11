# E2-03 title lifecycle and world-load routine mapping

**Date:** 2026-12-11  
**Evidence:** source mapping (**S**) reuses existing direct compiled-Pascal (**D**) and Pascal/production differential (**DP**) routes. No probes were rerun.  
**Inventory:** the frozen 59-case acceptance inventory is unchanged; E2-03-AC001 and AC004 remain partial.

## Shared routine mappings

| Reconstructed Pascal routine | Shared production path | Existing evidence reused | Boundary |
|---|---|---|---|
| `GAME.PAS::GameTitleLoop` | `zoo.c::zoo_world_play`, `zoo_world_restore`, `zoo_world_return_title`; `zoo_game.c::zoo_game_start`, `zoo_tick` | `TITLEIN.PAS` / `compare-title-lifecycle.js`; title W→P route (10,360/10,360 state fields), title P reload, missing-board title routes, and existing R/quit/abort lifecycle captures | No single shared C title-menu loop exists. The frontend dispatches menu keys and owns title/menu presentation; only the selected shared world/play/restore/return transitions are mapped here. Other title menu commands and the full transition matrix remain open. |
| `GAME.PAS::GameWorldLoad` | `zoo_game_io.c::zoo_world_load`, `zoo_io_world_read`; selected `.SAV` restoration uses `zoo.c::zoo_world_restore` | Original `GameTitleLoop` W and R routes in `TITLEIN.PAS`, compared through `compare-title-lifecycle.js`; shared loader receives the same selected file bytes | DOS `FindFirst`/`FindNext`, directory enumeration, text-window rows, display names, selector input and host paths belong to frontend/filesystem adapters. The captures inject the selected name at the selector boundary and do not claim parity for those adapters. |

The W/P title route executes the original Pascal `GameTitleLoop`, `GameWorldLoad`, `WorldLoad`, board entry, and play loop. It matched 10,360 fields at P/C/T against the shared production world-play path. The title-P reload route separately exercises the saved-world reload branch. Current malformed-board title routes and the existing restore-cancel/retry and quit/abort captures add narrow lifecycle cases; their allocator-dependent out-of-record bytes remain excluded as documented in their evidence files.

The mapping deliberately treats a frontend-selected filename as the input to shared engine loading. It does not assert that Android or Windows reproduces DOS directory ordering, 8.3 display-name aliasing, file-search errors, or text-window interaction. The original Pascal source still owns those behaviors in the reference oracle.

## Branch inventory disposition

- The `GameTitleLoop` case dispatch and branches for W/P/R and play entry have existing direct routes. These are partial branch mappings only: About, editor dispatch, speed, high scores, debug, and every successful/refused/cancelled combination are not all covered.
- `GameWorldLoad` branches that build the selector title/list, scan directories, resolve display descriptions, accept/cancel the text window, and strip display suffixes are recorded as source-reviewed platform selector/filesystem adapter exclusions for the platform-independent engine milestone. The selected `.ZZT`/`.SAV` bytes and resulting shared world state remain in scope and are referenced by the separate lifecycle acceptance cases.
- No branch result or source mapping closes an acceptance case or earns integrated E2-10 fixture credit.

## Provenance and limits

- Current local source revision at mapping: `b1ede6755b4c676ac036840eb1b4128c75827a30`.
- Untouched reconstructed `GAME.PAS` SHA-256: `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`.
- Current production translation-unit SHA-256 values: `zoo.c` `f0c9386219231dc27ed08a5769d3ced44f9cf8b9fe1e3c235e930c5a9ec55442`; `zoo_game.c` `5aca5421c6c3c703403aa8a2b37da5bfe5bd96493335d5a2168998859775b848`; `zoo_game_io.c` `78d059e98a03ab98eb56509537d871a1aa8e534723603500fbaeb9f0e9680644`; `zoo_input.c` `a7187535c96dbdb4e77edb13448ae951b199b41036f4adf6cb21f474fceb010e`.
- Existing captured Pascal outputs are transient build artifacts; the linked evidence records their source fixture hashes, output hashes where retained in the report, comparator, route, and exclusions. This mapping adds no new oracle output.
- The prior evidence was generated on the source revisions stated in its individual reports. Current unit hashes identify the reviewed mapping snapshot; they are not a claim that a new direct differential was run against this exact snapshot.

The following remain mandatory where they affect shared engine semantics: refused and successful transition combinations, remaining `GamePlayLoop` and `GameTitleLoop` routes, title-P save reload edge cases, restore failures/retries, and integrated lifecycle coverage required by E2-10/E2-11. The finite acceptance inventory remains the release gate; this source map only makes its current evidence links easier to audit.

## Existing reports

- [Title W world selection and play](2026-11-26-e2-03-title-w-world-selection.md)
- [Title P world reload](2026-11-26-e2-03-title-p-world-reload.md)
- [Title lifecycle transitions](2026-11-26-e2-03-lifecycle-transition-coverage.md)
- [Missing trailing-board title route](2026-11-28-e2-02-missing-trailing-title-route.md)
- [Missing current-board title route](2026-11-28-e2-02-missing-current-board-title-route.md)
- [GameWorldSave caller mapping](2026-12-11-e2-03-gameworldsave-source-mapping.md)
- [Unpaused player abort continuation](2026-12-11-e2-03-unpaused-player-abort-continuation.md)
