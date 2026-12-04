# E2-06 TextWindow resource lookup precedence

Date: 2026-12-04  
Evidence: **D+S+DP+P**  
Status: supplemental focused verification. No frozen acceptance case, integrated replay fixture, clean-suite credit, or blocker closure.

## Question

For a valid `ZZT.DAT` resource header, how does the original `TextWindowOpenFile` choose between an embedded resource and an external `.HLP` file?

## Reference and production paths

- Untouched reconstructed reference: `third_party/reconstruction-of-zzt/SRC/TXTWIND.PAS`, SHA-256 `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`.
- Pascal routine: `TXTWIND.PAS::TextWindowOpenFile` (lines 518–603).
- Shared production routines: `third_party/libzoo/src/libzoo/zoo_window.c::zoo_window_load_resource_data_header`, `zoo_window_find_resource_data`, and `zoo_window_open_file`.

The source uppercases the requested path, loads the resource header lazily when `EntryCount=0`, scans every resource entry, and retains the last case-insensitive filename match. A leading `*` sets a negative entry position and bypasses the table. If there is no positive match, it opens the normalized filename externally.

## Controlled probe

`tools/pascal-compat/TWPRES.PAS` calls the original `TextWindowOpenFile` and `TextWindowFree` routines without modifying `TXTWIND.PAS` or other reference gameplay semantics. The probe creates a valid `ZZT.DAT` with two `DUP.HLP` entries, writes distinct `FIRST` and `SECOND` payloads at their declared offsets, creates external `DUP.HLP` and `FALLBACK.HLP` files, then resets `ResourceDataHeader.EntryCount` to zero so the original routine reads the on-disk header.

The three requests are:

| Request | Pascal result | Route verified |
|---|---|---|
| `dup.hlp` | `SECOND` plus the original blank and `@` terminator rows | Case-insensitive match; the last duplicate entry wins over the first entry and same-name external file. |
| `*DUP.HLP` | `EXTERNAL` | The `*` prefix bypasses the matching embedded resource. |
| `fallback.hlp` | `FALLBACK` | A name absent from the loaded resource header falls back to the external file. |

The captured route records include each line count, cached entry count, line length, and line byte. The pinned direct output is 42 bytes, SHA-256 `1CBDF8F01EE38E3BFCFD2C10BFF6040A44B52BF2290DFA995F119AAB85ED0779` at `tools/pascal-compat/oracle-outputs/TWPRES.OUT`.

## Results

- **D:** 2/2 fresh Turbo Pascal 5.5 / DOSBox-X sessions completed and produced byte-identical output.
- **DP:** the focused comparator matched all 42/42 capture bytes. The production driver opened `ZZT.DAT` twice and the external files twice, with no rejected path; the final open succeeded, the cached entry count was 2, and the final IOResult was 0.
- **P:** the focused `TextWindowFileOnly` run, including the production runtime suite, exited 0. The runtime smoke independently asserts the three expected outputs and route counts.
- **S:** the direct outcomes agree with the original source's full-table scan, `*` bypass, and no-match external fallback order.
- Unexplained mismatches: **0**.

Command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TextWindowFileOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`), Node v22.19.0, and Python 3.13.7. Production WASM SHA-256: `A2659B53B5DECA12F975AD29B9DFC0583AC5C8C5F92305E2E98C17C7DC555DB1`.

The committed probe revision is `15e1d4bc83746943e1ee4d7d85d7c8e49fed3a2a` (tree `cfbe8609920dee1c9d6dfd75628dfb35cb668deb`). Its direct Pascal fixture SHA-256 is `29C518F4A15F9D921CAF82F5E571EF4CB9F477AD422CA83CE09C671038FDD2DD`; comparator SHA-256 is `EEFB80C144E831A6AAF16169D1FA48737855F5A847FA85717F134F35E9BBC8AD`.

## Limits

Malformed or truncated `ZZT.DAT` headers, invalid offsets, and a matched but unreadable embedded payload competing with an external file were not exercised. Those cases have no frozen acceptance ID and remain optional investigation. Text editing, help-file writes and round trips, other file errors, integrated gameplay, and the final clean suite remain open under their existing checklist requirements. E2-06 remains partial.
