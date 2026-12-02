# E2-02: `.SAV` fixed-header strict-prefix differential

**Date:** 2026-12-02  
**Evidence class:** D+DP  
**Related acceptance cases:** E2-02-AC003, E2-02-AC004, E2-02-AC005  
**Status effect:** supplemental evidence only. The frozen cases and E2-02 remain partial; no acceptance ID or blocker was closed.

## Scope and fixture

Turbo Pascal 5.5 generated `HDSAVE.SAV` by loading the reconstructed source's `DEMO.ZZT`, setting the original `World.Info.IsSave` flag, and calling original `WorldSave`. The 26,465-byte source-produced save has SHA-256 `956ffd4165a10113f2b1c9fb9a396018bfa1eb59c566dffb612285f93eb41f37`.

The runner derived all 512 strict prefixes of its fixed 512-byte save header: lengths 0 through 511. Their total input size was 130,816 bytes. Every staged `P0000.SAV` through `P0511.SAV` was verified byte-for-byte against the corresponding prefix of the source-produced save.

## Direct Pascal operation and controlled setup

Each case ran in its own `SAVHDR.EXE` process. Two independent DOSBox-X sessions each executed all 512 loads through original `WorldCreate -> WorldLoad`; both complete Pascal captures were identical (SHA-256 `91a005b9a747d5aeeeb88e340b4bf1a2dfa8b9c405b3e5bb517181a1100b09cc`). The source-generated header was regenerated in the second session and its hash was unchanged.

The only staged change to reference `GAME.PAS` replaces the `DisplayIOError` modal selection with its post-acknowledgement state (`TextWindowRejected := true; InputKeyPressed := #0`). `WorldLoad`'s 512-byte `BlockRead`, error path, and `WorldUnload` remain compiled from the untouched reference source.

`BoardCreate` leaves eight `Board.Stats[0]` fields uninitialized. The probe explicitly seeds only `StepX`, `StepY`, `P1`-`P3`, `Follower`, `Leader`, and `DataPos` to zero, matching the production harness's zeroed initial state. This prevents allocator-dependent bytes from being mistaken for deterministic loader output; it does not alter the loader or reference gameplay routines.

## Production differential and results

For every prefix, the production harness called shared `zoo_world_load` from the same seeded pre-load state. All cases returned the expected short-header error `ZOO_ERROR_INVAL (-2)`. The Pascal load result and **1,733,120/1,733,120 comparable world, board, stat, and tile fields** matched, with zero unexplained differences.

`World.BoardLen[0]` after the failed load was 319 in Pascal and 327 in LibZoo. This is the private in-memory board-buffer size: LibZoo retains explicit Pascal string-tail metadata. It is excluded from equality under the existing malformed-load comparison rule; external serialized records and file bytes are checked separately. It is not counted as a new compatibility defect.

| Measure | Result |
|---|---:|
| Strict header prefixes | 512/512 |
| Comparable state fields | 1,733,120/1,733,120 |
| Prefix bytes checked against source save | 130,816 |
| Pascal capture repeat | Identical across 2 fresh DOSBox-X sessions |
| Expected production error | `ZOO_ERROR_INVAL (-2)` for all 512 |
| Unexplained differences | 0 |

## Provenance and reproduction

- Local source revision used: `ba7981ee6fbfc829b5665536704ecae74687b514`.
- Reference hash manifest SHA-256: `e9fcbb6ad5557c63cb07d884091d0e76bba22e58f136aaa120f1bcd9e3266538`; untouched `GAME.PAS` SHA-256: `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`.
- Compiler: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; `TURBO.TPL` SHA-256 `98d24b53817139cb83b7f4ed2723de103772af93a43c9e1e9d8d6d01298b6949`). These proprietary files are not included in the repository.
- Emulator: DOSBox-X 2022.09.0, `C:\DOSBox-X\dosbox-x.exe`, SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`.
- Production WASM harness SHA-256: `4bd2164a38d1277d8de24efe9b0ba276a73dd1c6dcb5c31d9ed538351e1f383a`.
- Result: runner exit code 0; all staging output is under ignored `build/`.
- Probe implementation is published as [`kerryhigh/zzt-port` commit `391d0abb1256e0dfbdb10820c63cf173cf60c9b9`](https://github.com/kerryhigh/zzt-port/commit/391d0abb1256e0dfbdb10820c63cf173cf60c9b9); the connected GitHub integration fetched the commit and direct Pascal probe from `main`.

Rebuild the serializer harness and run its existing compatibility checks, then run this differential:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/serializer-compat/verify.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify-sav-header-prefix.ps1 `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable C:/DOSBox-X/dosbox-x.exe `
  -WasmPath build/serializer-compatibility/world_roundtrip.wasm
```

This covers only incomplete `.SAV` headers. Full-world `.ZZT`/`.SAV` truncation and the remaining applicable malformed/trailing `.BRD`/`.HI` classes are still required by E2-02. It adds no E2-10 fixture credit and does not count as a clean-suite run.
