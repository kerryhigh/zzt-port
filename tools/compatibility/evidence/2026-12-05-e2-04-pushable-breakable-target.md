# E2-04 pushable Breakable target: direct Pascal differential

Date: 2026-12-05  
Result: **16/16 routes and 1,008/1,008 fields matched in two fresh runs; E2-04 remains partial**

## Scope

The existing PUSHTCH.PAS callback matrix adds case 16: push a Boulder east into a Breakable tile. The route verifies the source-defined property path in ElementPushablePush: ElementDefs[E_BREAKABLE].Destructible retains the default false set during element initialization, so this callback neither damages the Breakable tile nor moves the Boulder into it. The Boulder remains at (11,10), and Breakable remains at (12,10). This is distinct from the explicit Breakable handling in projectile/attack paths.

The existing Bullet-stat route remains the direct BoardDamageTile/stat-damage case. This addition does not claim that all destructible targets, pushable classes, board-edge routes, or integrated player movement are covered.

## Verification

Two fresh focused invocations each compiled and ran the direct reconstructed-Pascal probe, ran the production runtime suite, and compared its result against the actual shared LibZoo callback capture. Both runs matched **16/16 routes and 1,008/1,008 fields** with zero unexplained differences. Both runtime-suite executions passed. The two direct Pascal outputs were byte-identical.

The captured fields include the input delta, player position and health, element/color for x=10..14 and (11,11), stat count and selected stat fields, sound priority/state/all 16 bytes, and ordered video writes. The existing first 15 expected rows were byte-for-byte unchanged before adding case 16.

    powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PushableTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'

Raw direct Pascal output: 2,952 bytes, SHA-256 E7D3C97084BC88973FF46E6D929237EC490E9354A84EAD72F5D9AAC9935754B5, preserved at [the oracle output](2026-12-05-e2-04-pushable-breakable-target.out). Production WASM capture: 277,486 bytes, SHA-256 06F585AD0B699E99E9209D24F351C64133304DB9A4E9F062BDC621007ABFE7EE.

The focused probe uses Turbo Pascal 5.5 with DOSBox-X 2022.09.0; Node.js 22.19.0 runs the differential comparator. These proprietary verification tools are external and are not redistributed.

## Provenance and scope

The probe and production capture harness are in local source checkpoint b7a871cdc7593df9e85574732509a67c5207b641, tree 4e5a0b6e59790de942551728173616377f45a56b, published with the same tree as [GitHub checkpoint b7a871c](https://github.com/kerryhigh/zzt-port/commit/5f1e9c03bb8a90e873af41d94e2167983c988454). Reconstructed gameplay ELEMENTS.PAS and shared production gameplay zoo_elements.c were not changed by this probe.

This is direct compiled-Pascal (D) and production differential (DP) evidence, with the property explanation derived from source (S). The shared runtime suite is production-only regression (P). No integrated fixture or new acceptance ID was added. E2-04-AC001, AC002, and AC003 remain partial; no release blocker is closed.
