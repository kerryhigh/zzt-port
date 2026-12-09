# E2-01 ZZT startup and configuration adapter boundary

**Evidence class:** S (source-derived scope review only)  
**Reviewed:** 2026-12-08  
**Pascal source:** `third_party/reconstruction-of-zzt/SRC/ZZT.PAS`, SHA-256 `a7a836cacae96ed3b3657331114d55afd8d429cfd2f4084fac03762c6e2102ec`

This record classifies the two program-level routines in `ZZT.PAS` for E2-01-AC001. It adds no acceptance IDs, direct Pascal probes, production comparisons, or runtime test credit. The source-to-declaration audit still verifies their locations.

## `ParseArguments` (`ZZT.PAS:31`)

The routine reads `ParamCount`/`ParamStr`, interprets `/T` and `/R`, selects a startup filename, and removes a final four-character extension when the preceding character is a period. These are DOS process-launch, filename, and host configuration policies. `/T` chooses the elapsed-time source; the logical elapsed/tick behavior remains in scope and is mapped separately under E2-07. `/R` affects input-device configuration; the engine's shared input decisions remain in scope. Startup file choice is supplied by the frontend to the shared loader, which consumes an I/O handle rather than owning OS process arguments.

The Engine 2.0 core does not promise DOS command-line switch parsing, DOS path/extension rules, or configuration-reset policy. Those front-end details are not behaviorally verified by this classification.

## `GameConfigure` (`ZZT.PAS:55`)

The routine reads `zzt.cfg`, assigns `ConfigWorldFile`, `ConfigRegistration`, and `EditorEnabled`, initializes input devices, and draws the original DOS configuration screen before calling input/video configuration routines. `ConfigRegistration` and the screen are presentation. Device initialization and its configuration prompts belong to host input/video adapters. The startup world selection and editor availability gate belong to frontend policy. The shared engine still owns world parsing/loading and every editor mutation exposed by `zoo_editor_*`; those operations are not excluded here.

The shared LibZoo API accepts frontend-selected I/O and exposes engine/editor operations; it does not implement the DOS `zzt.cfg` screen or registration display. This boundary does not claim that DOS configuration choices are reproduced in Android or Windows. It also does not waive shared gameplay, serialization, editor mutation, input-event, or logical-clock requirements.

## Verification limits

The inventory records both routines as `excluded_platform_startup_adapter`, with S-only evidence and no production implementation, test fixture, or oracle output. `audit_pascal_routine_inventory.py` checks that the explicit rationale is present and does not allow these records to acquire test credit implicitly. E2-01-AC001 remains partial with 69 of 223 routine records still requiring mapping or a scope decision.
