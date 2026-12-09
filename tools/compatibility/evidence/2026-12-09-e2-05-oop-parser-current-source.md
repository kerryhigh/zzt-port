# E2-05 current-source OOP parser differential

## Result

The direct Turbo Pascal probe and current production parser matched all **2,837 inputs**: 775 `OopReadWord`, 524 `OopReadValue`, and 1,538 `OopReadLineToEnd` cases. The comparison includes consumed positions and returned bytes/values; it covers all byte values, truncation, and cursor positions. The focused production runtime suite passed with exit code 0. E2-05-AC002 remains partial; this refresh adds no acceptance case and closes no blocker.

## Oracle pin correction

The first current-source run stopped before the production comparison because the runner hashed the direct output's DOS CRLF bytes against the repository's LF-normalized oracle. The generated output contained 2,837 CRLF rows (239,527 bytes, SHA-256 `524126FBBC57D3BEB75783E87620AC70500780937D7325F91A6DCDA7B8EB2766`). Replacing each CRLF record ending with LF yields 236,690 bytes and exactly matches the pinned file `tools/compatibility/evidence/2026-12-01-e2-05-oop-parser.out` (SHA-256 `E6C1BE8BCFBEA77E497FBF10157EFE9772EBE4AEBEDC3E27E3AA2A36CEDEBDCB`). The runner now normalizes only record endings before hashing. It does not rewrite or relax the pinned oracle, and it still requires all 2,837 rows.

## Comparison and setup

- Fixture: `tools/pascal-compat/OOPPARSE.PAS`; production capture calls the shared `zoo_oop_read_word`, `zoo_oop_read_value`, and `zoo_oop_read_line_to_end` routines through `compare-oop-parser.js`.
- Direct Pascal: one engine compile, one probe compile, and one execution session. Canonical output matched the pinned oracle exactly.
- Direct differential: 775/775 word reads, 524/524 numeric reads, and 1,538/1,538 line reads matched. The comparator reports per-route counts rather than one aggregate field denominator.
- Production-only regression suite: one run, exit code 0.
- Oracle intervention: the probe supplies deterministic input bytes and records cursor/value/line output. `OOP.PAS` gameplay/parser semantics were not changed or instrumented. No clock, RNG, allocator address, or hardware output is compared.

## Reproduction

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopParserOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

Exit code: 0. Engine source revision tested: `bdc32971ae61308971c64f33b6a4a47ce99770c5`, tree `f736f6a5fab0238fd7c23d0cb5dd55285c3a1e2f`; the verification script's newline-only hash normalization was an uncommitted worktree change included in this checkpoint. Untouched `OOP.PAS` SHA-256: `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`; production `zoo_oop.c` SHA-256: `25C4EA0B5865ED67D6B8A78032A47CDE138D932C623BD5FDD6EFB0C35971211F`; `verify.ps1` SHA-256 after the fix: `F1C9A07F043EC7C08CA9FC55B295AC866D5B79A647E42AE8CD64EFEF7B97481A`.

Toolchain: Borland Turbo Pascal 5.5, `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0, executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7.

This is current-source supplemental evidence for E2-05-AC002 only. The frozen 58-case inventory and existing acceptance status are unchanged; no E2-10 integrated fixture, E2-11 clean-suite, or blocker closure credit is claimed.
