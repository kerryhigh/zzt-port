# E2-05 table-driven OOP tokens and parser-error inventory

## Scope and inventory correction

The original frozen OOP word inventory contained 58 literal `OopWord` comparisons, but omitted the finite table-driven tokens consumed by `OopParseTile`, the special `#BIND` lookup selectors in `OopIterateStat`, and the error call sites in `OopError`. E2-05-AC001 already requires all tile tokens and parser-error paths. This is a source-inventory correction, not an expansion of the checklist: no top-level acceptance case or release blocker was added or changed.

The corrected inventory has 122 OOP token rows: 58 literal comparisons, 54 element-table IDs (42 normalized names and 12 empty names), seven color names, and three special `#BIND` selectors. It separately records all nine `OopError` call sites and audits the six source literal alias groups. Stable row IDs use element IDs or token names; source changes that alter this finite set fail `audit_oop_dispatch_inventory.py` until explicitly reviewed. `inventory_revision` is `engine-2.0-initial-freeze-correction-1`.

The 19 direction words in this inventory now have direct compiled-Pascal and production evidence. A pinned 28-case `#WALK` matrix compares 420 stable fields across all cardinal and idle aliases, `FLOW`, `SEEK`, seeded random directions, and nested `CW`/`CCW`/`RNDP`/`OPP` operations. This updates existing word rows only; it adds no acceptance ID or integrated fixture. See [`2026-11-30-e2-05-oop-directions.md`](2026-11-30-e2-05-oop-directions.md).

All six frozen literal alias groups are now mapped to direct evidence: the five cardinal/idle direction pairs from `OOPDIR.PAS` and the `GIVE`/`TAKE` command pair from the existing 24-case `OOPGIV.PAS` counter matrix. The latter reuses the clean-run Pascal output and passes a current 24-case production comparison; details and the pinned output are in [`2026-12-01-e2-05-oop-give-take-counter-cross-reference.md`](2026-12-01-e2-05-oop-give-take-counter-cross-reference.md).

The existing `OOPFLAGS.PAS` map also directly exercises the `SET`, `CLEAR`, and `END` command tokens; its current production comparison is recorded in [`2026-12-01-e2-05-oop-flags-cross-reference.md`](2026-12-01-e2-05-oop-flags-cross-reference.md).

The untouched reconstructed source files are identified by `tools/compatibility/reference_source_hashes.sha256`. Relevant hashes are:

| Pascal source | SHA-256 |
|---|---|
| `OOP.PAS` | `d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50` |
| `ELEMENTS.PAS` | `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71` |
| `GAME.PAS` | `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596` |
| `GAMEVARS.PAS` | `95f0f75261840f15297465e23a40f7c7df592292c810a53a4faa144ac318e1e0` |

## Reused direct Pascal evidence and focused comparisons

- Element names and empty-name IDs use the existing `OOPANYPRB.PAS` direct Turbo Pascal probe and `compare-oop-any.js`. The clean run output is `OOPANY.OUT` (738 bytes, SHA-256 `23685ef12179991aedf3e07f18a95844232d6c40e60bcd87a86039079e08cd8c`); it checks IDs 0–53, with 42 named values and 12 explicit `SKIP` rows. The 42 nonempty tokens have positive and negative cases; the current production comparator was rerun on 2026-11-30 and exited 0. The harness tests the real `#IF ANY` route through `OopParseTile`, not a copied token parser.
- Color names map to the existing `OOPIFPRB.PAS` cases: Blue 13–14, Green 15–16, Cyan 17–18, Red 19–20, Purple 21–22, Yellow 23–24, White 25–26. The complete 55-case direct Pascal output is `OOPIF.OUT` (321 bytes, SHA-256 `d752ee7b54ed2194d4490703879ad90aabd8606ffc155ff4adeee4cc92dda5e4`); its current-production differential passed 55/55. Those cases compare the actual parser and condition outcome through the following `#CYCLE 7` command.
- `#BIND ALL` and `#BIND OTHERS` use the existing `BINDSEL.PAS` cases 1, 2, and 5. `BINDSEL.OUT` is 61 bytes (SHA-256 `ab8298aebc840856a2e71783af301f262b8f8a88cdfc08ce059d3b5d95ba7b02`). The current `compare-oop-bind.js` rerun exited 0: all five selector scenarios and 25 numeric fields matched.
- `#BIND SELF` is covered by the first row of the existing direct Pascal `BINDPROBE.PAS` output (`BINDPROB.OUT`, 16 bytes, SHA-256 `c269d83df1cb8d74dd7fe763925d53221fc71990667999c8be7c34b4de158ef1`). On 2026-11-30, `compare-oop-bind-self.js` compared both direct output rows against the production `run_oop_bind_self_checks` harness: the SELF row and cross-object control matched 6/6 fields. The production harness also asserts retained script pointer/length, execution of the following cycle command, and no self-buffer free. Evidence is now `D+DP+P+S`; no new Pascal compile was run.

