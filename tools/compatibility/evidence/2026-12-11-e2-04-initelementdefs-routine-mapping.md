# E2-04 `InitElementDefs` routine mapping

**Status:** the existing `E2-04-ROUTINE-ELEMENTS-INITELEMENTDEFS` source-routine row is mapped for its definition-table initialization path. E2-04-AC001 remains partial.

## Mapping and evidence

The reconstructed Pascal routine begins at `ELEMENTS.PAS:1518` and initializes each element definition in the inclusive `0..MAX_ELEMENT` loop at line 1522 before applying the named element overrides. The existing `ElementDefinitionsOnly` probe calls `WorldCreate`, which calls this original routine, and captures all 54 rows. The production counterpart is LibZoo's static 54-row `zoo_element_defs` table in `zoo_element_defs.inc`; the initializer work is represented by compile-time data rather than a production runtime loop.

The already pinned direct compiled-Pascal output and production-table differential match all 54 row IDs and **1,134/1,134 comparable fields**. One documented platform-adapter difference is excluded: production uses a Player draw callback where Pascal modifies the Player character field. This mapping reuses the existing one direct Pascal session and one direct differential; it adds no new probe, callback branch, acceptance case, or blocker-closure credit.

This verifies the initialized definition table and the loop's inclusive extent. The separately assigned callbacks still require behavior and branch coverage; this mapping does not close E2-04-AC001.

## Reproduction and pinned oracle

The focused command and all probe interventions are documented in [`2026-12-09-e2-04-element-definitions-loop.md`](2026-12-09-e2-04-element-definitions-loop.md). That record identifies Turbo Pascal 5.5 and DOSBox-X 2022.09.0, pins `ELDEFPRB.OUT` at 3,947 bytes with SHA-256 `f3fecd8e2c746c4df5360f54c5d5adf7abd927716fbf834bdea35be98d5f5f4`, and records the compared production table hash. No oracle semantics or expected output were changed for this mapping.

## Deliberately unmapped editor initialization

`InitElementsEditor` is not covered by this row. `EDITOR.PAS:625` calls it on editor entry; it changes Invisible's character and color and sets `ForceDarknessOff`. The Android JNI adapter currently applies corresponding display effects in `app/src/main/cpp/native-lib.c`, while the shared engine definition remains the game-mode Invisible tile. That is a separate platform-independence question requiring its own source/production path verification; no completion credit is inferred here.
