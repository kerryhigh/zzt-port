# E2-06: `AddStat` heap growth while copying a live stat

**Evidence:** direct compiled Pascal (**D**), direct Pascal/production differential (**DP**), and the production runtime regression suite (**P**). Supplemental evidence for E2-06-AC001 through AC004; those acceptance cases remain partial.

## Result

The focused `STATGROW.PAS` probe calls the reconstructed `WorldCreate` and original `AddStat` routine three times with deterministic 120-byte scripts. The third call copies its template from `Board.Stats[1]`, whose script already lives in the Pascal-managed stat heap. The cumulative script payload is 360 bytes, crossing LibZoo's 256-byte initial arena capacity during the final addition. This exercises heap growth while a source template refers to an existing heap-backed stat.

The capture records the three stat IDs, coordinates, cycle values, `DataLen`/`DataPos`, all 120 script bytes per stat, and the three pairwise data-alias predicates. The direct oracle reports three independent data blocks (`0 0 0` for the alias predicates), and production preserves the same fields and bytes. It compares logical alias relationships; numeric host pointers are not compared.

Two fresh Turbo Pascal 5.5 / DOSBox-X sessions produced identical **1,362-byte** output (SHA-256 `7C4C0A31D1142314AE16D760D18CE4EC105AA183243BA36FACCC880FCAC8339B`). One direct differential matched **382/382 fields**, including all three stats and all three alias relations. The focused production runtime compatibility suite passed (exit 0); there were zero unexplained Pascal/production mismatches.

The first comparator diagnostic used a zero-filled `malloc` stub, which did not model the allocator used by the production runtime harness. The comparator was corrected to use the same controlled WebAssembly allocator, including data-preserving `realloc`; the final focused verification then passed. This was a harness setup correction, not an engine discrepancy.

This single growth trace does not cover the complete E2-06 allocation/free history matrix, all AddStat callers, other heap growth boundaries, removal/cleanup routes, or all alias patterns. It adds no acceptance ID, E2-10 integrated fixture, clean-suite credit, or blocker-closure credit. No shared gameplay implementation was changed for this probe.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -StatHeapGrowthOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Exit code: **0**. The focused verifier compiles the reconstructed Pascal engine and probe, runs two fresh direct Pascal sessions and checks their byte-for-byte repeatability against the pinned output, builds/runs the production capture, compares D/DP fields, and runs the focused runtime suite.

- Turbo Pascal 5.5; `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- DOSBox-X 2022.09.0; `dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9.
- Production capture harness: ignored `build/runtime-compatibility/oop_movement.wasm`, 316,462 bytes, SHA-256 `87FB100E3B20583B4DE140E5B010829699A7B08B2FE056CD96C5DB65B27B6A77`.
- Reconstructed Pascal `GAME.PAS` SHA-256: `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.
- Shared production `zoo_game.c` SHA-256: `55DD4C650FC531D9B29AA4E50C0392F8A6247E3B1567A0D862CEF21CCF510F21`.
- Probe source SHA-256: `946403D38CFF3A444E12BB1C46675530D6CA75907084013BA434BE6C27AA94D8`; production comparator SHA-256: `78449313829EE3CC5B613AC1DA2F49CD23EA0C944F00D7B10E33B3A7AEDFD882`.
- Local checkpoint: `285eb9f18ea35531726750bee89787089bf02106`, tree `7da52280122befef8bc0ccc1a938a5f56b6fd7b0`; published source checkpoint: [`cce5ddbac189c72d482ae5fd26778c451fd4dae1`](https://github.com/kerryhigh/zzt-port/commit/cce5ddbac189c72d482ae5fd26778c451fd4dae1), with the same tree.
- Pinned raw direct-Pascal output: [`2026-12-11-e2-06-stat-heap-growth.out`](2026-12-11-e2-06-stat-heap-growth.out), 1,362 bytes; Git blob `5f5e37aa5db3e7cc52f0391a5f7e414b5b2e33df`.

`STATGROW.PAS` controls the board and script inputs, installs an output-only no-op `VideoWriteText` callback, and calls original `WorldCreate`/`AddStat`. Production executes shared `zoo_stat_add` through the runtime capture harness. The comparison uses a deterministic malloc/realloc/free import with data-preserving reallocation; it does not compare numeric allocation addresses or replace gameplay, RNG, clocks, or audio behavior.
