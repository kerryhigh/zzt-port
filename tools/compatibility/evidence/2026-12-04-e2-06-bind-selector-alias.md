# E2-06: `#BIND` selector alias and script-byte differential

**Result:** focused D/DP/P evidence passed for the five existing selector scenarios. E2-06-AC001 through AC004 remain partial, and no acceptance case or blocker is closed.

## Captured behavior

The existing `BINDSEL.PAS` probe already executes `OopExecute` for `OTHERS` from stat 1, `ALL` from stat 2, the first case-insensitive named target, a missing target, and `OTHERS` from stat 2. This extension records the existing cycle and source-length fields plus the selected target stat, each of the first three stats' `DataLen`/`DataPos`, every non-null pairwise data-pointer alias relation, and 96 bytes read through the executing stat's script pointer. It does not compare numeric pointers. The five routes expose 114 script bytes in total per capture; unused capture slots are zero-filled by the probe and are not treated as script data.

The reconstructed source routine `OopReadChar` reads bytes by zero-based memory offset. The initial probe draft used one-based Pascal string indexing and therefore shifted the visible script bytes by one. That probe error was corrected before the passing comparison. No production behavior or expected oracle output was changed to accommodate the failed draft.

## Verification

- Two fresh direct Turbo Pascal 5.5 sessions produced identical 1,250-byte captures; SHA-256 for both is `9a49f4f65192761980b647c0cdbe0227c29befab8ae8a95101bd978dba7958e4`.
- The checked-in DOS CRLF outputs are 1,250 bytes in the working tree. Git's configured line-ending normalization stores each LF blob as 1,245 bytes with blob SHA `4f1569daf25163c7a8efc97f3ac17832e9fbbf89`; both direct captures have the same normalized blob.
- Each Pascal capture has five selector rows of 111 fields. Each production differential matched 555/555 fields: cycle values, selected target, three stat lengths/positions, three logical alias relations, and all 96 captured byte slots per row.
- The shared production runtime suite passed (exit 0). The production harness tracks source-buffer release behavior and compares logical aliases; it does not compare host addresses.
- The direct probe retains the existing `WorldCreate`/`BoardCreate` setup and sequential `GetMem` script allocations. This verifies one controlled allocation layout, not the remaining E2-06 allocation/free histories.
- The result adds no acceptance case, integrated replay fixture, clean-suite credit, or blocker-closure credit.

Toolchain used: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2026.10.01 (`C:/DOSBox-X/dosbox-x.exe`, SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 Clang 18.0.3 for the production WebAssembly runtime harness; Node.js v22.19.0.

## Evidence and reproduction

- Direct Pascal outputs: [capture A](2026-12-04-e2-06-bind-selector-alias-a.out) and [capture B](2026-12-04-e2-06-bind-selector-alias-b.out).
- Probe: `tools/pascal-compat/BINDSEL.PAS`.
- Production capture: `tools/runtime-compat/oop_label.c::run_oop_bind_selector_case`.
- Comparator: `tools/pascal-compat/compare-oop-bind.js`.
- Focused command:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -BindSelectorAliasOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

The command reruns the production runtime suite, compiles and executes both fresh Pascal captures, checks byte-identical repeat output, and compares each capture with the shared production implementation.
