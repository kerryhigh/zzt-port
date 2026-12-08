# E2-05 AC002: locked self-label dispatch within the OOP command cap

Date: 2026-12-08 UTC  
Status: supplemental direct-Pascal/production evidence; AC002 remains partial and E2-05 remains open.  
Evidence class: D+DP, with the shared production runtime compatibility suite (P).

## Case and result

The 15-case `OOPFLOW.PAS` probe extends the unlocked self-label loop with a locked-object interaction. Its script begins with `#LOCK`, then defines `:LOOP` and repeatedly executes `#GIVE SCORE 1` and `#SEND LOOP`. The two calls pass `Board.Stats[1].DataPos` by reference to the original and production `OopExecute` implementations.

The reconstructed Pascal `OOP.PAS:508` accepts a positive object-to-self send even when `P2=1`; lock state is respected for other targets. The direct trace keeps `P2=1`, reaches `DataPos=5` and Score 16 on the first call, then `DataPos=26` and Score 33 on the second. `#LOCK` consumes the first command in the initial 33-command budget. The self-send continues through the label while the object stays locked.

Two complete focused runs passed. Each matched **15/15 cases and 405/405 captured fields**, with **2/2 direct-Pascal sessions, 2/2 production comparisons, and 2/2 shared runtime suites**. Both outputs matched the pinned direct-Pascal snapshot, SHA-256 `7B85012DCF9B6A3A052CA999026B1CE1B8ADC276D5903495D6640A5F2427D90A`. The original thirteen unlocked-flow rows are unchanged from the prior pin.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopFlowOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

Run the command twice. Both invocations exited 0. Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node.js v22.19.0; Python 3.13.7. Reconstructed `OOP.PAS` SHA-256: `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`. Production comparison module `oop_label.wasm` SHA-256: `2644DE629940E2ED04C4531AB5BC58EC189D2D76ECADEB453F7CF51B17C35928`.

The only oracle intervention was deterministic fixture setup and display suppression. The preserved Pascal gameplay source was untouched; production runs real `zoo_oop_execute`, with its sidebar callback initialized to the deterministic no-op used by the flow probe. No clock, RNG, allocator, sound, or integrated-game-loop behavior is claimed.

This adds no acceptance ID, integrated fixture, clean-suite credit, or blocker-closure credit. It covers one already-required AC002 lock/termination interaction; the complete OOP command-state and compound-interaction matrix remains outstanding.
