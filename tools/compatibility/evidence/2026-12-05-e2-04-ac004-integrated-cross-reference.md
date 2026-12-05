# E2-04-AC004 integrated interaction cross-reference

Date: 2026-12-05  
Decision: **AC004 complete by reusing the existing E2-10 replay corpus; E2-04 remains partial**

## Requirement

E2-04-AC004 requires combined element-interaction evidence from E2-10; isolated callback probes alone cannot satisfy it. The existing ten-fixture corpus already exercises these shared paths through the original Pascal `GamePlayLoop` and production `zoo_tick`:

- **E2-10-F02:** pushers, Duplicators, player collision, and stat/callback ordering.
- **E2-10-F03:** combat, projectiles, keys, doors, and pickups.
- **E2-10-F04:** interacting object scripts and stat order.
- **E2-10-F05:** board-edge transitions and passages.
- **E2-10-F06:** Torch, Energizer, timers, damage, and death.

The Pascal probes, production mappings, and fixture evidence are enumerated in `tools/compatibility/integrated_replay_fixture_manifest.json`; the linked evidence records preserve the corresponding oracle-output sizes and SHA-256 values.

## Verification and current-source applicability

The latest full Pascal runner record is 2026-12-04 at local source revision `6df1574015750f72a8fea82c34757bd3acc82473`, tree `76430b5c6f167cf48ba840edb18757738fc92aab`. It exited 0 with 178 direct Pascal sessions, 89/89 configured Pascal-to-production comparisons, all ten integrated fixture IDs completed, 238 checkpoints, 169 logical-cycle checkpoints, 824,821 compared state fields, and zero unexplained comparable mismatches. The latest runner record includes per-fixture details for F02, F04, F05, and F06 with zero state differences, and zero sound/cell-write differences where those event streams are captured. F03 is included in the latest runner's completed fixture IDs and zero-mismatch aggregate; its saved per-fixture output hashes and detailed checkpoint record are preserved in the manifest.

To confirm applicability to the current engine, the production LibZoo and reconstructed Pascal source trees were compared from that tested revision to the current source. The only changed path is `third_party/libzoo/src/ui/zoo_ui.c`, which is outside the shared engine. The ten-fixture inventory and corpus were not expanded, and no new oracle session or differential is claimed here.

## Scope of this decision

This closes only E2-04-AC004's integrated-interaction requirement. E2-04-AC001, AC002, AC003, and AC005 remain open, including incomplete callback branches, touch routes, element-pair cases, board-edge combinations, and accumulated normal-cycle effects. No release blocker is closed.
