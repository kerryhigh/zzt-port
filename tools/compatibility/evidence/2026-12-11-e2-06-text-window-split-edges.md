# E2-06 TextWindowEdit split-edge behavior

This supplemental probe checks Enter at both ends of a `TextWindowEdit` line. It adds evidence to E2-06-AC002, AC003, and AC004 only; it adds no acceptance ID, integrated fixture, clean-suite credit, or blocker closure.

## Observed behavior

- At the start of `ABCDE`, Enter leaves two lines: an empty first line and the original `ABCDE` as the second line.
- At the end of `ABCDE`, Enter creates a temporary empty trailing line. Escape is then processed while two lines still exist. After the edit loop, the original `TextWindowEdit` cleanup disposes that empty trailing line, so the final document contains one `ABCDE` line.

The second result follows the original cleanup at [`TXTWIND.PAS:511-513`](../../../third_party/reconstruction-of-zzt/SRC/TXTWIND.PAS:511): `Length(Lines[LineCount]^) = 0` causes `Dispose` and decrements `LineCount`. The Enter split remains in the original routine at lines 441-450. The shared production route uses [`zoo_window_edit_begin` and `zoo_window_edit_key`](../../../third_party/libzoo/src/libzoo/zoo_window.c:277).

The per-key DOS trace records the end split with two lines after Enter and still two lines after Escape; the final-state capture records one line after routine cleanup. The start split ends with two lines. No numerical Pascal pointer values are compared.

## Evidence classes and results

| Class | Result |
| --- | --- |
| **D — direct compiled Pascal** | Two fresh Turbo Pascal 5.5 / DOSBox-X sessions repeated the final capture and per-key trace byte-for-byte. `EDTEDGE.OUT` is 80 raw bytes (`B38F54844F123BD522523AC25E43DA6BC06BB67D2517F2BC0034086E6FA3D9B5`); its DOS line-ending-normalized pin is 78 bytes, SHA-256 `26F189D5DAC82A02D568314D2052C43FEBF8AB4136E1FB40CDF529279ED13962`, Git blob `ef026ab1ecada84fbbff83c825a18d40c86992ce`. `EDGEDKEY.OUT` is 123 raw bytes (`FBB236DCB20C42ADAB0221D33F678178B589F58767262964FBF5B7CBB631D13D`); its normalized pin is 112 bytes, SHA-256 `08DA7FFCB9AC64EEDC5D472D78E454554B36E664AA8993024998A56F45952C7E`, Git blob `7e3493b2d7f36a40eec4d51368e70786d342caa0`. The per-key trace is **D-only**; it is not separately compared against production. |
| **S — source-derived** | `TXTWIND.PAS:511-513` explains why the end-of-line split's temporary second line is absent from final state. The source routine is unchanged. |
| **DP — direct differential** | The two final states were compared against the actual shared `zoo_window_edit_begin` / `zoo_window_edit_key` path: 2/2 routes and 34/34 fields matched. |
| **P — production regression** | The focused shared-engine runtime compatibility suite passed once, exit code 0. |

The final rows are pinned as `1 2 1 0 1 0 0 0 0 0 0 5 65 66 67 68 69` and `2 1 1 0 1 5 65 66 67 68 69 0 0 0 0 0 0`. An initial harness expectation retained the end split's empty row after Escape; the source cleanup and per-key trace showed that expectation was wrong. The fixture assertion was corrected; this was not a production-engine mismatch.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorStatTextBranchesOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
node --check tools/pascal-compat/compare-editor-stat-text.js
node --check tools/runtime-compat/editor-flood-fill-smoke.js
git diff --check
```

The focused Pascal verifier ran two fresh captures, checked repeatability and the pinned outputs, and performed the 2-route differential. The production harness calls the real shared editor functions; the Pascal probe uses a deterministic key tape and output observation hook in a staging copy. `TXTWIND.PAS` gameplay semantics were not instrumented or changed. This was a focused run, not the complete clean verification suite.

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), `TURBO.TPL` SHA-256 `98D24B53817139CB83B7F4ED2723DE103772AF93A43C9E1E9D8D6D01298B6949`, DOSBox-X 2022.09.0 SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`, NDK 27.2.12479018 / Clang 18.0.3, Node v22.19.0, Python 3.13.7, and PowerShell 7.6.9. The focused runtime WASM was 66,379 bytes, SHA-256 `3EE4738EE1068CE3B29B814C296823C566F9A63547160AA13B1B3D6E6551280F`.

Source hashes: untouched Pascal `TXTWIND.PAS` `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`; shared production `zoo_window.c` `DCD4385FB3174C7C111BB09185013F2C7A53BA4A87641722A35E0355DE933400`; probe `EDTBRCH.PAS` `F20E9063F2CDE248CB3206146F01036E3EBCE4525AF4450C23FA052911E7403F`; comparator `compare-editor-stat-text.js` `9CF8D332E7A9A3D93941C6743AB65F055BFDFC8C3A658C5C0EC313FD64D1EF92`; Pascal verifier `verify.ps1` `05EB5D3119D1E78B02639C71C1A0F8327E0966B02452B39049AB5BBDB0ACB0CB`; production harness `editor_flood_fill.c` `05B21058E881163682879FC001182C87CF738A49E97387B5931646CC32B67249`; runtime smoke `editor-flood-fill-smoke.js` `F2CAB5A3068838981DC80AFBF0EB05D8D50F03C940D6F1D1021BB8679DEEA911`; runtime verifier `verify.ps1` `B43A05E05EAFA92E1C6FD47CE13AE439806BC47233C279691DC9DEE594A22550`.

## Milestone accounting and provenance

The frozen inventory remains 58 cases. E2-06-AC002, AC003, and AC004 remain partial; E2-06 remains open. This record adds zero inventory cases and zero E2-10 fixture or clean-suite credit. It reports zero unexplained mismatches for this focused probe.

The source/test checkpoint is local commit `139bd3e7fd0e2ffb336c8b88c5400130e2dcbdb4`, tree `0f56c00e38c9843f6c6ec76ff4d7dd431db6ccac`. The GitHub integration published the same tree as [`b3fe3ce`](https://github.com/kerryhigh/zzt-port/commit/b3fe3ce7566bcfe4b31500236c2a28d5c23cfe4f), parented on remote `7fcbc35f20248ece0aaa3f9b63e994e92733a38d`; all eight changed file blobs were read back and matched local hashes. The report and evidence note are a separate documentation checkpoint.
