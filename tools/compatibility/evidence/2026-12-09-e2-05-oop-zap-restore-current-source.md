# E2-05 current-source `#ZAP` / `#RESTORE` differential

## Result

The direct compiled Turbo Pascal 5.5 probe and the current shared production interpreter matched at both execution checkpoints: **2/2 checkpoints and 116/116 captured fields**. The focused production runtime compatibility suite passed with exit code 0. This refreshes the 2026-12-01 differential against the engine tree tested on 2026-12-09; it does not close E2-05-AC002.

The probe preserves the source quirk in which one `#ZAP FOO` changes only the first same-object `:FOO` marker, while `#RESTORE FOO` restores all matching apostrophe-prefixed lines. Both intermediate and final script buffers are compared, since final bytes alone do not expose the one-label-at-a-time mutation.

## Capture and comparison

- Fixture: `tools/pascal-compat/OOPZR.PAS`; production route: `run_oop_zap_restore_checks` through the real shared `zoo_oop_execute` implementation.
- Direct Pascal: one engine/probe compile session and one execution session. The raw DOS text capture was 346 bytes with CRLF line endings and SHA-256 `4E6A0FB2D725625BC896E2B8994929015CE648D9DD74F2948ADAEC285274509F`.
- Canonicalization: the two DOS CRLF record endings were normalized to LF for repository comparison. The resulting 344 bytes exactly match the already pinned oracle at [`2026-12-01-e2-05-oop-zap-restore.out`](2026-12-01-e2-05-oop-zap-restore.out), SHA-256 `A67952C03C9D92EB580AD0773B905A7D5C7836AD146887E25844318064A92FF2`.
- Direct differential: 2/2 checkpoints and 116/116 cursor, stat, length, and script-byte fields matched; no mismatch.
- Production-only regression suite: one run, exit 0.

The original `OOP.PAS` gameplay semantics were not changed or instrumented. The probe creates deterministic world/board/stat state, replaces video output with a no-op capture hook, and records the state after each actual `OopExecute` call. No clock, RNG, allocator address, or hardware output is compared.

## Reproduction

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopZapRestoreOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

Exit code: 0. The verified local source commit was `288556757cc87f9e66d1cd923aca256696fc33a6`, tree `dbda3894f222740696d82883843fae23a2277a9d`. `OOP.PAS` SHA-256 is `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`; `zoo_oop.c` SHA-256 is `25C4EA0B5865ED67D6B8A78032A47CDE138D932C623BD5FDD6EFB0C35971211F`.

Toolchain: Borland Turbo Pascal 5.5, `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0, executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7.

This is supplemental evidence for E2-05-AC002 only. The top-level acceptance inventory remains 58 cases; no integrated fixture, E2-11 clean-suite credit, acceptance closure, or blocker closure is claimed.
