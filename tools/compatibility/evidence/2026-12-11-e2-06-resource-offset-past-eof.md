# Supplemental verification: resource entry offset past EOF

**Evidence:** direct compiled Pascal (**D**), source-derived interpretation (**S**), direct Pascal/production differential (**DP**), and production runtime regression (**P**). This verifies one malformed resource offset and does not add an acceptance case, close E2-06-AC002/AC004, add E2-10 fixture credit, or satisfy the clean-suite gate.

## Result

The fixture builds a valid `ZZT.DAT` resource header with one `TRUNC.HLP` entry whose file offset is 16 bytes past the end of the file. The unchanged Pascal `TextWindowOpenFile` successfully seeks there, increments `LineCount`, allocates a string, then encounters EOF on its first `BlockRead`. Two fresh Turbo Pascal 5.5 / DOSBox-X sessions repeated this seven-byte capture:

```text
01 01 00 01 00 00 00
```

The fields are open result `true`, `LineCount=1`, `EntryCount=1`, and post-call `IOResult=0`. The extra line's length and contents come from unread allocator memory and are not part of the compatibility claim.

The initial Pascal/production differential exposed a real engine mismatch: Pascal returned a one-line window, while production returned false with zero lines. The shared engine now adds one empty line when the resource offset or next record length read reaches EOF, preserving the defined Pascal open result and line count while representing undefined bytes with controlled zero-length content. After the fix, both focused comparisons matched **7/7 defined fields**. The runtime smoke asserts the direct result, and the production runtime suite passed **2/2** post-fix runs.

## Scope and remaining uncertainty

This is one offset beyond EOF. It does not verify offsets exactly at EOF, offsets within a partial resource header or record, every malformed offset value, non-EOF read errors, or all EOF transitions after ordinary records. Unread string length and payload bytes remain allocator-dependent; no numeric pointer or stale data byte is required to match.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TextWindowOffsetPastEofOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

The pinned focused command passed twice (exit code **0** each time). Each run starts two fresh direct Pascal sessions, checks the pinned output, runs the production runtime compatibility suite, and compares the capture against the shared `zoo_window_open_file` path. `node --check` for the comparator and smoke and `git diff --check` also passed.

- Turbo Pascal 5.5; `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- DOSBox-X 2022.09.0; `dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9.
- Final harness: ignored `build/runtime-compatibility/window_file.wasm`, 30,999 bytes, SHA-256 `123D9CBC2F0FE2EEF3C3ECE1D939A0F35B4D05C6BFAF6D74170C9042983B4D9F`.
- Reconstructed Pascal `TXTWIND.PAS` SHA-256: `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`.
- Shared production `zoo_window.c` SHA-256: `4C6738C88F7DFC83FBD8208DD60F0D7594A4058CC40D16EF73C7FE784A9D5AD7`.
- Direct probe `TWTOFF.PAS` SHA-256: `0DE569D6E7B23DD69E9A9DC48D21886293F66B12EE44929A8FCC509F30AAAA2C`; comparator SHA-256: `435AA8C9B15D07D4C62023A19C4E253DE48852D26E289FF6183651D5B95F5A0B`.
- Production capture harness `window_file.c` SHA-256: `9D0D76EDAE8C4C0B95CDD6148DCF63C7C5149A31F84EC69E95E5CF2216933028`; runtime smoke SHA-256: `17D0F9CBBD0EB0DD42C21A883D55FA38A4275B7B84FE381EA233BEF08C8511DF`.
- Pinned raw capture [`TWTOFF.OUT`](../../pascal-compat/oracle-outputs/TWTOFF.OUT), 7 bytes, SHA-256 `57A45C25A8FBDB03E35DC0D6AB7EB17DB06B9E6108B369700B420DBD7C0459D0`, Git blob `8c614a7d0e23a1e5dc810ffa099d3543a4043907`; line endings are not normalized.
- Local code checkpoint: `70a79db7f6ddaaa74204bc5752a84df381cb4a4e`, tree `508d3314601fac9387a33c159ee63c9496acb8b3`. Published via the GitHub integration as [`cf8a1cd`](https://github.com/kerryhigh/zzt-port/commit/cf8a1cd4e5a012dfedea7ac67de9d59598721a3d), parent `775f10fa42ab1c07e4dc917bfff3d964572ad40f`; the tree matches, the branch points to the published commit, and all eight changed file blobs were fetched and verified.

The direct fixture changes only the resource file and output capture; Pascal `TextWindowOpenFile` is not patched. Production executes the actual shared engine routine. No clean-suite, E2-10, or blocker-closure credit is claimed.