The direct Pascal outputs above were produced by the 2026-11-29 clean suite at source revision `c785d2a46b359879cbfacc6fda45af4d128beb6d`, tree `721abc67c9a72ab61b63a7417ff33090bd38416f`. No Pascal gameplay semantics or reference source were modified. The 2026-11-30 OOPANY and BINDSEL comparisons reused those direct outputs with the 62,531-byte `oop_label.wasm` capture recorded in the initial inventory correction. The follow-up SELF comparison rebuilt the runtime harness from source commit `f3aad350354ad9b59be6de439cb2b626f1eaeb4f`; the resulting `oop_label.wasm` was 62,702 bytes, SHA-256 `0a21a98127db0d3d9be47e5842048be2ddc17e2abe72220ff6e8eac0fd0ca2c5`. The full runtime compatibility verifier exited 0, then the focused SELF comparator exited 0. The direct Pascal output was reused; no new direct Pascal session is claimed.

## OOP error-path inventory

All nine existing `OopError` call sites remain in the frozen inventory. Their direct Pascal captures and production differentials are recorded in [`2026-11-30-e2-05-oop-errors-differential.md`](2026-11-30-e2-05-oop-errors-differential.md); the rows are now `D+DP+S`. This does not close an E2-05 acceptance case or release blocker.

| Stable row ID | Source location | Error branch |
|---|---|---|
| `E2-05-OOP-ERROR-READ-DIRECTION` | `OOP.PAS:179` | `OopReadDirection` rejects a direction word |
| `E2-05-OOP-ERROR-OBJECT-KIND` | `OOP.PAS:463` | `#IF ANY` tile name is rejected |
| `E2-05-OOP-ERROR-DIRECTION-ARGUMENT` | `OOP.PAS:595` | command direction argument is rejected |
| `E2-05-OOP-ERROR-BECOME-TILE` | `OOP.PAS:739` | `#BECOME` tile name is rejected |
| `E2-05-OOP-ERROR-PUT-ZERO-DIRECTION` | `OOP.PAS:744` | `#PUT` receives a zero direction vector |
| `E2-05-OOP-ERROR-PUT-TILE` | `OOP.PAS:746` | `#PUT` tile name is rejected |
| `E2-05-OOP-ERROR-CHANGE-SOURCE-TILE` | `OOP.PAS:759` | `#CHANGE` source tile name is rejected |
| `E2-05-OOP-ERROR-CHANGE-DESTINATION-TILE` | `OOP.PAS:761` | `#CHANGE` destination tile name is rejected |
| `E2-05-OOP-ERROR-UNKNOWN-COMMAND` | `OOP.PAS:806` | unknown command reaches the `Bad command` fallback |

The source locations and trigger descriptions remain source-derived inventory data. The new differential verifies the defined error text, parser cursor, `DataPos`, message timer fields, and sound queue bytes. Initial `argTile`/`argTile2` contents on invalid parse are not defined by the Pascal source; any `#CHANGE` board mutations that depend on this stack residue are excluded unless tested under an explicitly controlled Pascal allocation/stack history. See the linked evidence note for exact limits.

## Reproduction

```powershell
python tools/compatibility/audit_oop_dispatch_inventory.py
node tools/pascal-compat/compare-oop-any.js build/pascal-compat-verification/OOPANY.OUT build/runtime-compatibility/oop_label.wasm
node tools/pascal-compat/compare-oop-bind.js build/pascal-compat-verification/BINDSEL.OUT build/runtime-compatibility/oop_label.wasm
node tools/pascal-compat/compare-oop-bind-self.js build/pascal-compat-verification/BINDPROB.OUT build/runtime-compatibility/oop_label.wasm
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopErrorsOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'
```

The inventory audit must report 58 static literals, 54 element IDs (42 named and 12 empty), seven colors, three special selectors, nine error call sites, and 54 unchanged top-level acceptance cases. The current row-level mappings and evidence classifications are stored in `tools/compatibility/acceptance_inventory.json`.
