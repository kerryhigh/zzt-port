# E2-05 existing OOP subroutine branch map

## Scope and result

This cross-reference now contains **93 `S+D+DP` route records** for already-
frozen `E2-05-BR-OOP-*` branch rows. Its initial 79 rows reused retained direct
compiled-Pascal outputs and prior production differentials. A later focused
direct-Pascal/production comparison added four `OopPlaceTile` color branches;
that run and its intervention are recorded in the [dedicated evidence note](2026-12-01-e2-05-oop-place-tile-differential.md). A subsequent `OopSend`
differential maps the targeted `RESTART` message route at `OOP.PAS:289` and
its setup in the [focused evidence note](2026-12-01-e2-05-oop-restart-label-differential.md). A new direct OopExecute probe contributes nine script-entry routes in the [focused script-entry evidence note](2026-12-01-e2-05-oop-script-entry-differential.md).
The subsequent [text-window dispatch probe](2026-12-01-e2-05-oop-text-window-dispatch.md)
maps the final eight executable routes at `OOP.PAS:814-851`. The frozen
inventory revision and all acceptance IDs remain unchanged; AC005 now passes,
while AC002, AC003, and the E2-05 blocker remain open.

The source map uses the untouched reconstructed `OOP.PAS` at SHA-256
`d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50` and the
shared LibZoo implementations in `third_party/libzoo/src/libzoo/zoo_oop.c`.
Each mapped row records its exact source ID, production symbol, probe and
comparator, oracle-output path and hash, production-capture path and hash,
route result, and limitation. The updater is
`tools/compatibility/apply_oop_existing_subroutine_branch_map.py`.

## Branch routes mapped

| Pascal routine / frozen source lines | Existing evidence | Route represented and limit |
|---|---|---|
| `OopFindString`: 189, 192, 194, 202 | `OOPZR.PAS`, two `#ZAP`/`#RESTORE` checkpoints | Script scan and label-byte comparisons; the tested label is followed by CR, so the word-continuation condition is only mapped on its non-continuation route. |
| `OopIterateStat`: 225, 226, 228, 229, 230, 237, 238, 243, 244, 247, 249, 254 | `BINDSEL.PAS` plus `BINDPROBE.PAS` | `ALL`, `OTHERS`, `SELF`, named and missing selectors, non-nil script data, and matching/missing stat names. Host pointer identity is not asserted. |
| `OopFindLabel`: 273, 275, 288, 294 | `OOPSEND.PAS` | Unqualified self target, found target labels, and targeted duplicate-label handling. An absent target label's retry path is not established. |
| `OopFindLabel`: 289 | `OOPRSTR.PAS` | Exact targeted `RESTART` message resets an unlocked found target's cursor to zero; a locked target remains at its prior cursor. Only the special-case true route is mapped. |
| `WorldGetFlagPosition`: 308, 309; `WorldSetFlag`: 318, 320; `WorldClearFlag`: 330 | `OOPFLAGS.PAS` and `OOPIFPRB.PAS` | Existing/missing flag lookups, `#SET` duplicate and insertion behavior, free-slot/full-table behavior, and duplicate `#CLEAR` termination. |
| `OopStringToWord`: 340, 341, 344; `OopParseTile`: 359, 360, 368, 369 | `OOPANYPRB.PAS`, `OOPIFPRB.PAS` | Named tile and color tokens, mixed-case normalization, named-element matches and misses. The 12 empty-name IDs remain explicit skips. Invalid tile behavior is separately represented by `OOPERR.PAS`. |
| `GetColorForTileMatch`: 379, 381 | `OOPIFPRB.PAS` | Ordinary-color `#IF ANY` searches and colored Door matches cover the fixed ElementDefs color and `WHITE_ON_CHOICE` routes. |
| `FindTileOnBoard`: 390, 392, 395, 399, 400 | `OOPCHG.PAS` | Full-board `#CHANGE EMPTY SOLID` scan, row wrapping, repeated matches, and final no-match termination over all 1,586 cells. |
| `OopPlaceTile`: 411, 413, 430 | `OOPPUT.PAS`, `OOPCHG.PAS` | Static SOLID replacement and its fixed color. These fixtures take the `Cycle < 0` route; dynamic-element stat allocation and player-target protection are not separately targeted. |
| `OopPlaceTile`: 416, 419, 422, 426 | `OOPPLC.PAS` | Direct calls compare all 256 inherited color bytes plus nonzero color wrap, WHITE_ON_CHOICE/CHOICE_ON_BLACK, same-element recoloring, and protected-player behavior. Dynamic-element stat allocation remains untested. |
| `OopCheckCondition`: 449, 452, 454, 456, 459, 461, 462; `OopExecute`: 643 | `OOPIFPRB.PAS` and `OOPANYPRB.PAS` | Recursive `NOT`, `ALLIGNED`, `CONTACT`, `BLOCKED`, `ENERGIZED`, `ANY`, valid tile parsing, and true/false `#IF` outcomes. Results expose the following command's effect; the internal Boolean/source association is S-derived. |
| `OopSend`: 497, 507, 508, 509; `OopExecute`: 731, 812 | `OOPSEND.PAS` | Positive/negative lock behavior, label search, self/cross-object target outcomes, parsed `#SEND`, and both `lineFinished` outcomes. |
| `OopExecute`: 597, 605 | `OOPCHAR.PAS` | Eight direct `#CHAR` scripts take `#` command dispatch and nonempty command-word routes. |
| `OopExecute`: 609, 612, 622, 625 | `OOPFLOW.PAS` | Blocked and open destinations for both `#GO` and `#TRY`. |
| `OopExecute`: 647 | `OOPSHOOT.PAS` | Successful and blocked `#SHOOT` dispatch. The production harness controls the `BoardShoot` result, so it does not independently verify that routine. |
| `OopExecute`: 652 | `OOPTHRW.PAS` | `#THROWSTAR` against Empty, Water, and Solid through the actual production `BoardShoot` and stat-add path; deterministic drawing is supplied by the harness. |
| `OopExecute`: 706, 716, 717 | `OOPZR.PAS` | The first-marker `#ZAP` behavior and the repeated `#RESTORE` search/loop, including all captured object-code bytes. |
| `OopExecute`: 553, 560, 561, 567 | `OOPZR.PAS` | Interpreter repeat body; after `#IDLE`, the second call skips colon-prefixed labels and an apostrophe-prefixed comment. The separate script-entry probe covers the `@` header and slash/question movement routes. |
| `OopExecute`: 569, 571, 572, 576, 577, 578, 581, 590, 602 | `OOPENT.PAS` | Object-header and empty-command skips, `/` versus `?` directional entry, successful walkable movement, and cursor handling for CR and trailing text. The transient slash repeat flag is S-derived; the blocked push route is not covered. |
| `OopExecute`: 817, 828 | `OOPCHAR.PAS` | The no-`#END` scripts end after CR, read NUL, and report the passed instruction position as `-1`. |
| `OopExecute`: 825 | `OOPFLOW.PAS` | A blocked `#GO` sets `repeatInsNextTick` and rewinds to the instruction start. |
| `OopExecute`: 734, 855 | `OOPBD.PAS`, `OOPERR.PAS` | Successful `#BECOME` replacement and invalid-tile error route, including actual stat removal before replacement. |
| `OopExecute`: 752 | `OOPPUT.PAS` | In-bounds `#PUT` to an empty/walkable tile. A blocked-target push route is not covered by this fixture. |
| `OopExecute`: 802, 805 | `OOPERR.PAS`, `OOPSEND.PAS` | Unknown command fails implicit send and reaches `Bad command`; same-object `#HELLO` to `:HELLO` and colon-qualified cross-object `#VILLAIN:HELLO` fallback (including a locked duplicate, sender continuation, and recipient execution) are verified by direct Pascal/production routes in [the OOP SEND evidence](2026-12-05-e2-05-oop-send-cursor.md). |

