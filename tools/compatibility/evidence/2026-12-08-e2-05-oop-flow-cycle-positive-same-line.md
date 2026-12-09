# E2-05 positive #CYCLE same-line suffix differential

**Acceptance case:** E2-05-AC002 remains partial. This extends the same-line trailing-text probe under the existing command/state matrix; it adds no acceptance ID, integrated-fixture credit, clean-suite credit, or blocker-closure credit.  
**Evidence:** direct compiled Pascal (**D**), direct Pascal/production comparison (**DP**), and shared runtime regression (**P**).

## Cases and result

Two scripts execute #CYCLE 5 #GIVE SCORE 9 and #CYCLE 1 #GIVE SCORE 10 on one line. Direct Pascal sets Cycle to the positive value (5 and 1), leaves Score at 0, and finishes at DataPos=-1. The same-line #GIVE suffix does not execute.

The extended OOP flow corpus compares **21/21 snapshots and 567/567 captured state fields**. Two fresh Turbo Pascal sessions matched the pinned 1,416-byte output, SHA-256 B35241711E8BDBC542026DA9EC2958B08CFF28E1C626EDCBE511CD7CA40536B0. Both production differentials passed, and the shared runtime suite passed twice (exit code 0 each run). Unexplained mismatches: **0**.

    20 5 -1 10 10 0 0 0 0 0 23 0 112 10 0 0 0 0 0 0 0 0 0 1 36 15 0 42
    21 1 -1 10 10 0 0 0 0 0 24 0 112 10 0 0 0 0 0 0 0 0 0 1 36 15 0 42

Cases 18-19 already cover the nonpositive false branch with the same-line suffix; cases 20-21 cover the positive branch. All 4/4 suffix cases compare 108/108 state fields. The branch remains supplemental evidence for AC002 and does not complete its full command/state matrix.

## Oracle and production paths

- OOPFLOW.PAS calls the untouched reconstructed OOP.PAS::OopExecute with a deterministic Object fixture, fixed script bytes, IoTmpBuf initialized, and display output suppressed through a no-op VideoWriteText. No gameplay source, clock, RNG, allocator history, expected result, or hardware output was changed.
- oop_label.c exercises the shared zoo_oop_execute using the same two scripts. The comparator checks all 27 state fields per case and explicitly checks Cycle 5/1, DataPos=-1, P2=0, and Score 0.
- Reference OOP.PAS SHA-256: D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50 (unchanged).
- Direct Pascal output: [2026-12-08-e2-05-oop-flow-cycle-positive-same-line.out](2026-12-08-e2-05-oop-flow-cycle-positive-same-line.out).
- Production capture: build/runtime-compatibility/oop_label.wasm, 94,398 bytes, SHA-256 C5C60157B3F234E2D36A086F0E437C5D01F43E0A286DF7A6DDFA7050EF3CF7FB (generated; not retained in the repository).
- The preceding zero/negative suffix cases are recorded in the [nonpositive same-line evidence](2026-12-08-e2-05-oop-flow-nonpositive-cycle-same-line.md).

## Reproduction

Run twice from the repository root with Turbo Pascal 5.5 and DOSBox-X configured locally:

    powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopFlowOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'

Both focused runs exited 0 and captured 21 direct Pascal rows, compared 567/567 state fields, and ran the shared runtime suite successfully. Toolchain: Borland Turbo Pascal 5.5 (TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909); DOSBox-X 2022.09.0 (SHA-256 B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6); Node.js v22.19.0; Python 3.13.7. The focused production harness used NDK 27.2.12479018 / Clang 18.0.3.
