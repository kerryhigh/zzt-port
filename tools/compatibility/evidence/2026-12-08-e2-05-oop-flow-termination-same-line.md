# E2-05 OOP same-line termination suffix verification

Status: supplemental evidence for the existing E2-05-AC002 state-matrix requirement. This work adds no acceptance ID, does not close AC002 or E2-05, and earns no integrated-fixture or clean-suite credit.

## Cases and observed Pascal state

The probe executes the original reconstructed Pascal OopExecute through Turbo Pascal 5.5. Three scripts place a trailing #GIVE SCORE command on the same source line as a terminating or deferred command:

| Case | Script | Cycle | DataPos | Health | Score | Observed route |
|---:|---|---:|---:|---:|---:|---|
| 22 | #END #GIVE SCORE 11 | 3 | -1 | 10 | 0 | #END consumes the line remainder and stops the object. |
| 23 | #ENDGAME #GIVE SCORE 12 | 3 | -1 | 0 | 0 | #ENDGAME sets Health to zero, consumes the remainder, and stops. |
| 24 | #IDLE #GIVE SCORE 13 | 3 | 21 | 10 | 0 | #IDLE leaves the cursor at the line end and does not execute the suffix. |

The unchanged score confirms that none of the suffix #GIVE commands executes. Results are pinned with the 21 preceding OOP flow cases in a 24-row raw oracle capture.

## Evidence

- D, direct compiled Pascal: two fresh focused runs each captured 24/24 rows. The raw capture is byte-identical across runs, 1,619 bytes, SHA-256 34DF6D8623B84D81C8900C8CCB936FCDA9394010325D54659370D149E43F215B. Retained oracle: [termination suffix output](2026-12-08-e2-05-oop-flow-termination-same-line.out).
- DP, direct differential: both runs matched all 24 aliased-cursor snapshots and 648/648 state fields per run (1,296 aggregate field comparisons). The three new termination cases matched 3/3 and 81/81 fields per run. First-divergence count: zero.
- P, production regression: the shared runtime-compatibility suite passed twice through the focused runner. The production capture module was 96,279 bytes, SHA-256 328657E4441709AACDE8CC8855297BCCAB67A1BD01847555652201A6AAC9F0EB.
- Command: powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopFlowOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe.
- Source and toolchain: local checkpoint b943421d54972a229d94b047f593b0e51f3adc94, tree 1bb1136790e566514f2804e6326a227619ab4b81; published checkpoint db84a5348506160286f0b1856f89fd0de901ff9f. Reference OOP.PAS SHA-256 remains D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50; production zoo_oop.c SHA-256 remains 25C4EA0B5865ED67D6B8A78032A47CDE138D932C623BD5FDD6EFB0C35971211F. Turbo Pascal 5.5 and DOSBox-X 2022.09.0 were used; their binaries are external and not redistributed.

The direct-Pascal intervention is limited to deterministic fixture setup, IoTmpBuf initialization, and suppressing display output at VideoWriteText. OOP gameplay semantics, clock, RNG, allocator behavior, and hardware output were not modified. The probe exercises the real Pascal and production OOP execution routines. AC002 remains partial because this small route matrix does not cover the full command-state and interaction matrix.
