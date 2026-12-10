# E2-08 Player tick cell call-site cross-reference

**Date:** 2026-12-10  
**Classification:** direct compiled Pascal plus direct Pascal/production differential (**D+DP**). No integrated-fixture or blocker-closure credit.  
**Acceptance cases:** reuses completed E2-08-AC004 evidence; no acceptance case was added or changed. E2-08-AC002 remains partial and AC005 remains pending.  
**Source under test:** local revision `da4e549c5354cd06148c1ca2ebb305084d21cfd6`, tree `d12471c70bf6c5af15a58c9d49d170c1e0e72642`; the engine source checkpoint is published as [`70dcdf0072011132126ef8e6be13633688364ba1`](https://github.com/kerryhigh/zzt-port/commit/70dcdf0072011132126ef8e6be13633688364ba1).

## Result

The existing AC004 Player tick probe directly reaches the three frozen cell-output source locations:

- `ELEMENTS.PAS:1333`: energized Player tick redraw.
- `ELEMENTS.PAS:1337`: normal Player reset redraw.
- `ELEMENTS.PAS:1477`: Energizer expiration redraw.

To check that this evidence still applies to the current shared engine, `tools/pascal-compat/verify.ps1 -ElementDrawOnly` was run twice with fresh DOSBox-X sessions. Both compiled-Pascal captures were identical: 3,661 bytes, SHA-256 `4fcc13da1b6b8aaa8adacd4a908631507bdd05066b57531dbf067d261b26066a`. Both current-production comparisons passed, and both runs completed the shared runtime compatibility suite with exit code 0.

The unchanged AC004 route matrix contains 18 cases: all 14 `CurrentTick` residues while energized, both glyph-toggle directions, Energizer expiration with duplicate ordered writes, both normal-reset predicates, and stable normal state. Its recorded direct differential matches all 144 Player state/write fields. The current-source reruns recompiled the reconstructed Pascal engine and compared the current capture against current shared production. The current capture is regenerated under ignored `build/` storage and is not committed.

These results verify the three individual frozen D/DP call-site rows only. The broader cell-output matrix in AC002 and required integrated coverage in AC005 remain open; no E2-10 fixture or acceptance completion is claimed here.

## Oracle intervention

`DRAWPRB.PAS` initializes deterministic Player and world state, assigns selected `CurrentTick` and Energizer values, and replaces only `VideoWriteText` with a capture callback. It calls the original Player tick callback. Production executes the shared Player tick and virtual-cell callback. No Pascal gameplay body is modified, and no host screen, numeric pointer, physical audio, RNG sequence, or allocator outcome is substituted for the compared behavior.

## Source and toolchain

- Reconstructed Pascal `ELEMENTS.PAS`: SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Production `zoo_elements.c`: SHA-256 `507f742c07739db55c8a81ab4b151dd85bbbe828bd7cf16f62740e19f43e9aac`; `zoo_game.c`: `c7015a92de656529f82463128c7e611660578e9e308709e55f03279eb4af5606`.
- Probe `DRAWPRB.PAS`: SHA-256 `0644a43072ceef058e61e333561e1600b864a0745dd2e762b8689a73350c2ba6`; comparator `compare-element-draw.js`: `e5fd021fb05771b6aac0c18d87e5a2e59e8e378ddc11c4dc363719362a108b4f`; production harness `oop_movement.c`: `de15c91c0d7eb38bd5d1b7655164c13d7fdabd4c69e5d2529e133d44e49a18cc`.
- Turbo Pascal 5.5 `TPC.EXE`: SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- DOSBox-X 2022.09.0: `dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Production WASM: 308,720 bytes, SHA-256 `a9411e23820b7dee7d8beb2d3ae7b938c1e07e1fa77416d7465bfa3a0f5d0aca`.
- Runtime/build environment: Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9.

## Reproduction

Run twice:

```powershell
pwsh -NoProfile -File tools/pascal-compat/verify.ps1 `
  -ElementDrawOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

Both runs exited 0, emitted the identical capture hash above, passed the direct D/DP comparator, and passed the shared runtime suite. This focused result does not count as the E2-11 clean-staging verification gate.
