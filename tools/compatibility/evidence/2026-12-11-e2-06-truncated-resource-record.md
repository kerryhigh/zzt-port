# Supplemental investigation: truncated `ZZT.DAT` resource record

**Evidence:** direct compiled Pascal (**D**), source-derived interpretation (**S**), direct Pascal/production differential (**DP**), and the production runtime regression suite (**P**). This is supplemental evidence for the frozen E2-06-AC002/AC004 areas. It adds no acceptance case, E2-10 fixture, clean-suite credit, or blocker-closure credit; AC002 and AC004 remain partial.

## Result

The probe creates a complete `ZZT.DAT` resource header with one `TRUNC.HLP` record. The record declares a five-byte line but the file provides only `AB`, then calls the unchanged original `TextWindowOpenFile`. Two fresh Turbo Pascal 5.5 / DOSBox-X sessions repeated the same nine-byte output before the production fix and two fresh sessions repeated it again afterward:

```text
01 00 01 00 00 00 05 41 42
```

The capture records one loaded line, one resource entry, `IOResult=0` after the routine, the preserved declared line length `5`, and the two payload bytes actually read (`AB`). `TXTWIND.PAS` reads the record length at lines 582–583 and passes that declared length to `BlockRead` at line 586. On a short read, Pascal leaves the length prefix intact and overwrites only the available payload prefix. Bytes beyond the short read are allocator-dependent and are not included in the comparison.

The first direct differential exposed a production defect: LibZoo reported a line length of 2 while Pascal retained 5. The shared implementation now zero-initializes its temporary line buffer before the read and appends the declared length, preserving `AB` and deterministically defining the otherwise unread suffix. After the change, the focused differential matched **9/9 defined capture fields**. The final focused run also passed the production runtime suite, including the truncated-record smoke assertion. The runtime suite passed on the initial diagnostic run as well.

## Scope and remaining uncertainty

This original probe verifies one truncated resource record whose declared line length exceeds the available payload by three bytes. A separate follow-up matrix verifies every shorter payload prefix for a declared length of five; see [the truncated resource-record matrix evidence](2026-12-11-e2-06-truncated-resource-matrix.md). Other declared lengths, EOF while reading the length byte, malformed offsets, duplicate or overlapping resource records, other I/O errors, and the editor's help-file dispatch/edit/save routes remain open. Neither probe treats allocator garbage beyond the bytes actually read as portable; production uses zero fill as defined controlled behavior for that unspecified tail.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TextWindowTruncatedRecordOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

Exit code: **0** after the production fix. The verifier compiles the probe against the reconstructed Pascal units, captures two fresh DOSBox-X sessions, checks the pinned output, builds/runs the production runtime suite, and compares the nine defined fields against the shared LibZoo route. The pre-fix run also ran the runtime suite successfully, then failed the direct differential with the real line-length mismatch (Pascal 5, production 2); that defect was fixed and the final differential passed.

- Turbo Pascal 5.5; `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- DOSBox-X 2022.09.0; `dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9.
- Final production harness: ignored `build/runtime-compatibility/window_file.wasm`, 28,496 bytes, SHA-256 `28B204341B8194F5C7C1BE8F577C7E4D9B670CBC1B1433CFC16C2D0BE82EBCB9`.
- Reconstructed Pascal `TXTWIND.PAS` SHA-256: `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`.
- Shared production `zoo_window.c` SHA-256: `C4D3EB6D613D4078F675D9986461672FC980B0D62DB441EF904C8941CF81A054`.
- Production capture harness `window_file.c` SHA-256: `760348E7CB669BDD5146C3C2B00A81D17AE7BC81D6DCD82D61F0348767634A90`.
- Pascal probe `TWTRRD.PAS` SHA-256: `C09D5E2DBD2410C985E8E9E3BE2AD169D07F50398C7B476B543BDC6FF73FE15D`; comparator SHA-256: `B2BC4DA43ADB7518FCA3E313A0074A0F222996E3A5D5C1FD6BD8C0949FBCBDE6`.
- Pinned raw output [`TWTRRD.OUT`](../../pascal-compat/oracle-outputs/TWTRRD.OUT), 9 bytes, SHA-256 `10058B4519436C35E7AAD358477B7AE05A38B4AB95725A827B37F2F93F446745`, Git blob `7f7b4a7f59c898a1b06731402589b6748e402be6`; line endings are not normalized.
- Local code checkpoint: `5c0462f01cbfaca17d3a9d94d09ec81e7b85d515`, tree `a970a41805220026af42eb37d5a219e996a6402e`. The corresponding GitHub integration checkpoint is `7cdc4338c20cc3c39c522c7be21d44d35e4b3abc`, parent `a57dd42276fd9c7ebf5057744c5dc477c296762d`, with the same tree and all eight changed file blobs read back and verified.

The compiled-Pascal probe changes only controlled file setup and output capture; the original `TextWindowOpenFile` routine is not patched. Production invokes the real shared `zoo_window_open_file` path through the runtime harness. The implementation change makes the unavailable tail deterministic without claiming the original allocator contents as a compatibility requirement.
