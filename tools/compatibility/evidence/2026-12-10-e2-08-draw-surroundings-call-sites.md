# E2-08: DrawPlayerSurroundings BoardDrawTile call sites

**Acceptance cases:** subordinate inventory IDs `E2-08-DRAW-ELEMENTS-1291` and `E2-08-DRAW-ELEMENTS-1298`; top-level AC002 remains partial and AC005 remains pending.  
**Evidence:** D + DP, with source-mapped call-site attribution.  
**Verification date:** 2026-12-10.  
**Production source revision:** local commit `68f6e583c719c0029692c0b477bbe63a72556390`, tree `34b2474066b1b4c9ddcfc9dc2fd62543df8216f3`.

## Scope and controlled setup

This reuses the frozen seven-seed `DrawPlayerSurroundings(30, 12, 1)` fixture. The player is at (30,12), one Empty tile is at (31,12), and all other cells are Solid. The direct Pascal probe captures ordered `VideoWriteText` events without changing reference gameplay routines. The Empty tile takes the bomb-phase branch that changes it to Breakable and calls `BoardDrawTile` at `ELEMENTS.PAS:1291`; the loop then calls the unconditional `BoardDrawTile` at `ELEMENTS.PAS:1298`. Each seed produces 247 loop writes plus that additional Empty-cell write. Source attribution follows the reconstructed Pascal control flow and controlled element setup; the capture does not add call-site tags or branch hooks.

The direct Pascal run was repeated in two fresh DOSBox-X sessions. Both output files repeated byte-for-byte. The reference gameplay sources remained untouched: `ELEMENTS.PAS` SHA-256 `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`; `GAME.PAS` SHA-256 `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`. The preserved reference revision and hashes are listed in [`reference_source_hashes.sha256`](../reference_source_hashes.sha256).

## Results

- `DRAWRNG.OUT`: 279 bytes, SHA-256 `67d816ab231ac99d29df8ebc467da6b29d2e17cef3d59701c4f700aee85e1005`; retained as [`draw-surroundings-rng.out`](2026-12-10-e2-08-draw-surroundings-rng.out).
- `DRAWCEL.OUT`: 21,992 bytes, SHA-256 `ab2a9ba4641b9671d9e26a742a300e5c90568c827db0f134640b13c05cdd2f6d`; retained as [`draw-surroundings-cells.out`](2026-12-10-e2-08-draw-surroundings-cells.out).
- Current production capture `oop_movement.wasm`: 300,479 bytes, SHA-256 `e36d90fa8f010b0ef8a02ffc89aa95cacd39fef8e7bd5bf77b1e96656a5ac3a4`.
- Current production `zoo_elements.c` SHA-256: `507f742c07739db55c8a81ab4b151dd85bbbe828bd7cf16f62740e19f43e9aac`.
- Direct Pascal/production comparison passed **7/7 cases**: all **1,736 ordered cell events / 6,958 event fields** and the separate **77/77 RNG and final-tile fields** matched. Combined comparable fields: **7,035/7,035**.
- The production runtime compatibility suite passed, exit code 0. This focused work earns no integrated replay fixture, clean E2-11 suite, AC005 completion, or blocker closure credit.

## Reproduction

With Turbo Pascal 5.5 staged locally at `build/pascal-compat-run/Z` and DOSBox-X 2022.09.0 at `C:\DOSBox-X\dosbox-x.exe`:

```powershell
./tools/pascal-compat/verify.ps1 `
  -DrawSurroundingsRngOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The focused path compiles the reconstructed Pascal engine and probe, runs the compiled probe twice, checks raw-output repeatability, rebuilds the production runtime harnesses, and runs `compare-draw-surroundings-rng.js`. The external compiler/runtime binaries are not included in the repository. Tool versions used: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`), DOSBox-X 2022.09.0 (executable SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`), Node.js v22.19.0, Python 3.13.7, and PowerShell 7.6.9.

## Remaining limits

This verifies only the captured `DrawPlayerSurroundings` output slice and the two source-mapped draw statements. Other branches in the routine, the remaining board drawing callers, text-window and message output, integrated gameplay behavior, and authentic DOS executable comparisons remain open. The parent E2-08 acceptance cases retain their prior status.
