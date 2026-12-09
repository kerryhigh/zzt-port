# E2-05 AC002: `#CYCLE` integer and `Val` boundaries

## Result

Four command-level boundary routes match direct compiled Pascal and production:

| Script | Pascal integer result | Cycle after | DataPos after |
|---|---:|---:|---:|
| `#CYCLE 32767` | 32767 | 32767 | -1 |
| `#CYCLE 32768` | -32768 (low-word wrap) | 3 (unchanged) | -1 |
| `#CYCLE 65537` | 1 (low-word wrap) | 1 | -1 |
| `#CYCLE 2147483648` | 0 (`Val` overflow; error code ignored) | 3 (unchanged) | -1 |

The direct probe calls the reconstructed Pascal `OopExecute`; the production comparator calls `zoo_oop_execute`. Two fresh focused runs matched the complete 29-snapshot OOP flow corpus and 783/783 state fields per run. The raw Pascal output repeated byte-identically. The shared runtime suite passed both runs. The four new boundary routes contributed 4/4 cases and 108/108 state fields per run.

This covers true and false outcomes of the existing `OOP.PAS:779` `OopValue > 0` branch after Pascal `Integer` conversion. It adds no acceptance ID or blocker closure; E2-05-AC002 remains partial and the frozen inventory remains 58 cases.

## Evidence classification and method

- **D:** Turbo Pascal 5.5 compiled the reconstructed `OOP.PAS`; `OOPFLOW.PAS` invoked the real `OopExecute` routine.
- **DP:** `compare-oop-flow.js` compared the Pascal state captures against the production `zoo_oop_execute` path. Both runs matched 29/29 snapshots and 783/783 state fields.
- **P:** the shared runtime compatibility suite passed twice, exit code 0.
- The first capture-only invocation established the new raw-output pin and stopped because that pin did not yet exist. It is not counted as a comparison or successful verification run. The two counted runs occurred after the captured bytes were pinned.
- Oracle interventions were limited to deterministic fixture setup, `IoTmpBuf` initialization, and `VideoWriteText` display suppression. Pascal gameplay semantics, clock, RNG, allocator, and hardware output were not changed or replaced.

## Reproduction

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopFlowOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`), Node v22.19.0, and Python 3.13.7.

## Pinned artifacts and revisions

- Raw Pascal capture: [`2026-12-08-e2-05-oop-cycle-value-boundaries.out`](2026-12-08-e2-05-oop-cycle-value-boundaries.out), 1,962 bytes, SHA-256 `5FFAEEBB78DF4EE8704DAAA0B5A986DA49452EAA1610BE3E88F3328AEFC4FD09`.
- Direct probe: `tools/pascal-compat/OOPFLOW.PAS`; comparator: `tools/pascal-compat/compare-oop-flow.js`.
- Production capture: ignored build output `build/runtime-compatibility/oop_label.wasm`, 99,364 bytes, SHA-256 `510893C99C381803AB3112C190B5275F39D727E748D50BEA9DA1BD5BB226EDF0`.
- Reconstructed Pascal: `third_party/reconstruction-of-zzt/SRC/OOP.PAS`, SHA-256 `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`.
- Production OOP interpreter: `third_party/libzoo/src/libzoo/zoo_oop.c`, SHA-256 `25C4EA0B5865ED67D6B8A78032A47CDE138D932C623BD5FDD6EFB0C35971211F`.
- Source/test checkpoint: local `24ab6b1ffaa5f6671f6290e767d646daf1823df6`, published as [`f7a1e2de7a3eb964bccfb7095ce2fb2b26c4ca30`](https://github.com/kerryhigh/zzt-port/commit/f7a1e2de7a3eb964bccfb7095ce2fb2b26c4ca30).
