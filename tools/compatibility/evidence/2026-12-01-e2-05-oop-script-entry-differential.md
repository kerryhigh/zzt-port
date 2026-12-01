# E2-05 OOP script-entry direct differential

**Result:** five direct compiled-Turbo-Pascal `OopExecute` cases matched the production interpreter across **55/55 fields**. The cases cover object-header skipping, `/` and `?` directional prefixes, successful movement into a walkable tile, cursor handling for CR versus trailing text, and empty `#` command skipping. This adds route evidence to nine existing frozen `E2-05-BR-OOP-*` rows; it creates no acceptance IDs, integrated fixtures, or blocker closure.

## Compared fields and limits

Each row records case ID, the cursor passed to `OopExecute`, stat cycle and coordinates, source and east-destination element/color bytes, and the executing stat's Under element/color bytes. The Pascal output is pinned at [`2026-12-01-e2-05-oop-script-entry.out`](2026-12-01-e2-05-oop-script-entry.out), 157 bytes, SHA-256 `817ecc1b080ce1f2f8ec13f8f20fced7de762fb1fd00256807a477f5a50fc07e`.

The five direct rows are:

| Case | Script purpose | Output fields (in comparator order) |
|---:|---|---|
| 1 | Skip `@SENDER`, then execute `#CYCLE 9` | `1 -1 9 10 10 36 42 0 112 0 112` |
| 2 | `/EAST` into an Empty tile | `2 6 3 11 10 0 112 36 10 0 112` |
| 3 | `?EAST` into an Empty tile | `3 6 3 11 10 0 112 36 10 0 112` |
| 4 | `?EAST #CYCLE 9` stops at the trailing space | `4 5 3 11 10 0 112 36 10 0 112` |
| 5 | Skip an empty `#` command and execute `#CYCLE 9` | `5 -1 9 10 10 36 42 0 112 0 112` |

## Oracle and production setup

`OOPENT.PAS` compiles against a fresh reconstruction build with Turbo Pascal 5.5 and runs under DOSBox-X 2026.10.01. The probe calls the original public `OopExecute`; it does not add or patch reference gameplay semantics. It creates one object stat at `(10,10)`, puts Empty at `(11,10)`, initializes the stat's Under tile to Empty/color `0x70`, uses deterministic scripts and `TickSpeed=4`, and assigns `VideoWriteText` to an empty callback to suppress display writes. The tested routes do not call RNG, audio hardware, or clock services.

The production comparator invokes the actual shared `zoo_oop_execute` interpreter in `oop_label.wasm`; its harness uses the extracted production `zoo_stat_move` implementation for movement and a no-op sidebar callback. The production capture is 69,762 bytes, SHA-256 `6150ff6e2d5e9e2d5fb48f9fb63d218c628a86b19047776ab2395e864302ca1d`. Only deterministic external environment imports are stubbed. It matched all 11 fields in every row.

The source route mapping is S evidence associated with the D/DP outputs. `/EAST` enters the source assignment that sets local `repeatInsNextTick`; a successful move later clears that local, so its transient value is not emitted by this probe. The `if not Walkable` side of the nested push condition is also not covered: all directional cases use an Empty destination. The two `OopReadChar` outcomes at `OOP.PAS:590` are distinguished by CR in cases 2/3 and a trailing space in case 4. The comparator does not infer numeric host pointer equality.

## Reproduction

From the repository root, with Turbo Pascal 5.5 staged at `build/pascal-compat-run/Z` and DOSBox-X 2026.10.01 available:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -OopScriptEntryOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable 'C:\path\to\dosbox-x.exe'
```

The focused mode compiles and runs the Pascal engine/probe, invokes the existing production runtime suite, and runs `compare-oop-script-entry.js`. The comparison result was **5/5 cases, 55/55 fields, zero mismatches**. No clean full Pascal suite or integrated replay rerun is claimed by this focused result.

## Tested revision and toolchain

The probe and comparator were verified after commit `234c8c36c8224cbe9b48bc632077c1cd20206274` (tree `10738741aad49811101e0b9bd712a81522efb16a`). The untouched `OOP.PAS` source hash is `d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`. Toolchain: Turbo Pascal 5.5, `TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; DOSBox-X 2026.10.01 executable SHA-256 `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`; Android NDK 27.2.12479018 / Clang 18.0.3; Node `v22.19.0`; Python 3.13.7. Compiler and emulator binaries remain external to the repository.

