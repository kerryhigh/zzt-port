# E2-08-AC003 supplemental Bomb-touch sound producer evidence

**Date:** 2026-11-29  
**Result:** passed (D/DP)  
**Acceptance status:** E2-08-AC003 remains partial; no new acceptance ID and no E2-10 fixture credit.

## Comparison

The compiled reconstructed Pascal `ElementBombTouch` activation path and the production `zoo_e_bomb_touch` callback match for the controlled `P1=0` case. Both set the bomb fuse to 9, retain the bomb tile and color, set the `Bomb activated!` message and 40-tick message stat, preserve touch deltas `(1,0)`, and queue priority 4 with bytes `[48,1,53,1,64,1,69,1,80,1]`. The differential compares 22 values: fuse, tile element/color, message length, stat count and timer stat fields, sound priority/length, all ten sound bytes, and both deltas.

The direct Pascal probe also runs pushable and blocked bomb-touch branches. The production runtime harness checks those two branches as production regressions, but this focused D/DP comparator covers only the activation branch. It does not advance the sound timer or compare PC-speaker output.

## Verification

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BombTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'`
- Engine unit build: exit 0 using `TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS`.
- Direct Pascal compile/run: exit 0; one focused producer session using `TPC.EXE /B /EBIN /UBIN BOMBPRB.PAS` and `BIN\BOMBPRB.EXE`.
- Runtime compatibility suite: exit 0.
- Pascal/production comparator: exit 0; 1/1 activation cases and 22/22 fields matched; unexplained differences: 0.
- Output: `build/pascal-compat-bomb-touch/BOMB.OUT`, 542 bytes, SHA-256 `8396E1B20F655688951AF1E9695F685586551B8902EBB819197DAEA735CECC3A` (ignored build output; hash recorded, not retained as a repository fixture).
- Production harness: `build/runtime-compatibility/oop_movement.wasm`, 184,021 bytes, SHA-256 `4B2C9D05E3207FDC7B1E3D607A704356C58E7E78EC0307B47C0D8BAAEFE34C33`.
- Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node v22.19.0; Python 3.13.7.

## Instrumentation and boundaries

The clean reconstructed `ELEMENTS.PAS` and production `zoo_elements.c` gameplay routines were not changed. The focused runner copies source into ignored build staging, builds the Pascal units, compiles the probe, and calls the original `ElementDefs[E_BOMB].TouchProc`. The production capture invokes the actual `zoo_element_defs[ZOO_E_BOMB].touch_func`; only result capture was added to the compatibility harness. The two probes use equivalent fixed bomb, player, timer-duration, and sound-priority state. No Pascal gameplay semantics were patched.

The comparator covers the activation producer branch. The probe's push/blocked rows and the production runtime assertions are useful separate evidence but receive no D/DP field-comparison count here. Duration progression, stop boundaries, other gameplay sound producers, and cross-producer ordering remain open under AC003. This focused result is supplemental and is excluded from the last completed clean-suite totals and the integrated replay count.

## Source and fixture hashes

- Clean reconstructed `ELEMENTS.PAS`: `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`
- Production `zoo_elements.c`: `02DB24F38E1EA76383CA0847AFC7D2AD86650FA792999E2691D651EADA030EEF`
- `BOMBPRB.PAS`: `A8E10FC8CC92C6831EF84C1140A8B0F6574A1F078FD4A7619197C88C4FADFC4A`
- `compare-bomb-touch.js`: `C6F21E5A1F0D08D6D8D1D8F5AEC3EB959752A61846A10A2045F01D254717CD5B`
- `oop_movement.c`: `3E9BBAD9E3769D9DA765179900B0AB60B3DB3453BB6BE315F7192A6594968EEC`
- Runtime runner `run.js`: `85B28660AB220B3BEB6778C68C8FC1F6058D9CA65D633E25DB9F0D284CBBFCF3`
- Pascal runner `verify.ps1`: `AD8CCD1160A8FFBA8A0DEA21FFD9A3AAA335237F545C7EA3CF1873C7E697B814`
- Runtime runner `verify.ps1`: `75DBBD7DCD7E66DC4EBFA356EA27AB21D0612A2A2070A0CA99AE927E0F99EDE4`

Tested local source commit: `9d4eb3d7cb7d477051d424ca6d0494fddfe0ffe2` (tree `6d211e29b95e3e745b62347d9e4cf29ae0278b84`). Published mirror: `c20c3569b9ecd643b9669cadc25a884ad67161c0` (same tree). The public commit and probe file were verified through the connected GitHub integration. The frozen acceptance inventory remains 54 cases.
