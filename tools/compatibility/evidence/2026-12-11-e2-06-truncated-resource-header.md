# Optional investigation: one-byte truncated `ZZT.DAT` resource header

**Evidence:** direct compiled Pascal (**D**), direct Pascal/production differential (**DP**), and the shared production runtime regression suite (**P**). This malformed-resource probe is optional and has no frozen acceptance ID; it adds no acceptance, E2-10 fixture, clean-suite, or blocker-closure credit.

## Result

`TWTRNC.PAS` sets `ResourceDataHeader.EntryCount` to zero, writes a one-byte `ZZT.DAT` containing `$01`, writes an external `TRUNC.HLP` containing `EXTERNAL`, and calls the original `TextWindowOpenFile('trunc.hlp', state)`. Two fresh Turbo Pascal 5.5 / DOSBox-X sessions produced identical 15-byte output (SHA-256 `D63F16D0B707F5C823A6FC28D11E128F2A5068742E5F9323CAE1A77CBB87D640`).

The direct output is `01 00 FF FF 00 00 08 45 58 54 45 52 4E 41 4C`: one line was loaded; the incomplete header changed `EntryCount` to `-1`; the subsequent external-file fallback succeeded and left `IOResult=0`; the line is eight bytes, `EXTERNAL`. The shared production `zoo_window_open_file` path matched all **15/15 capture bytes**. Its focused runtime suite also passed, including assertions for one resource open, one external open, zero path failures, and the final cached entry/error state.

This verifies one truncated header length only. Other header prefixes/counts, truncated resource records and offsets, other file errors, editor dispatch/editing, `.HLP` write behavior, and the rest of the E2-06 allocator matrix remain open. This optional result does not close an E2-06 acceptance case. The shared gameplay implementation did not need a change because production matched the direct oracle.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TextWindowTruncatedHeaderOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

Exit code: **0**. This command compiles the untouched reconstructed Pascal units and probe, runs two fresh direct sessions and checks their repeatability against the pinned capture, builds/runs the production runtime suite, and byte-compares the direct output with the shared LibZoo route.

- Turbo Pascal 5.5; `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- DOSBox-X 2022.09.0; `dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9.
- Production capture harness: ignored `build/runtime-compatibility/window_file.wasm`, 26,509 bytes, SHA-256 `8157F5BBBF66DF08C598FA3CE634ABE17DFFD8916BCCA71FF89D9B1761C43B85`.
- Reconstructed Pascal `TXTWIND.PAS` SHA-256: `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`.
- Shared production `zoo_window.c` SHA-256: `DCD4385FB3174C7C111BB09185013F2C7A53BA4A87641722A35E0355DE933400`.
- Local code checkpoint: `be32b1620ccf657f5780cb21992f692ddc1c4652`, tree `95448ac146e4c92b3f1c88771a382c32bd11ec73`; published source checkpoint: [`4ce4de37e770ec34d0b49d2ea8688cab7115bdca`](https://github.com/kerryhigh/zzt-port/commit/4ce4de37e770ec34d0b49d2ea8688cab7115bdca), with the same tree.
- Pinned raw Pascal oracle: [`TWTRNC.OUT`](../../pascal-compat/oracle-outputs/TWTRNC.OUT), 15 bytes; Git blob `f4ac76648df869b6d4b6832ad2855056116f73b5`.

The probe performs only controlled file setup and output capture around the original `TextWindowOpenFile`. The production harness returns matching byte content for the resource and external files and calls the real shared routine. No Pascal reference gameplay/file routine was patched, and the production engine source was not changed to match the result.
