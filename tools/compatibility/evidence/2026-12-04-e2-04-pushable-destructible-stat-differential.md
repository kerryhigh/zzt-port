# E2-04 pushable destructible-stat route: direct Pascal differential

Date: 2026-12-04 local (2026-12-05 UTC)  
Result: **13/13 routes and 806/806 fields matched in two focused runs; E2-04 remains partial**

## Route exercised

The thirteenth `PUSHTCH` route pushes a Boulder east into an active Bullet stat. The direct Pascal setup declares `Board.StatCount = 1`, places `E_BULLET` at `(12,10)`, and sets its under-tile to Empty with color `$70`. The original Boulder touch callback reaches `ElementPushablePush`, takes the true destructible-target path at `ELEMENTS.PAS:907`, removes the Bullet through `BoardDamageTile` / `DamageStat` / `RemoveStat`, restores its under-tile, and advances the Boulder into that cell.

The twelve previous routes are retained unchanged. Open walkable targets exercise the false side of the condition; this active Bullet route exercises the true side and its stat-removal, sound, tile, and draw effects. The comparison records the player and delta, the five horizontal tile element/color pairs, `(11,11)`, `StatCount`, the first two non-player stat positions and step vectors, sound priority/play state/length/all 16 bytes, and four ordered video writes: 62 fields per route.

## Verification evidence

Two fresh focused invocations of the command below passed. Each compiled and ran the direct Turbo Pascal probe, ran the shared runtime compatibility suite (exit 0), and compared the production capture against Pascal. The runs matched **13/13 routes and 806/806 fields**, with **0 unexplained mismatches**. The exact raw output is 2,337 bytes, SHA-256 `D6FC94F8A99195D97E8BC54FD6772EE9A4B383A8EBC877F7442B8F23B60E9FC4`; it is pinned in `PUSHTCH.EXPECTED` and retained in the adjacent `.out` file. The evidence `.out` is marked non-text in `.gitattributes`, and its exact 2,337-byte Git blob has SHA-1 `27f751bb57538ba63d0137cce1170f6702ca5556`. The two successful runs produced byte-identical output.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PushableTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The production WASM capture was 277,285 bytes, SHA-256 `109B96780188796957643E29461541ACAEBD060C005905B61B3B6DED74C525BA`. The comparator calls the real shared Boulder `TouchProc` and engine movement/damage routines; it does not substitute a behavior model.

Toolchain: Borland Turbo Pascal 5.5 and DOSBox-X 2022.09.0 (external, not redistributed); Node 22.19.0; Python 3.13.7. The WASM comparison uses the existing controlled allocator from the focused probe.

## Oracle setup and limits

The reconstructed Pascal gameplay source `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS` was not edited (SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`), and the production gameplay source `third_party/libzoo/src/libzoo/zoo_elements.c` was not edited (SHA-256 `4EEFE794F77C28219EBE4090E39B2BA61173B514808351DF88B465E5D3894747`). Oracle instrumentation only initializes a fixed board/stat setup and captures `VideoWriteText`; production receives equivalent state and capture hooks. There are no RNG, clock, filesystem, or semantic substitutions in this route.

During harness construction, an initial production run exposed a one-entry-short delta tape, and the first Pascal fixture omitted `Board.StatCount = 1`. Both were corrected before the two passing runs. The mismatches were probe setup defects; no engine change was made.

This adds evidence to the existing frozen E2-04 branch row; it creates no acceptance ID, adds no integrated replay fixture, and closes no release blocker. Other destructible target types, broader stat alias/reordering layouts, and full game-loop interactions remain unverified.
