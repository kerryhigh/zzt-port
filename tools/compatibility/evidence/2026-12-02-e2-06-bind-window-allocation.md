# E2-06 `#BIND`/TextWindow 50/51-byte allocation boundary

**Evidence:** direct compiled Turbo Pascal 5.5 (**D**) plus direct Pascal/production differential (**DP**), supplemental to frozen E2-06-AC002, AC003, and AC004. No acceptance case was added or closed.

## Trace

`BINDWIN.PAS` sets up a source Object with a 50-byte or 51-byte script allocation, a target Object, and a second stat that keeps an alias to the source allocation. It executes the original `OopExecute`, initializes a TextWindow state, then runs the original `TextWindowAppend` with a 50-character line. The capture records the requested source length, whether the TextWindow line reuses the old script block, the short-string length and selected bytes visible through the retained alias, and the source stat cycle.

The original Pascal short string occupies 51 bytes: one length byte plus 50 text bytes. With a freed 50-byte source block, the TextWindow allocation cannot reuse it and the stale alias retains its original script bytes. With a freed 51-byte source block, the allocation reuses and overwrites that block, visible through the still-live alias. The production fixture calls the shared `zoo_oop_execute` and `zoo_window_append_pascal` paths and compares semantic alias predicates and bytes; numeric pointer values are not compared.

## Result

- Two fresh DOSBox-X/Turbo Pascal sessions each ran both sizes and produced byte-identical 40-byte DOS-CRLF captures.
- The direct captures were `50 0 35 66 73 35 9` and `51 1 50 48 49 50 9`.
- The production differential matched **14/14** captured fields across the two cases.
- The shared runtime compatibility suite passed (exit 0); the focused verifier exited 0.
- This is one controlled allocation history at one observed TextWindow request size. Other allocation sizes and histories remain open; this adds no clean-suite or E2-10 fixture credit and does not close E2-06.
- No shared gameplay implementation or reconstructed Pascal gameplay source changed.

## Reproduction and provenance

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindWindowOnly -PascalToolchain 'build\pascal-compat-verification' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

- The only probe substitutions are controlled board/stat/script setup, a quiet `VideoWriteText` callback, deterministic invocation, and raw state capture. The original `OopExecute`, `TextWindowInitState`, and `TextWindowAppend` implementations run unchanged.
- Untouched reconstructed Pascal is pinned by [`reference_source_hashes.sha256`](../reference_source_hashes.sha256), manifest SHA-256 `E9FCBB6AD5557C63CB07D884091D0E76BBA22E58F136AAA120F1BCD9E3266538`: `OOP.PAS` `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`; `TXTWIND.PAS` `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`.
- Turbo Pascal 5.5: `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; `TURBO.TPL` SHA-256 `98D24B53817139CB83B7F4ED2723DE103772AF93A43C9E1E9D8D6D01298B6949`. DOSBox-X file metadata version `2022.09.0`; executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Runtime toolchain: Android NDK `27.2.12479018` / Clang `18.0.3`; Node.js `v22.19.0`; Python `3.13.7`.
- Code was tested at local source commit `d5ef33854e25252fe06bc4f8bc7d033aca289625`, tree `ebee4c205586a4799481532b0b5a750f908d659f`. That exact code tree was published to the new public [`zzt-port` repository](https://github.com/kerryhigh/zzt-port) as remote commit [`f92cdfb`](https://github.com/kerryhigh/zzt-port/commit/f92cdfb3cd00a41a9551fd33adda1ac2a04673ae); GitHub readback confirmed the tree and comparator file. The production WASM capture is generated and ignored: 250,201 bytes, SHA-256 `C6920E83F7414D91F0720EF2BA473881A777590CE5DD31A9C0DC499F1B4E0BE4`.
- Canonical direct output: [`2026-12-02-e2-06-bind-window-allocation.out`](2026-12-02-e2-06-bind-window-allocation.out), 40 bytes, two DOS-CRLF rows, SHA-256 `624AE77F1023747BCA7748F7F4223808E93ED92CBBB408C24DFE1170B7D7009F`.
- Probe, comparator, verifier, C harness, and shared implementation source hashes are recorded in `latest_verification.json`.

Remaining E2-06 allocation boundaries, histories, and aliases stay governed by the existing frozen acceptance inventory.
