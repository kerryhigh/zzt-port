# Clean Engine 2.0 verification after EditorClearBoard probe

## Result

The full `tools/pascal-compat/verify.ps1` runner completed successfully from its clean staging directory on 2026-12-03. It included the new isolated `EDCLEAR` direct Pascal probe and its production differential.

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'`.
- Exit code: **0**.
- Direct Turbo Pascal 5.5 compile/run sessions: **174/174** (68 standard programs; 106 standalone/fixture sessions).
- Pinned direct Pascal output comparisons: **83/83**.
- Configured direct Pascal-to-production differential invocations: **89/89**, zero failed.
- Frozen integrated replay corpus: **10/10** fixtures; 238 checkpoints; 824,821 state fields; 169 logical-cycle checkpoints and 587,560 per-cycle fields; zero unexplained comparable mismatches.
- Release-blocker and acceptance-case closures from this run: **0**. E2-01 remains partial; the existing 54 acceptance IDs are unchanged.

The ten integrated fixture counts and evidence remain the existing E2-10 corpus. The focused clear-board follow-up is not counted as a new integrated fixture or an additional clean-run case.

## Staging correction and failed attempt

An earlier full-run attempt timed out while starting `EDCLEAR`: its staging copy of `GAME.PAS` had already been changed by the integrated replay setup. The probe runner now copies the untouched reconstructed Pascal source tree to a separate `EDCLRCLEAN` directory and applies only its documented deterministic key-input and display-capture hooks there. The Pascal reference semantics and expected oracle output were not changed to accommodate production. The focused clear-board check and this subsequent full clean runner passed.

## Toolchain and source identity

- Tested local commit: `f30d9f42f19d1143a218823ca8ec8f02dc7744f2`.
- Tested local tree: `3bc27c51f658d10d0292fb5953a7ec29e0f22478`.
- Public checkpoint available during the run: `7c2300583a8b666dc670267a292f839298427dee`, with the same tree.
- Turbo Pascal 5.5 `TPC.EXE` SHA-256: `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- DOSBox-X 2022.09.0 executable SHA-256: `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Node v22.19.0; Python 3.13.7.
- Turbo Pascal and DOSBox-X are external tools; proprietary binaries are not included in the repository.

For the focused 40-field clear-board differential and its intervention details, see [the E2-01 EditorClearBoard evidence](2026-12-03-e2-01-editor-clear-board-direct-differential.md).

