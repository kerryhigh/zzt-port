# PlayerTick bullet-count loop supplemental evidence

**Status:** supplemental E2-04 evidence only. E2-04-AC001 remains partial. This adds no acceptance ID, E2-10 fixture credit, clean-suite credit, or blocker closure.

## Verification

The focused verifier was run twice:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PlayerBranchesOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

Both Turbo Pascal 5.5 / DOSBox-X sessions compiled and ran the unchanged reconstructed `ElementPlayerTick` callback. Each direct capture matched the production shared-engine harness on 11/11 routes and 902/902 fields. Both focused production runtime-suite runs exited 0. The two checked-in raw Pascal captures are byte-identical: 2,288 bytes, SHA-256 `FB465E0338CDDE529C99A84B6FF7017927C025CE321338B9917D9E8D54420F3D`.

## Routes and source mapping

- `enemy-bullet-ignored`: starts with an enemy-source Bullet and `MaxShots=1`. The bullet does not contribute to the player shot count, so the player fires; ammo drops from 2 to 1.
- `mixed-bullet-count-at-limit`: starts with an enemy-source Bullet followed by a player-source Bullet. The player-source Bullet is placed at the final inclusive `StatCount` slot. It is counted, so the limit is reached and the player does not fire; ammo stays at 2.
- `ELEMENTS.PAS:1368` scans `i := 0 to Board.StatCount` inclusively. Controlled setup gives the pre-tick enemy-only route `StatCount=1` (two iterations) and the mixed route `StatCount=2` (three iterations). The loop counter is not instrumented; iteration counts are source-derived (S).
- `ELEMENTS.PAS:1369` combines the Bullet element test with `P1 = SHOT_SOURCE_PLAYER`. The enemy-only Bullet maps the false route; the final-slot player Bullet maps the true route. Predicate values are source-derived from setup and the unchanged source order (S).
- `ELEMENTS.PAS:1374` maps under-limit (enemy-only, count 0 of max 1) and at-limit (mixed, count 1 of max 1) outcomes. `ELEMENTS.PAS:1375` reaches successful `BoardShoot` in the enemy-only case; existing `PLAYERST` routes retain success and blocked-shot coverage.

The direct probe uses `BoardShoot` to create actual serialized board stats with the requested source values and order, then calls the original `ElementDefs[E_PLAYER].TickProc`. Its only output intervention is a no-op `VideoWriteText` callback and controlled probe setup. No reference gameplay routine was changed. The production harness calls the shared `zoo_e_player_tick`; no gameplay implementation was changed.

## Captures and toolchain

- Reconstructed `ELEMENTS.PAS` SHA-256: `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`.
- Probe `PLAYERBR.PAS` SHA-256: `4E07DB52F32E7D651DC9F1A98A4326AF91D776631EBA952818FF0733C4D79C7B`.
- Comparator SHA-256: `BB37C0A9F963E15B972631A4FCDB4F4F8BA7366FC2C17182D1D4C470722E8229`.
- Verifier SHA-256: `896507C1DE8F57EC1DC2D349D6A18728D3B7284903E3CC0CF57B98FD2DDA6DE6`.
- Production `zoo_elements.c` SHA-256: `09D754012504974AB46CA6349B94454EE3A8220D31C4B45A838B95C7268711E8`.
- Production harness `oop_movement.c` SHA-256: `053E62788D1934D6806D27FEF63A93732611A8A005E1C5382B31B173853742EB`.
- Production capture `build/runtime-compatibility/oop_movement.wasm`: 292,860 bytes, SHA-256 `9B4C43973338C2331DE2F2974CB432DBA1A2A21501668E41A51E4785FB74B846` (generated, ignored artifact).
- Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), DOSBox-X 2022.09.0, Node v22.19.0, Python 3.13.7, Android NDK 27.2.12479018 / Clang 18.0.3.

The existing nine PLAYERBR cases remained unchanged. This probe does not establish arbitrary stat ordering, malformed stats, every shot-cap value, or full integrated gameplay behavior.
