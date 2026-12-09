# E2-05 AC002: locked conditional self-label flow

## Result

The added case exercises one combined `OopExecute` path: `#SET READY`, `#LOCK`, a `:LOOP` label, `#GIVE SCORE 1`, `#IF READY #SEND TURN`, `#END`, `:TURN`, `#CLEAR READY`, and `#SEND LOOP`. The first pass sends to `TURN`, clears the flag, and loops. The next conditional is false, so `#END` terminates the script.

Two fresh Turbo Pascal 5.5 captures repeated byte-for-byte: 30 rows, 2,030 bytes, SHA-256 `1DEBB544E56766B5F788FE11507ED996BDF5562117EF00D8792FFF3DCAD5289E`. The new row 30 records Cycle=3, DataPos=-1, P2=1, and Score=2. The Pascal probe also exits with failure if `READY` remains set after execution.

Two focused verifier runs passed. Each direct comparison matched 30/30 snapshots and 810/810 state fields. The shared production runtime compatibility suite passed 2/2 runs, both exit code 0. The frozen acceptance inventory remains 58 cases; this is supplemental evidence only, adds no acceptance ID or E2-10 fixture, and gives no E2-11 clean-suite credit. E2-05-AC002 remains partial and E2-05 remains open.

## Evidence classification and method

- **D:** Borland Turbo Pascal 5.5 compiled the direct probe, which called the real reconstructed Pascal `OopExecute` routine. Two independent captures matched the pinned output bytes.
- **DP:** `compare-oop-flow.js` compared the direct Pascal rows against the shared production `zoo_oop_execute` path. Each of two invocations matched 30 snapshots and 810 state fields. The final state of case 30 satisfies Cycle=3, DataPos=-1, P2=1, Score=2.
- **P:** the production runtime compatibility suite passed twice. This is a focused regression run, not a full clean verification suite.
- Oracle interventions were deterministic fixture setup, temporary text-buffer initialization, and a no-op `VideoWriteText` capture hook. The reconstructed `OOP.PAS` gameplay semantics were unchanged. No clock, RNG, allocator-order, or physical-output substitution was used.
- The raw result is kept in [`2026-12-09-e2-05-oop-flow-compound-lock-loop.out`](2026-12-09-e2-05-oop-flow-compound-lock-loop.out). The machine-readable run record is [`supplemental_verification_records.json`](../supplemental_verification_records.json).

## Reproduction

Run twice from the repository root; both invocations exited 0:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopFlowOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`), Android NDK 27.2.12479018 / Clang 18.0.3, Node v22.19.0, and Python 3.13.7.

## Source and fixture provenance

- Reconstructed Pascal reference `third_party/reconstruction-of-zzt/SRC/OOP.PAS`: SHA-256 `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50` (unchanged).
- Shared production OOP source `third_party/libzoo/src/libzoo/zoo_oop.c`: SHA-256 `25C4EA0B5865ED67D6B8A78032A47CDE138D932C623BD5FDD6EFB0C35971211F` (unchanged).
- Frozen acceptance inventory: SHA-256 `F5A3E7DF550A239A6AC730125C7561070C97183C72D889395BFD8C440E30D551` (unchanged).
- Generated production OOP WebAssembly harness: 100,055 bytes, SHA-256 `503778B38126143D5F432ACB74F0B3B196A5786FA787EB7CFA6AA5750CFBA256` (ignored build artifact).
- The verified source is local commit `737f9bc80496918eab610f1787c9b495184fd9b6`, published with the same tree as [GitHub commit `badb15a20127a6f61007db8aab1e0c56218567b3`](https://github.com/kerryhigh/zzt-port/commit/badb15a20127a6f61007db8aab1e0c56218567b3).
