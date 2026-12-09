# E2-05 same-line #CYCLE suffix differential

**Acceptance case:** E2-05-AC002 remains partial. This extends the already-covered false branch at OOP.PAS:779; it adds no acceptance ID, integrated-fixture credit, clean-suite credit, or blocker-closure credit.  
**Evidence:** direct compiled Pascal (**D**), direct Pascal/production comparison (**DP**), and shared runtime regression (**P**).

## Cases and result

The two added scripts execute `#CYCLE 0 #GIVE SCORE 7` and `#CYCLE -5 #GIVE SCORE 8` on one line. The direct Pascal output shows Score remains 0 in both cases. `OopReadValue` accepts decimal digits only, so the sign-prefixed `-5` produces no digits and sets `OopValue=-1`; it is not a parsed negative number. The same-line suffix does not produce a #GIVE effect. Cases 18 and 19 also retain Cycle 3 and finish at DataPos=-1.

The full OOP flow corpus now compares **19/19 snapshots and 513/513 captured state fields**. Two fresh Turbo Pascal sessions produced byte-identical 1,280-byte output, SHA-256 444278C3E54979C36B6CF26D10AB0F0E084B0ADB841296244141ADF1DAD24AFD. The direct differential passed twice, and the shared runtime suite passed twice (exit code 0 each run). Unexplained mismatches: **0**.

    18 3 -1 10 10 0 0 0 0 0 23 0 112 10 0 0 0 0 0 0 0 0 0 1 36 15 0 42
    19 3 -1 10 10 0 0 0 0 0 24 0 112 10 0 0 0 0 0 0 0 0 0 1 36 15 0 42

## Corrected comparator expectation

The first explicit comparator assertion guessed that the same-line #GIVE would set Score to 7 or 8. Direct Pascal output instead showed Score 0; the full state differential already matched Pascal and production. The assertion was corrected to pin Score 0. No Pascal reference behavior or production gameplay code was changed, and no oracle output was altered to fit production.

## Oracle and production paths

- OOPFLOW.PAS calls the untouched reconstructed OOP.PAS::OopExecute with a deterministic Object fixture, fixed script bytes, IoTmpBuf initialized, and display output suppressed through a no-op VideoWriteText. No gameplay source, clock, RNG, allocator history, expected result, or hardware output was changed.
- oop_label.c exercises the shared zoo_oop_execute using the same two scripts. The comparator checks all 27 state fields for each case and explicitly checks Cycle 3, DataPos=-1, P2=0, and Score 0.
- Reference OOP.PAS SHA-256: D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50 (unchanged).
- Direct Pascal output: [2026-12-08-e2-05-oop-flow-nonpositive-cycle-same-line.out](2026-12-08-e2-05-oop-flow-nonpositive-cycle-same-line.out).
- Production capture: build/runtime-compatibility/oop_label.wasm, 93,144 bytes, SHA-256 4AE711695E86440621A7651C986EBD8E077F9E04EA9F95FEEA4F563978C07552 (generated; not retained in the repository).

## Reproduction

Run twice from the repository root with Turbo Pascal 5.5 and DOSBox-X configured locally:

    powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopFlowOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'

Both focused runs exited 0 and captured 19 direct Pascal rows, compared 513/513 state fields, and ran the shared runtime suite successfully. Toolchain: Borland Turbo Pascal 5.5 (TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909); DOSBox-X 2022.09.0 (SHA-256 B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6); Node.js v22.19.0; Python 3.13.7. The focused production harness used NDK 27.2.12479018 / Clang 18.0.3.

This supplemental result does not complete the broader per-command state matrix or close E2-05-AC002.
