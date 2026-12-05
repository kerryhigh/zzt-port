# E2-05 signed-looking and overflow OOP counter values

**Evidence:** direct compiled Pascal (**D**), Pascal/production differential (**DP**), and shared production regression (**P**). This supplements frozen `E2-05-ROUTINE-OOP-OOPREADVALUE`, `E2-05-BR-OOP-0679`, and `E2-05-AC002`; it adds no acceptance ID, integrated-replay credit, clean-suite credit, or blocker closure.

## Result

The four real `OopExecute` scripts cover `#GIVE` and `#TAKE` with a leading minus sign (`-5`) and with `32768`, the first value above a signed 16-bit Integer. Each is followed by `#CYCLE 5` on the next line. Across the initial pinned run and the post-inventory rerun, four fresh DOSBox-X sessions produced identical 124-byte output (SHA-256 `3DE057F0870E41FEF0C79E77766C709393ED5990B2CD0A7260CC2D6CA2F29EEB`). Both production comparisons matched **4/4 routes and 44/44 captured fields**. The shared runtime compatibility suite passed **2/2** runs. Unexplained Pascal/production mismatches: **0**.

```text
1 91 92 93 94 95 96 5 -1 25 5
2 91 92 93 94 95 96 5 -1 25 5
3 91 92 93 94 95 96 5 -1 28 5
4 91 92 93 94 95 96 5 -1 28 5
```

Each row contains case, Health, Ammo, Gems, Torches, Score, BoardTimeSec, Cycle, DataPos, DataLen, and final OopValue. All six seeded counters stay at 91 through 96; the next-line cycle command runs; the final `OopValue` is 5 because `#CYCLE 5` replaces the parser value before the final capture. The sign and overflow route's intermediate value is not inferred from this final-state capture. The existing direct parser matrix separately compares `OopReadValue` inputs including `-9` and `32768`; this probe adds the command-level effects and control flow.

Raw Pascal output is retained at [`2026-12-05-e2-05-oop-value-edge.out`](2026-12-05-e2-05-oop-value-edge.out).

## Oracle, production, and interventions

- The direct probe is [`tools/pascal-compat/OOPGIVX.PAS`](../../pascal-compat/OOPGIVX.PAS). It compiles the untouched reconstructed engine and calls real `OopExecute` with `Board.Stats[1].DataPos` by reference. It seeds one Object stat, six counters, and four fixed script strings. `VideoWriteText` is a no-op to suppress display writes and `IoTmpBuf` is initialized; no Pascal gameplay semantics, expected bytes, RNG, clock, or hardware sound behavior are modified.
- The existing `OOPPARSE.PAS` / `compare-oop-parser.js` matrix covers 524 `OopReadValue` inputs with direct Pascal/production value and cursor comparison. The related source is `OOP.PAS:81-104`; the counter update condition is `OOP.PAS:679`.
- Production capture: `tools/runtime-compat/oop_label.c::run_oop_value_edge_capture_checks`; differential: [`tools/pascal-compat/compare-oop-value-edge.js`](../../pascal-compat/compare-oop-value-edge.js). The comparison calls the shared `zoo_oop_execute` implementation.
- The passing **P** run invoked the full shared-runtime regression script. This focused result does not count as an E2-11 clean-staging run or an E2-10 integrated replay fixture.

Reproduce from the repository root with the licensed local Turbo Pascal 5.5 toolchain and DOSBox-X:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\pascal-compat\verify.ps1 -OopValueEdgeOnly -PascalToolchain 'build\pascal-compat-verification' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Both final focused verifier commands exited 0. The initial oracle-capture invocation also ran the direct program twice and confirmed repeatable bytes, then stopped at the expected missing-pinned-oracle guard. Those direct bytes were reviewed and pinned before the passing runs; this setup step was not counted as a behavior failure or used to alter expected values to match production.

## Reproduction artifacts

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| Raw direct Pascal output | 124 | `3DE057F0870E41FEF0C79E77766C709393ED5990B2CD0A7260CC2D6CA2F29EEB` |
| `tools/pascal-compat/OOPGIVX.PAS` | 1,610 | `42A62B35781E1D8B45E5F6BAF7E33B7C29EA557E251FAAAE707966C2F1709CB7` |
| `tools/pascal-compat/compare-oop-value-edge.js` | 2,027 | `C9D6A7F75F0BEE29C4892EE3FD377870759B7D7F1833E98969BB82C93160507F` |
| `tools/pascal-compat/verify.ps1` | 587,894 | `9BCBF44519715E751E2AAF85288D7C732C7769AEBD9A9E543D58F4D2768CBFF5` |
| `tools/runtime-compat/oop_label.c` | 129,834 | `5F468F4D5B648C2C8762BCCE8743FE05175BD4687513515A29779AD1DFDE6DB0` |
| Production `oop_label.wasm` | 85,818 | `FFFEA21A14E81B9BA970B9D4A9BBCF779498621FDB219F9E105551CB7E53BB71` |

Toolchain: Borland Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909` (proprietary and not redistributed); DOSBox-X 2022.09.0 SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node.js v22.19.0; Python 3.13.7.

Tested source commit `d7dbd606e81f9af1ececaa632d24f5f38c59ab5c`, tree `20ceb91603b252c69b23a487d6156dcb5e637dfc`. Published through the connected GitHub integration as [commit `067da20b7ac1d1788d52ef0d4f8f06bb58ee81f6`](https://github.com/kerryhigh/zzt-port/commit/067da20b7ac1d1788d52ef0d4f8f06bb58ee81f6), with the same tree and mapped parent `7aa2501a165193ae6a1dbd8647ab1e2487abc589`.

This supplements existing numeric parser and OOP counter routes only. The full per-command parser/state matrix, combined parser/lock/recursion/termination cases, and other E2-05-AC002 requirements remain open; AC002 remains partial.
