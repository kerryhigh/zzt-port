# E2-06 current-source `#BIND` selector and alias matrix

**Evidence:** direct compiled Turbo Pascal 5.5 (**D**), direct Pascal/production comparisons (**DP**), and the production runtime compatibility suite (**P**). Supplemental to E2-06-AC001 through AC004; all remain partial and E2-06 remains open.

## Result

The five existing selector routes (`OTHERS`, `ALL`, named target cases, and missing-target cases) were run in two fresh direct Pascal sessions. Both 1,250-byte captures were byte-identical. Each production comparison matched all five cases across 111 fields per case, including cycle/state fields, `DataLen`/`DataPos`, logical alias relationships, and 96 captured script bytes. Both comparisons passed (10/10 repeated cases, 1,110/1,110 fields total), and the runtime suite exited 0. No unexplained mismatch was found; this does not complete the other E2-06 allocation histories.

## Reproduction and capture

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindSelectorAliasOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

Session 1's raw direct Pascal output is [`2026-12-09-e2-06-bind-selector-current-source.out`](2026-12-09-e2-06-bind-selector-current-source.out), 1,250 bytes, SHA-256 `9a49f4f65192761980b647c0cdbe0227c29befab8ae8a95101bd978dba7958e4`. The runner compared session 2's output byte-for-byte. Raw DOS text uses CRLF; the tracked text artifact is normalized to canonical LF by repository attributes.

## Setup, source, and tools

- Local source revision: `1e3951b9bdcf95222d0dfaf1bf0d9c345dea7a79`; tree `742a4391b3ea9a89627740b23be0d76a038f5910`.
- The probe controls world/board/stat setup and a quiet `VideoWriteText` callback, then runs original `OopExecute` for the selector matrix. No Pascal gameplay semantics were modified. The comparison uses logical alias identities rather than numeric pointers.
- Reconstructed `GAME.PAS` SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; `OOP.PAS` SHA-256 `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`; see `tools/compatibility/reference_source_hashes.sha256`.
- Probe `BINDSEL.PAS` SHA-256 `CB38CCD6B5B372ED44DD7E7826E50DEB5E12BAAAE8F9EEFA88FD06D3AF313993`; comparator `compare-oop-bind.js` SHA-256 `EE3EDB33223B9EF64B03555429D32DC87BDF09E4F92B1FE7F2C82CDFDC460AAD`.
- Production capture `build/runtime-compatibility/oop_label.wasm`: 100,055 bytes, SHA-256 `503778B38126143D5F432ACB74F0B3B196A5786FA787EB7CFA6AA5750CFBA256` (ignored generated artifact); `zoo_oop.c` SHA-256 `25C4EA0B5865ED67D6B8A78032A47CDE138D932C623BD5FDD6EFB0C35971211F`.
- Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0 SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node.js `v22.19.0`; Python `3.13.7`.

This is evidence for these five existing selector routes only. It adds no acceptance case, E2-10 fixture credit, E2-11 clean-suite credit, or blocker closure. Other allocation, alias, and cleanup histories remain open.
