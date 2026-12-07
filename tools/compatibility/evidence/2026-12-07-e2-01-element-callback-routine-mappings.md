# E2-01: Reconcile element callback routine mappings

**Result:** Twenty-one existing Pascal routine inventory rows now link to their matching existing element-callback records, a shared LibZoo function, and a checked-in probe. This changes the routine-map scope accounting from 131/223 to 152/223 mapped or explicitly scoped, with 71 routines still requiring a mapping or scope decision. E2-01-AC001 remains partial.

Each mapping retains the callback record's previously reported evidence and limits. This is source-inventory reconciliation (S); no Pascal probe, production differential, integrated fixture, or acceptance case is added or rerun by this audit. The routine and callback entries describe the same evidence and must not be counted as independent behavioral tests.

| Pascal routine | Shared implementation | Existing Pascal fixture | Existing callback record |
|---|---|---|---|
| `ElementAmmoTouch` | `zoo_e_ammo_touch` | `tools/pascal-compat/ITEMDIF.PAS` | `E2-04-CALLBACK-ELEMENTAMMOTOUCH` |
| `ElementBearTick` | `zoo_e_bear_tick` | `tools/pascal-compat/BEARPROBE.PAS` | `E2-04-CALLBACK-ELEMENTBEARTICK` |
| `ElementConveyorCCWTick` | `zoo_e_conveyor_ccw_tick` | `tools/pascal-compat/CONVPRB.PAS` | `E2-04-CALLBACK-ELEMENTCONVEYORCCWTICK` |
| `ElementConveyorCWTick` | `zoo_e_conveyor_cw_tick` | `tools/pascal-compat/CONVPRB.PAS` | `E2-04-CALLBACK-ELEMENTCONVEYORCWTICK` |
| `ElementConveyorTick` | `zoo_conveyor_tick` | `tools/pascal-compat/CONVPRB.PAS` | `E2-04-CALLBACK-ELEMENTCONVEYORTICK` |
| `ElementDamagingTouch` | `zoo_e_damaging_touch` | `tools/pascal-compat/DAMAGE.PAS` | `E2-04-CALLBACK-ELEMENTDAMAGINGTOUCH` |
| `ElementDefaultDraw` | `zoo_default_draw` | `tools/pascal-compat/DEFCB.PAS` | `E2-04-CALLBACK-ELEMENTDEFAULTDRAW` |
| `ElementDefaultTick` | `zoo_default_tick` | `tools/pascal-compat/DEFCB.PAS` | `E2-04-CALLBACK-ELEMENTDEFAULTTICK` |
| `ElementDefaultTouch` | `zoo_default_touch` | `tools/pascal-compat/DEFCB.PAS` | `E2-04-CALLBACK-ELEMENTDEFAULTTOUCH` |
| `ElementDuplicatorTick` | `zoo_e_duplicator_tick` | `tools/pascal-compat/PUSHDUP.PAS` | `E2-04-CALLBACK-ELEMENTDUPLICATORTICK` |
| `ElementGemTouch` | `zoo_e_gem_touch` | `tools/pascal-compat/ITEMDIF.PAS` | `E2-04-CALLBACK-ELEMENTGEMTOUCH` |
| `ElementKeyTouch` | `zoo_e_key_touch` | `tools/pascal-compat/DOORPRB.PAS` | `E2-04-CALLBACK-ELEMENTKEYTOUCH` |
| `ElementObjectTick` | `zoo_e_object_tick` | `tools/pascal-compat/OBJTIK.PAS` | `E2-04-CALLBACK-ELEMENTOBJECTTICK` |
| `ElementObjectTouch` | `zoo_e_object_touch` | `tools/pascal-compat/OBJTOUCH.PAS` | `E2-04-CALLBACK-ELEMENTOBJECTTOUCH` |
| `ElementPassageTouch` | `zoo_e_passage_touch` | `tools/pascal-compat/PASSAGE.PAS` | `E2-04-CALLBACK-ELEMENTPASSAGETOUCH` |
| `ElementPusherTick` | `zoo_e_pusher_tick` | `tools/pascal-compat/PUSHDUP.PAS` | `E2-04-CALLBACK-ELEMENTPUSHERTICK` |
| `ElementRuffianTick` | `zoo_e_ruffian_tick` | `tools/pascal-compat/RUFFPRB.PAS` | `E2-04-CALLBACK-ELEMENTRUFFIANTICK` |
| `ElementScrollTouch` | `zoo_e_scroll_touch` | `tools/pascal-compat/SCROLLTH.PAS` | `E2-04-CALLBACK-ELEMENTSCROLLTOUCH` |
| `ElementSlimeTouch` | `zoo_e_slime_touch` | `tools/pascal-compat/DAMAGE.PAS` | `E2-04-CALLBACK-ELEMENTSLIMETOUCH` |
| `ElementTransporterDraw` | `zoo_e_transporter_draw` | `tools/pascal-compat/DRAWPRB.PAS` | `E2-04-CALLBACK-ELEMENTTRANSPORTERDRAW` |
| `ElementTransporterTick` | `zoo_e_transporter_tick` | `tools/pascal-compat/DRAWPRB.PAS` | `E2-04-CALLBACK-ELEMENTTRANSPORTERTICK` |

The source locations, selected shared implementation, checked-in fixture, D/DP classification, and oracle reference are checked by the routine inventory audit. The audit reports missing links and fails; the audit test script checks a valid inventory plus broken callback, function, fixture, oracle, and evidence-class links.

Verification on 2026-12-07: the source audit matched 326/326 Pascal declaration sites and 21/21 callback cross-references with zero mapping errors. Six audit tests passed. No engine behavior, acceptance status, integrated replay count, or blocker status changed.

The selected probes cover the paths described by their callback records. They do not establish every branch, interaction, or the remaining E2-04 requirements; E2-01 and E2-04 remain open.

```powershell
python tools/compatibility/audit_pascal_routine_inventory.py
python tools/compatibility/test_routine_inventory_audit.py
```
