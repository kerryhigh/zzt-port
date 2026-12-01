# E2-04 `ElementDoorTouch` key-presence branch map

**Status:** frozen branch `E2-04-BR-ELEMENTS-1103` has D/DP output and an S route map. E2-04-AC002 remains partial.

## Verification

The direct Pascal outputs were retained from the 2026-11-29 `-DoorSoundOnly` probe, which ran in two fresh DOSBox-X sessions. This follow-up reused those outputs and compared them to the current production capture:

```powershell
node tools/pascal-compat/compare-door-sound.js build/pascal-compat-door-sound/DOORSND.OUT build/runtime-compatibility/oop_movement.wasm
node tools/pascal-compat/compare-door-message.js build/pascal-compat-door-sound/DOORTXT-FIRST.OUT build/pascal-compat-door-sound/DOORTXT.OUT build/runtime-compatibility/oop_movement.wasm
```

Both commands exited 0. All **17/17** key/door routes matched. Sound comparison: **272/272** queue priority, length, and byte fields; the full callback capture matched **391/391** fields. Message output was repeatable across the two direct Pascal sessions (**1,054/1,054** fields) and matched production (**1,054/1,054** fields).

## Branch route mapping

Frozen branch ID: `E2-04-BR-ELEMENTS-1103`, source `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS:1103`:

```pascal
if World.Info.Keys[key] then begin
```

| Source outcome | Direct Pascal route cases | Controlled input |
|---|---|---|
| True | `black-door-gems-257`, `black-door-gems-513`; `color-door-key-1-match`, `color-door-key-2-match`, `color-door-key-3-match`, `color-door-key-4-match`, `color-door-key-5-match`, `color-door-key-6-match`, `color-door-key-7-match` | Black-key counts 1 and 2; then the matching colored key is held |
| False | `black-door-gems-1`; `color-door-key-1-wrong`, `color-door-key-2-wrong`, `color-door-key-3-wrong`, `color-door-key-4-wrong`, `color-door-key-5-wrong`, `color-door-key-6-wrong`, `color-door-key-7-wrong` | No black key; then only a different colored key is held |
| Not reached | none | — |

These outcomes are source-derived from the controlled key state and `ElementDoorTouch`'s test. The direct output records the selected key index, post-touch tile element, remaining matching key, full message bytes, and sound queue; it does not emit an internal Boolean predicate value. The open routes consume the matching key and clear the door tile. The locked routes preserve the door and report the locked message/cue.

## Provenance

- Direct Pascal files: `DOORSND.OUT` (1,099 bytes, SHA-256 `1bdc67ba8a1f73d28d82cb479205193aa4dd4bfae179bb9ad745e311015a0b86`); `DOORTXT-FIRST.OUT` and `DOORTXT.OUT` (each 3,091 bytes, SHA-256 `d94116931428a1d11b1c1d04d6dc534ccdc4a6744ceed5fdc891ec65d3641d59`). The two message files are byte-identical.
- Direct Pascal source revision `e7a0290db269260151e230efe65ef7ba436cdf98`, tree `a95e617acd52c1043b2d842a7193cc019ef3f36f`; probe `tools/pascal-compat/DOORPRB.PAS` SHA-256 `a7dd3b7d561cdc188489de35c182cf7e9c880aa333f66328364a423e9d759a6c`; reconstructed `ELEMENTS.PAS` SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Direct Pascal command: `TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS; TPC.EXE /B /EBIN /UBIN DOORPRB.PAS; BIN\DOORPRB.EXE` in two fresh DOSBox-X sessions. Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (executable SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`). No Pascal session was rerun for this follow-up.
- Current production capture `build/runtime-compatibility/oop_movement.wasm`: 222,907 bytes, SHA-256 `e674c34b37f77e858088062369cf241e29d21945f32a50090cdc92913dd9137e`; source `zoo_elements.c` SHA-256 `4eefe794f77c28219ebe4090e39b2ba61173b514808351df88b465e5d3894747`; capture harness SHA-256 `2a4cf02bbc9e12fe40f94bb5a18e091907b5430f3c59e617836e56628b17fdfc`. Node v22.19.0, Python 3.13.7.

This closes only the selected key-present/key-absent source branch coverage. Other touch handlers and the player/enemy/projectile, protected Energizer, push/shoot, board-edge, under-tile, stat-order, and integrated routes required by AC002 remain open. No new acceptance ID, E2-10 fixture, clean-suite result, or blocker closure is claimed; the reconstructed Pascal alias has not been checked against the authentic shipped DOS executable.
