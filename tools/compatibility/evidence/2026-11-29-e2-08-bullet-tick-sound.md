# E2-08-AC003 supplemental bullet-tick sound producer evidence

**Date:** 2026-11-29  
**Result:** passed (D/DP)  
**Acceptance status:** E2-08-AC003 remains partial; no new acceptance ID and no E2-10 fixture credit.

## Comparison

The direct compiled-Pascal `BULLETPR.PAS` probe and production `zoo_e_bullet_tick` callback match across six paths and 132/132 state and logical sound fields:

- `bullet-direct-ricochet`, `bullet-side-down`, and `bullet-side-up` each queue priority 1 with bytes `[249,1]`.
- `bullet-move`, `bullet-water`, and `bullet-blocked` keep priority `-1` and an empty queue.
- The comparison also covers stat count, bullet position and direction, affected neighboring tile elements and colors, the bullet's under-tile state, and `CurrentStatTick`.

The source sound calls are the three first/direct and side-ricochet branches in reconstructed `ELEMENTS.PAS` (`ElementBulletTick`, lines 343, 364, and 374). The production capture invokes the actual `zoo_element_defs[ZOO_E_BULLET].tick_func` callback.

The first focused comparison found a harness setup difference at `up.color`: the Pascal probe seeds its adjacent empty cells with color 112, while the production harness had left the up/down colors at zero. The harness seed was corrected to match the Pascal setup; no game-engine source or behavior was changed. The final direct comparison then passed all six cases and fields.

## Verification

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BulletSoundOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'`
- Engine unit build: exit 0 using `TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS`.
- Direct Pascal compile/run: exit 0 using `TPC.EXE /B /EBIN /UBIN BULLETPR.PAS` and `BIN\BULLETPR.EXE`.
- Runtime compatibility suite: exit 0.
- Pascal/production comparator: exit 0; 6/6 cases, 132/132 fields, and zero unexplained differences.
- Output: `build/pascal-compat-bullet-sound/BULLETPR.OUT`, 800 bytes, SHA-256 `488C049A2E7958581A4926A993CAD84E7C53054624CF1CBA27DF6FCD262EA4A7` (ignored build output; hash recorded, not retained as a repository fixture).
- Production harness: `build/runtime-compatibility/oop_movement.wasm`, 187,975 bytes, SHA-256 `7509A533B7CF43DC98052C493EA2E814305212B6E9FD10C5EF075C11CAC857C1`.
- Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 Clang 18.0.3.

## Instrumentation and boundaries

The clean reconstructed `ELEMENTS.PAS` and production `zoo_elements.c` gameplay routines were not modified. The direct probe invokes the original `ElementDefs[E_BULLET].TickProc(1)` under deterministic per-case board state. The production capture invokes the corresponding LibZoo callback. Only test-harness state capture and the production fixture's adjacent-cell initialization were added. The comparator captures the logical queue; PC speaker output, hardware timing, and physical sound are excluded.

This focused producer comparison reuses the existing direct bullet probe and runtime bullet callback checks. It is supplemental D/DP evidence for AC003. It does not add an acceptance case, change AC003's partial status, or count toward E2-10 or the last completed clean-suite totals.

## Source and fixture hashes

- Clean reconstructed `ELEMENTS.PAS`: `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`
- Production `zoo_elements.c`: `02DB24F38E1EA76383CA0847AFC7D2AD86650FA792999E2691D651EADA030EEF`
- `BULLETPR.PAS`: `B5578729293DABB500AF7375DB8514E041AB69EF48A1B9AE125986A786A36188`
- `compare-bullet-sound.js`: `3076698F00770AF1E21C7267619040F3D5CED58B948D4B9B4FDACFD8BB2D424E`
- `oop_movement.c`: `6C4F2AF0FB6610EA3378E283158FF3F57740F196FC8E6ACCEEB26738004F83F1`
- Runtime runner `run.js`: `9A151EA1FA2B3680C667A7C46CBBEE34D60EB4B8306C51342E6D5760B23FFC4F`
- Pascal runner `verify.ps1`: `F6610B405C865EBF2CFA913819F4BDEFC4B3FB0902458546624EAE4C4622D62A`
- Runtime runner `verify.ps1`: `4C530B93AFA7754184EEB39EE65A0D5E4395E96DE0452BBF18B5D9C9929021D2`

Tested local code commit: `dc42e3ef4df433dda92e7aba8349149c379c499a` (tree `b235c83ae87b1a8661237777c5e591f35e4ec619`). Published mirror: `11da7ae58b371c54fa2959d44708e087a9f620d2` (same tree). Changed implementation and verification files were fetched and hash-verified through the connected GitHub integration. The frozen acceptance inventory remains 54 cases.