The original metadata-only pass pinned these outputs from ignored verification staging:
`2026-12-01-e2-05-oop-any.out` (738 bytes, SHA-256
`23685ef12179991aedf3e07f18a95844232d6c40e60bcd87a86039079e08cd8c`) and
`2026-12-01-e2-05-oop-bind-self.out` (16 bytes, SHA-256
`c269d83df1cb8d74dd7fe763925d53221fc71990667999c8be7c34b4de158ef1`). Both
hashes match the previously recorded Turbo Pascal output. The other outputs
were already pinned under this evidence directory. Their individual evidence
notes preserve the applicable Turbo Pascal/DOSBox-X revision, production
capture, comparator result, and any harness intervention.

The direct OopPlaceTile extension pins `2026-12-01-e2-05-oop-place-tile.out`
(5,682 bytes, SHA-256
`14f45ff4c47aa1ff639134c43f81f9db9aeaa7a79427c6bde8f82e20f97658d7`). Its
Turbo Pascal capture was freshly compiled with the staged forwarding-wrapper
hook; the production runtime suite and direct differential both exited 0.

The targeted RESTART extension pins `2026-12-01-e2-05-oop-restart-label.out`
(29 bytes, SHA-256
`90d21743c356872493ff39e28957af77e0af7af01024ebcbce98031baf657f99`). It
calls the public Pascal `OopSend` without modifying the oracle source; the
production capture uses `zoo_oop_send`. Both locked and unlocked target state
rows matched.

The script-entry extension pins `2026-12-01-e2-05-oop-script-entry.out`
(157 bytes, SHA-256
`817ecc1b080ce1f2f8ec13f8f20fced7de762fb1fd00256807a477f5a50fc07e`). Its
fresh direct compiled-Pascal/production comparison matched 5/5 rows and 55/55
fields. The source routes cover the `@` header, both directional prefixes,
walkable movement, CR versus trailing-text cursor handling, and empty-command
skip; the blocked destination push side is still open.

## Interpretation and remaining work

`D+DP+S` means a direct compiled-Pascal output already exists, its existing
production differential passed, and the source line is associated with the
observed fixture route. It does **not** mean that every compound predicate
outcome or every surrounding command interaction is covered. In particular,
the inventory preserves the limits above for partial-string labels, missing
target retries, dynamic tile placement, blocked `#PUT`, other implicit-label
target layouts, and the controlled `#SHOOT` harness.

The production-capture hashes for the original 79 mapped rows come from earlier
recorded builds. The OopPlaceTile, targeted RESTART, script-entry, and text-window
production captures were built and compared in later focused runs. No reference
gameplay semantics or oracle outputs were changed. The inventory audit now
confirms D+DP route evidence on all 178 executable OOP branch rows; its seven
comment/string exclusions are explicit. This route map does not prove every
compound-predicate outcome or command interaction, which remain AC002/AC003 work.
No clean full verification suite or new E2-10 replay was run for this extension.
