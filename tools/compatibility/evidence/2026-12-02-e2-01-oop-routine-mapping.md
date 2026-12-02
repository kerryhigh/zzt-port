# E2-01 OOP routine source-to-production mapping

**Result:** 21 previously unmapped OOP routine records now point to shared LibZoo implementation paths and preserved direct-Pascal fixtures. This is S plus reused D plus fresh DP evidence. E2-01-AC001 remains partial because other source units still contain unmapped routines. E2-05-AC002 and AC003 remain partial; this mapping does not claim complete OOP command-state coverage.

## Provenance and verification

- Reconstructed reference: third_party/reconstruction-of-zzt/SRC/OOP.PAS; SHA-256 d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50. The file matches the preserved reference hash manifest and was not modified.
- Production OOP source: third_party/libzoo/src/libzoo/zoo_oop.c; SHA-256 5e07c22a48227ad17c743112667bf3767b5cf8caf04c06ff382836eb64e507b1; last source-changing repository commit 70f4cd3c9bea7a111bce56b99e29bc1c33385f11.
- Root worktree revision when verified: 39acf850693c96caecb696230935d1e1181b6a5b. The production OOP source blob matches the source used for the focused OOP differential baseline.
- Fresh production runtime build: tools/runtime-compat/verify.ps1 exited 0 on 2026-12-02 using Node.js v22.19.0 and Android NDK 27.2.12479018. oop_label.wasm: 72234 bytes, SHA-256 1279f070a239538a9a07c03443fc8a67edbf2382003d360dfbb844afa6f6f3c4; oop_errors.wasm: 75137 bytes, SHA-256 027dc06a21316e390869ed10a3118cb7dab463ff4012fa410d03a7ffeef8218b.
- Ten saved direct-Pascal outputs were compared to the fresh production build on 2026-12-02; all ten corrected comparator invocations exited 0. The direct Pascal outputs were reused, not regenerated during this verification. Turbo Pascal 5.5 and DOSBox-X were not invoked in this focused rerun.
- One first direction comparison selected oop_label.wasm and exited before comparison because its expected exports are in oop_errors.wasm. The corrected direction invocation passed. This was a harness module-selection error, not an engine differential failure.

## Source routine mapping

| Pascal source routines | Shared production route | Direct fixture and differential | Recheck result |
|---|---|---|---|
| FindTileOnBoard; GetColorForTileMatch | zoo_oop_check_condition, ANY tile and color matching | OOPANYPRB.PAS + compare-oop-any.js; output SHA-256 23685ef12179991aedf3e07f18a95844232d6c40e60bcd87a86039079e08cd8c | 42 named tile-element searches matched for present and absent targets. |
| OopCheckCondition; WorldGetFlagPosition | zoo_oop_check_condition | OOPIFPRB.PAS + compare-oop-if.js; output SHA-256 d752ee7b54ed2194d4490703879ad90aabd8606ffc155ff4adeee4cc92dda5e4 | 55 condition outcomes matched, including recursive NOT, board edges, and ANY search bounds. |
| OopError | zoo_oop_error | OOPERR.PAS + compare-oop-errors.js; output SHA-256 e7b1ffa47ef82518b1376f35483d2615d50df0d1fad5233acb94c816565a20cb | 9/9 error paths and 144/144 stable observable fields matched. |
| OopFindLabel; OopFindString | zoo_oop_find_label; zoo_oop_find_string | OOPZR.PAS + compare-oop-zap-restore.js; output SHA-256 4e6a0fb2d725625bc896e2b8994929015ce648d9dd74f2948adaec285274509f | 2 execution checkpoints and 116/116 position, stat, and object-code fields matched. |
| OopFindLabel; OopIterateStat; OopSend | zoo_oop_find_label; zoo_oop_iterate_stat; zoo_oop_send | OOPSEND.PAS + compare-oop-send.js; output SHA-256 a92090817a92e6741bc6af28dcfa9b21d18b5bdc8d692ae6d8b11c530f4f9b3b | Self/event lock, duplicate targets, same-line self-dispatch, and cross-object recipient execution matched. |
| OopParseDirection; OopReadDirection | zoo_oop_parse_direction; zoo_oop_read_direction | OOPDIR.PAS + compare-oop-directions.js; output SHA-256 f872bff3b70ce969107300ca37a8e0f54ac971892b85f7be685fa315f1fb6bb4 | 28/28 cases and 420/420 state fields matched across cardinal, alias, FLOW/SEEK, random, and nested directions. |
| OopParseTile; OopPlaceTile | zoo_oop_parse_tile; zoo_oop_place_tile | OOPPLC.PAS + compare-oop-place-tile.js; output SHA-256 14f45ff4c47aa1ff639134c43f81f9db9aeaa7a79427c6bde8f82e20f97658d7 | 261/261 cases and 2,088/2,088 fields matched for tile parsing and placement. |
| OopReadChar; OopSkipLine; OopStringToWord | zoo_oop_read_char; zoo_oop_skip_line; numeric conversion in zoo_oop_read_value | OOPCHAR.PAS + compare-oop-char.js; output SHA-256 aaa351ab8e393017e6b12136f8966cf03ee72a974c4e5467ff80c11b41c4d80e | 8/8 numeric boundary cases and 32/32 fields matched, including same-line command skipping. |
| OopReadChar; OopReadLineToEnd; OopReadValue; OopReadWord; OopSkipLine; OopStringToWord | zoo_oop_read_char; zoo_oop_read_line_to_end; zoo_oop_read_value; zoo_oop_read_word; zoo_oop_skip_line | OOPPARSE.PAS + compare-oop-parser.js; output SHA-256 524126fbbc57d3beb75783e87620ac70500780937d7325f91a6dcda7b8eb2766 | 775 OopReadWord, 524 OopReadValue, and 1,538 OopReadLineToEnd inputs matched with cursor checks. |
| WorldClearFlag; WorldGetFlagPosition; WorldSetFlag | zoo_oop_execute flag paths; zoo_oop_check_condition flag predicate | OOPFLAGS.PAS + compare-oop-flags.js; output SHA-256 7456445f2403ce40b35dfc883d81eb5276febbbc642d18ff8a6144f0ddeae683 | All ten flag slots matched for duplicate clear, empty-slot set, duplicate suppression, and tail preservation. |

The inventories retain stable routine IDs, source locations, production mappings, fixture paths, output hashes, and evidence classes. This mapping does not add or change any of the 54 frozen top-level acceptance IDs. The routine audit now has 103/223 rows mapped or explicitly scoped and 120 still requiring a shared mapping or adapter/out-of-engine decision.

## Reproduction

The production module build command is:

    .	oolsuntime-compaterify.ps1

The ten differential commands use the direct-output paths and WASM modules listed in the table. Direction and error probes use build/runtime-compatibility/oop_errors.wasm; the other eight use build/runtime-compatibility/oop_label.wasm. Each command is the corresponding node tools/pascal-compat/compare-oop-*.js invocation.
