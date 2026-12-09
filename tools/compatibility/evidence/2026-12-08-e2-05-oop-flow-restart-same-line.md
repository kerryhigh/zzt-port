# E2-05 AC002: same-line suffix after `#RESTART`

## Result

The direct compiled-Pascal probe and production differential agree for `#RESTART #GIVE SCORE 14`. After the interpreter reaches its instruction cap, the final checkpoint is Cycle 3, DataPos 0, Health 10, and Score 0. The same-line `#GIVE` does not execute. This adds route evidence to the existing frozen `E2-05-BR-OOP-0699` source branch at `OOP.PAS:699`; it does not add an acceptance ID or complete AC002.

The focused suite now contains 25 snapshots and compares 675 state fields per run. Three fresh focused runs matched 25/25 snapshots and 675/675 fields each; the pinned Pascal output is byte-identical across sessions. The shared production runtime suite passed all three runs. For the eight same-line suffix routes now exercised across `#CYCLE`, `#END`, `#ENDGAME`, `#IDLE`, and `#RESTART`, all 8/8 cases and 216/216 fields per run matched.

## Evidence classification and method

- **D:** Turbo Pascal 5.5 compiled the reconstructed `OOP.PAS` and the `OOPFLOW.PAS` probe called the original `OopExecute` routine.
- **DP:** `compare-oop-flow.js` compared captured Pascal state with the production `zoo_oop_execute` path. The fresh run reported 25/25 snapshots and 675/675 state fields matched.
- **P:** the shared production runtime-compatibility suite passed, exit code 0.
- Oracle interventions were limited to deterministic fixture setup, `IoTmpBuf` initialization, and `VideoWriteText` display suppression. Pascal gameplay semantics, clock, RNG, allocator, and hardware output were not changed or replaced.

## Reproduction

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopFlowOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`), Node v22.19.0, and Python 3.13.7.

## Pinned oracle and production capture

- Raw Pascal capture: [`2026-12-08-e2-05-oop-flow-restart-same-line.out`](2026-12-08-e2-05-oop-flow-restart-same-line.out), 1,686 bytes, SHA-256 `01265FD5AFA18B784DEB82B5FBEFBF2FDC6A6D9F07209E5026B20556378E8B85`.
- Probe: `tools/pascal-compat/OOPFLOW.PAS`.
- Comparator: `tools/pascal-compat/compare-oop-flow.js`.
- Production capture: ignored build output `build/runtime-compatibility/oop_label.wasm`, 96,906 bytes, SHA-256 `D10279298B0A2DC3DD3A2E7DB9796CC006C20A68FCFD72E3C737E69810E26C17`.
- Reconstructed Pascal source: `third_party/reconstruction-of-zzt/SRC/OOP.PAS`, SHA-256 `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`.
- Production interpreter source: `third_party/libzoo/src/libzoo/zoo_oop.c`, SHA-256 `25C4EA0B5865ED67D6B8A78032A47CDE138D932C623BD5FDD6EFB0C35971211F`.
- Source/test checkpoint: local `18882fd57884a0c9520e8fbde21c8a62482a6e8e`, published as [`bea37f6c79714a1df7b6705a79b80f20648a9bac`](https://github.com/kerryhigh/zzt-port/commit/bea37f6c79714a1df7b6705a79b80f20648a9bac).

This supplemental result contributes no integrated replay, clean-suite, acceptance-case closure, or blocker closure credit. E2-05 remains open and E2-05-AC002 remains partial.
