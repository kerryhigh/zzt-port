# E2-05 `#CYCLE` nonpositive-value differential

**Acceptance case:** `E2-05-AC002` remains partial. This covers the known uncovered false route at `OOP.PAS:779`; it adds no acceptance ID, integrated-fixture credit, clean-suite credit, or blocker-closure credit.  
**Evidence:** direct compiled Pascal (**D**), direct Pascal/production comparison (**DP**), and shared runtime regression (**P**).

## Cases and result

Two added `OopExecute` routes execute `#CYCLE 0` and `#CYCLE -5`. The object starts with `Cycle=3`; both routes leave it at 3, consume the line through `DataPos=-1`, and leave the other captured stat, board, and world fields unchanged. In reconstructed `OOP.PAS::OopReadValue` (lines 81-104), only decimal digits are accumulated. The `-5` input therefore has no digits and sets `OopValue=-1`; it is not parsed as a signed negative value. This still directly exercises the false `OopValue > 0` route. The existing 15-case flow corpus remains intact.

The expanded flow corpus now compares **17/17 snapshots and 459/459 captured state fields**. The two new cases account for 54 fields. Two fresh Turbo Pascal sessions produced the same 1,144-byte oracle output, SHA-256 `92B67E9D19BFAD967B2822B36C0C6971832EE38B798B212CBB3D239E744325A0`. Two production differentials passed, and the shared runtime suite passed twice (exit code 0 each time). Unexplained mismatches: **0**.

```text
16 3 -1 10 10 0 0 0 0 0 9 0 112 10 0 0 0 0 0 0 0 0 0 1 36 15 0 42
17 3 -1 10 10 0 0 0 0 0 10 0 112 10 0 0 0 0 0 0 0 0 0 1 36 15 0 42
```

Case 16 is `#CYCLE 0` and case 17 is `#CYCLE -5`. Both preserve Cycle 3 and finish at `DataPos=-1`; case 17 reaches the false route through the parser’s no-digits sentinel `OopValue=-1`.

## Oracle and production paths

- The probe extends `tools/pascal-compat/OOPFLOW.PAS` and calls the untouched reconstructed `OOP.PAS::OopExecute`, passing `Board.Stats[1].DataPos` by reference. The deterministic setup creates one Object with Cycle 3 and fixed script bytes. `VideoWriteText` is replaced with a no-op to suppress display output; `IoTmpBuf` is initialized. No reference gameplay routine, expected result, clock, RNG, allocator history, or hardware sound output was changed.
- The production comparison calls the shared `zoo_oop_execute` through `tools/runtime-compat/oop_label.c`; only the deterministic fixture and capture harness were extended. The comparator checks all 27 captured state fields per case and explicitly asserts Cycle 3, `DataPos=-1`, and `P2=0` for both new routes.
- Reference `OOP.PAS` SHA-256: `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50` (unchanged). Oracle: [`2026-12-08-e2-05-oop-flow-nonpositive-cycle.out`](2026-12-08-e2-05-oop-flow-nonpositive-cycle.out).

## Reproduction

Run twice from the repository root with Turbo Pascal 5.5 and DOSBox-X configured locally:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -OopFlowOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Both focused runs exited 0. Each captured 17 direct Pascal rows, compared 459/459 fields with the shared production interpreter, and ran the shared runtime suite successfully. Toolchain: Borland Turbo Pascal 5.5; DOSBox-X 2022.09.0; Node.js v22.19.0; Python 3.13.7. The focused WASM capture was 91,890 bytes, SHA-256 `66E244AF759DC40E63B78729AE6AF73BD4DDF992860559DE93063BE50568F9A9`.

After the raw-byte Git attribute and committed blob were verified, one additional focused run on local revision `433a0bf33af167fb79e61b303485234e73353005` also exited 0 with the same 17/17 and 459/459 results. Its matching tree was published through the connected GitHub integration as [`2f44df743d5c434e38514658d209a4fce7acf9e8`](https://github.com/kerryhigh/zzt-port/commit/2f44df743d5c434e38514658d209a4fce7acf9e8). The integration fetch returned the exact 1,144-byte oracle blob.

This verifies both outcomes of the frozen `#CYCLE` positive-value condition at the tested values. It does not complete the broader per-command state matrix or close `E2-05-AC002`.
