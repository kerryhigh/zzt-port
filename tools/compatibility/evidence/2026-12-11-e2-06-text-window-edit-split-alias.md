# E2-06: `TextWindowEdit` Enter split preserves the original line allocation

**Evidence:** direct compiled Pascal (**D**), direct Pascal/production differential (**DP**), and the production runtime compatibility suite (**P**). Supplemental evidence for E2-06-AC002, AC003, and AC004; each remains partial.

## Result

The probe starts with one `TTextWindowLine` containing `ABCDE`, retains its original line pointer, then sends `Right`, `Right`, `Enter`, `Escape` through the original `TextWindowEdit` input path. `TXTWIND.PAS:441-450` allocates a new second line, copies `CDE` there, and rewrites the original first line to `AB`.

Two fresh Turbo Pascal 5.5 / DOSBox-X sessions produced the same **36-byte** DOS text output (raw SHA-256 `3C83A2D47654B1D333C600A4564BC1C797FFC1E20A7C9B6963516E18E4C562BD`). The capture is `2 1 0 1 2 65 66 2 65 66 3 67 68 69`: two lines; the retained original allocation is line 1; line 2 is not that allocation; the two live line allocations are distinct; the retained line still exposes the two-byte `AB` prefix; and the second line exposes `CDE`. Production `zoo_window_edit_key` matched **14/14 fields** in the direct differential, and its production smoke assertion passed. The full focused runtime compatibility suite passed (exit 0); no unexplained mismatch remains for this route.

This verifies the allocation identity and bytes visible through the alias for one Enter split. It does not compare numeric pointer values, exercise other line allocation histories, or close any E2-06 acceptance case. It adds no new acceptance ID, E2-10 fixture, clean-suite credit, or blocker-closure credit.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorStatTextBranchesOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

Exit code: **0**. The command rebuilds the shared runtime harness, compiles the probe against the reconstructed Pascal source, captures the direct route in two fresh DOSBox-X sessions, checks repeatability and the pinned output, runs the production runtime suite, and compares the direct Pascal result with production.

- Turbo Pascal 5.5; `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; `TURBO.TPL` SHA-256 `98D24B53817139CB83B7F4ED2723DE103772AF93A43C9E1E9D8D6D01298B6949`.
- DOSBox-X 2022.09.0; `dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9.
- Production capture harness: ignored `build/runtime-compatibility/editor_flood_fill.wasm`, 63,292 bytes, SHA-256 `692B07C83272C6F2ABE95500A19A568775D902734C9BD6319BBBCC289A46BDA2`.
- Untouched Pascal reference `TXTWIND.PAS` SHA-256 `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`.
- Shared production `zoo_window.c` SHA-256 `DCD4385FB3174C7C111BB09185013F2C7A53BA4A87641722A35E0355DE933400`.
- Probe SHA-256 `3436E151E8707F152DB2DD99DD5E99C633857D0027122326D0B4AA92F1207A00`; comparator SHA-256 `34F6DE601B82C14F4C48CE89D7E8128F68D1FC0567CE993FE34135F2FC8E47BB`.
- Pascal verifier SHA-256 `1C0AA9E33FDF5D789534C22342314DC0E042C8340B7A1DE53BAE2EF9D347E7AC`; production capture harness SHA-256 `1E682D4B353A41CFF5E08EEB2161C39EE468DBDE8DA1FF79CC92A1D25314C8C3`; runtime verifier SHA-256 `9CCA90D99DD0D12F132905214FF8C4634499D4D795A7C7B08B77C88F22846775`.
- Production smoke SHA-256 `0B1D8A0D198222F992D22166A0C158D7647586972A2C37954712540339E03048`.
- Pinned normalized text output: [`EDTALIAS.OUT`](../../pascal-compat/oracle-outputs/EDTALIAS.OUT), 35 bytes, SHA-256 `5FB33DDC60724302FD8B34FA3432C2F166818FC9C4C5B02D143CD35BDD347BEF`, Git blob `2b9e6efd99c451b3bc0d82c1dffcff2c6981eb9e`.
- Local source/test checkpoint: `887431c684c7cceb9cc667e7ccdce97479a3fbe6`, tree `ee79bcfc3623bd9f9b68d5fc074c11d9d0c796db`; published checkpoint: [`eacaf10c3ff0fe3d91eb05dd9f547ea1cc6c8a6d`](https://github.com/kerryhigh/zzt-port/commit/eacaf10c3ff0fe3d91eb05dd9f547ea1cc6c8a6d), same tree.

The raw DOS text capture uses CRLF, while the checked-in output uses LF. The verifier normalizes line endings when comparing these textual captures; all numeric fields and bytes in the measured alias state remain exact. The underlying `TXTWIND.PAS` gameplay/editor routine was not modified. The verifier injects only the deterministic key tape into a disposable verification copy, captures output through the existing no-op `VideoWriteText` callback, and adds observation hooks outside the routine. The production harness calls the real shared `zoo_window_edit_begin`/`zoo_window_edit_key` path and reports pointer-identity predicates and visible bytes, never numeric addresses.
