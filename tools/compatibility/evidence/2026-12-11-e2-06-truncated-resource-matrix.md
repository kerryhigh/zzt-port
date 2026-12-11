# Supplemental verification: truncated resource-record payload matrix

**Evidence:** direct compiled Pascal (**D**), source-derived interpretation (**S**), direct Pascal/production differential (**DP**), and production runtime regression (**P**). This is a bounded follow-up to the truncated-resource-record defect. It does not add an acceptance case, close E2-06-AC002/AC004, add E2-10 fixture credit, or satisfy the clean-suite gate.

## Result

The probe exercises every short-read prefix length for a resource line whose length byte declares five bytes: zero, one, two, three, or four payload bytes are present. The original `TextWindowOpenFile` loaded one line in every route, retained the declared length of five, reported `IOResult=0` after returning, and exposed exactly the bytes present in the file. The two fresh-session captures repeated byte-for-byte in each of two focused runs, and both runs matched the shared production implementation.

Each matrix row records the configured prefix length, line count, cached resource-entry count, post-call IOResult, declared line length, and only the payload prefix known to have been read. Both direct differential runs matched **5/5 routes and 50/50 defined bytes**; across the two runs, 100/100 compared bytes matched. Unread allocator contents are never captured or compared. The final production runtime suite also passed both runs, with a production-only smoke assertion for all five prefix lengths.

During initial test wiring, the matrix function was absent from the WASM verifier's explicit export list, so the comparator could not call it. The export and smoke assertion were added before the two recorded passing runs. This was a test-harness diagnostic, not an engine mismatch.

## Scope and remaining uncertainty

This matrix covers all short-read payload lengths for one declared line length of five. Other declared lengths, truncated length-byte reads, malformed resource offsets, multi-record truncation, file-error routes, and the `EditorEditHelpFile` dispatch/edit/save matrix remain open. The Pascal bytes beyond the available prefix vary with allocator history and are intentionally outside the compatibility comparison; LibZoo zero-fills that unread suffix as defined production behavior.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TextWindowTruncatedRecordOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

The pinned focused command passed twice (exit code **0** each time). Each run starts two fresh DOSBox-X Pascal sessions, checks the pinned output, executes the shared runtime compatibility suite, and compares the direct capture with the real shared `zoo_window_open_file` route. The standalone syntax and whitespace checks also passed:

```text
node --check tools/pascal-compat/compare-text-window-truncated-matrix.js
node --check tools/runtime-compat/window-file-smoke.js
git diff --check
```

- Turbo Pascal 5.5; `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- DOSBox-X 2022.09.0; `dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9.
- Final harness: ignored `build/runtime-compatibility/window_file.wasm`, 30,012 bytes, SHA-256 `AA68B53DD727F87D820853AD17FA07B3813F2A2C2ED1F43383E3BD88BC97BDFB`.
- Reconstructed Pascal `TXTWIND.PAS` SHA-256: `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`.
- Matrix Pascal probe `TWTRMX.PAS` SHA-256: `39923CF8610F636F772F16F83485A018CAA55689BE230A6EE8FCC94A74FA6647`; comparator SHA-256: `7C0A2547424D2092D9D481B481F73572AB8015B6585A50D4FDC76FB6F54BD312`.
- Production matrix harness `window_file.c` SHA-256: `A35D97137E62CDE27708D0C7097403A28A53BD519C5E389407940DB9D56DEA3F`; runtime smoke SHA-256: `FFEB87A1702966FF59D7E74EF699E28E9277F1967A6DDE3E5D56832911F485B`.
- Pinned raw capture [`TWTRMX.OUT`](../../pascal-compat/oracle-outputs/TWTRMX.OUT), 50 bytes, SHA-256 `CB3E5DC0E566AB16E17F1AF54688EF66B0DB895925CBE63423A0DEF18C7B9F88`, Git blob `0b5ebb7ff0092a86bc4ebfb1b2b8c900de18464a`; line endings are not normalized.
- Local test checkpoint: `af709383a13c13656e5e41a2ec3907d29256b684`, tree `67a4b5644626ab97f9d97e3cf563c2c618df01b7`. Published through the GitHub integration as [`00ee42b`](https://github.com/kerryhigh/zzt-port/commit/00ee42b2b1229eba7af82d92c691939640ec9814), parent `a2bdc790a8c8341e40f209ac8eeea9b483525909`; the tree matches, the branch points to the published commit, and all seven changed file blobs were read back and verified.

The compiled-Pascal fixture changes only resource-file setup and output capture; `TextWindowOpenFile` remains untouched. The production test invokes the actual shared engine routine. No numeric pointer, unread tail byte, or hardware-specific output is compared.
