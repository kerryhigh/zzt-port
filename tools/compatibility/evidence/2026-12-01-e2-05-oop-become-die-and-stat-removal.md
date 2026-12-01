# E2-05 successful `#BECOME` and `#DIE` differential

## Result

Direct compiled Turbo Pascal 5.5 and current production now match both
successful object-replacement commands. The probe ran two cases and compared
14 captured state fields; **2/2 cases and 14/14 fields matched**. The complete
runtime compatibility suite also passed with exit code 0. This verifies the
successful `#BECOME` route and adds D/DP evidence for the existing `DIE` token
row. It does not close E2-05, add an acceptance case, or receive E2-10 fixture
credit.

| Command | Tile element | Tile color | Stat count | Cursor | Player X/Y |
|---|---:|---:|---:|---:|---:|
| `#BECOME SOLID` | 21 (Solid) | `0x0F` | 0 | 14 | 30 / 12 |
| `#DIE` | 0 (Empty) | `0x70` | 0 | 5 | 30 / 12 |

The `#BECOME` color comes from the original order of operations: `OopExecute`
removes the object stat before `OopPlaceTile`; this fixture's empty `Under`
tile has color zero, so the placement fallback is `0x0F`. `#DIE` explicitly
places Empty with color `0x0F`, which `OopPlaceTile` canonicalizes to Empty's
element color `0x70`.

## Harness discrepancy found and corrected

The prior production-only OOP harness did not compile the production
`zoo_board_damage_stat` or `zoo_stat_remove` functions. Its generic WASM import
shim returned zero for both, so the old successful-`#BECOME` assertion that
the initial `0x2A` color stayed in place bypassed the source-defined stat
removal and was not valid P evidence for this command's full behavior. The
first direct differential exposed that harness limitation rather than a
production engine mismatch.

The OOP harness now extracts those two unchanged routines from
`third_party/libzoo/src/libzoo/zoo_game.c` at build time with
`tools/runtime-compat/extract_stat_mutation.py` and compiles them into the same
production test module. The updated production regression checks the actual
Solid/`0x0F` replacement and zero remaining stats; the direct Pascal
differential checks the same state. `DIE` is likewise compared after actual
stat removal. The reference `OOP.PAS` and gameplay routines were not modified.

## Probe and interventions

`tools/pascal-compat/OOPBD.PAS` calls the real `WorldCreate`, `BoardCreate`,
and `OopExecute` routines. It keeps the `BoardCreate` player at (30,12),
deterministically places an Object at (10,10),
sets its current tile color to `0x2A`, gives it script data and the same empty
under-tile produced by zero-initialized startup state, then runs `#BECOME
SOLID` or `#DIE`. A no-op `VideoWriteText` captures no presentation state; the
probe records tile element/color, stat count, instruction cursor, and player
coordinates. The program does not replace or instrument reference gameplay
semantics.

The WASM side calls the actual `zoo_oop_execute` and now uses source-extracted
`zoo_board_damage_stat` and `zoo_stat_remove`. Video output and unrelated
environment imports remain deterministic no-op shims. No random, clock, or
allocator-dependent value is compared.

## Reproduction and provenance

- Command:
  `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopBecomeDieOnly -DosboxExecutable <DOSBox-X executable>`
- Direct Pascal probe sessions added: 1; output cases: 2.
- Direct differential invocations: 1; cases: 2/2; fields: 14/14.
- Runtime compatibility suite: exit code 0.
- Turbo Pascal 5.5 `TPC.EXE` SHA-256:
  `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- DOSBox-X 2026.10.01 executable SHA-256:
  `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`.
- Node.js v22.19.0; Python 3.13.7.
- Android NDK Clang 18.0.3 (WASM harness compiler).
- Preserved direct output: `2026-12-01-e2-05-oop-become-die.out`, 39 bytes,
  SHA-256 `5ADF8D5549B6272269A9E27893EE9806850CA1CD37B5117DDB4F1448C144350E`.
- Untouched oracle `OOP.PAS` SHA-256:
  `d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`.
- Probe SHA-256:
  `BB618827043A6645C3A2A6C0472FC4429CB408BDFCAE07AD056F22C67271D25E`.
- Comparator SHA-256:
  `F676DF82430D8D14CC518B79F1305CE12D1BAFB9171F0138615A7C79F7788637`.
- Extractor SHA-256:
  `90484DA19081F55212ECA6E43EB0DBF142EBE5980B96B0728B0753EE612E8C1E`.
- Extracted production source `zoo_game.c` SHA-256:
  `17757078359757B6DE4335DA04758D66BD36760E5F4F52E1D82DF33CC91275A6`.
- Runtime output module: `build/runtime-compatibility/oop_label.wasm`,
  66,350 bytes, SHA-256
  `EBBC35E52F6AAAE69DD2521FABD8D03D0677524F256906560B26EE44374B5ABD`.
- Runtime harness `oop_label.c` SHA-256:
  `B975AC84D4A77BEDF2B3487F3188A2B3F98C910A64A2B2A0AFE458F1E92CC5DD`.
- Runtime runner `run.js` SHA-256:
  `EEC0E0AC42E8A0E8CBB32FC0498DAC892A45D625EBEE6EBDE3BA175D8537123B`.
- Runtime verification script SHA-256:
  `5F7D08B2C98BB04A72EBB86C8E2F7BC9EBDCDDC640B793AC27F874F2898C694E`.

The OOP token inventory remains frozen at 122 rows and the 54 top-level
acceptance IDs remain unchanged. After this comparison, 119/122 token rows
have D+DP evidence, all 122/122 have S mappings, and 7/122 include production
regression evidence. The three token rows still lacking direct D/DP are
`RESTORE`, `THROWSTAR`, and `ZAP`. The production-only inventory drops the
now-differentially-verified `#BECOME` and `#DIE` checks from its P-only count.
