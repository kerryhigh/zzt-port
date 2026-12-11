# E2-06: middle-line `TextWindowEdit` split preserves shifted aliases

**Evidence:** direct compiled Pascal (**D**), direct Pascal/production differential (**DP**), and production runtime regression (**P**). Supplemental for E2-06-AC002, AC003, and AC004; all three acceptance cases remain partial.

## Result

The probe starts with three lines, `ONE`, `ABCDE`, and `THREE`, retains the original line allocations, then sends `Down`, `Right`, `Right`, `Enter`, and `Escape` through the original `TextWindowEdit` route. Splitting the middle line leaves the original first allocation at line 1 and the original middle prefix allocation at line 2; the suffix `CDE` occupies line 3 and the original third allocation shifts to line 4. The capture checks all six pairwise identity relations among the four live line allocations and records the exact line lengths and bytes: `ONE`, `AB`, `CDE`, `THREE`.

Two fresh Turbo Pascal 5.5 / DOSBox-X sessions produced the same **70-byte** raw DOS capture (SHA-256 `2F2DC9131BE836B1CDF2021A9D944FE3105ECDE82565C988D46C8CA79467C20`). The normalized pinned output is **69 bytes** (SHA-256 `923E28758A8A40D8756AFB87AD25A21F6D626070F41CFAA9AB41C7F4D13D6532`). The direct differential matches **28/28 fields**, including line count, allocation-identity relations, pairwise distinctness, lengths, and bytes. The production runtime smoke passes, and the complete focused runtime compatibility suite exits 0. This route has no unexplained mismatch.

This measures one shifted-array history. It does not establish general TextWindow allocation-history behavior or close AC002, AC003, or AC004. It adds no acceptance ID, integrated fixture, clean-suite credit, or blocker-closure credit.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorStatTextBranchesOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

Exit code: **0**. The verifier stages a copy of the reconstructed source, runs two fresh DOSBox-X captures, checks repeatability and the pinned output, rebuilds/runs the shared production harness, executes the focused runtime suite, and compares the actual shared editor path to the direct Pascal result. The production smoke and comparator invoke `zoo_window_edit_begin` / `zoo_window_edit_key`.

- Turbo Pascal 5.5; `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; `TURBO.TPL` SHA-256 `98D24B53817139CB83B7F4ED2723DE103772AF93A43C9E1E9D8D6D01298B6949`.
- DOSBox-X 2022.09.0; `dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9.
- Production capture harness: ignored `build/runtime-compatibility/editor_flood_fill.wasm`, 65,335 bytes, SHA-256 `215597C9931504AB7DD053AFB4D677C6D7BAD4D7CBAF6BCBE40BD22BD2380C45`.
- Untouched Pascal reference `TXTWIND.PAS` SHA-256 `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`.
- Shared production `zoo_window.c` SHA-256 `DCD4385FB3174C7C111BB09185013F2C7A53BA4A87641722A35E0355DE933400`.
- Probe SHA-256 `9B3B9487423E6F50C3C5DA58663526D0C1552A7768A3C617054C5731EF291028`; comparator SHA-256 `498FC8B45106B4A7C86C71FC048EB9A0DFDEBD23B588E61E181DD0BAA839C3AB`.
- Pascal verifier SHA-256 `0D79A5431C6E3D959F27E3FF0CFDC656056F123CA094B250DB67BA8DCC775877`; production capture harness SHA-256 `7688290AA74E45C7CCE2AB19D63B1263828AE7F877A50E02C298F580E595750E`; runtime verifier SHA-256 `5FC14CA9A531C6FF80B692885FCA14AB5AFD8A431F2C1FE5F69A149678206636`; production smoke SHA-256 `E77CEA91B11C368FE3D38A97A8765CB8495E249E4A4BFB4403EDA5034009DB07`.
- Pinned normalized output: [`EDTMID.OUT`](../../pascal-compat/oracle-outputs/EDTMID.OUT), 69 bytes, SHA-256 `923E28758A8A40D8756AFB87AD25A21F6D626070F41CFAA9AB41C7F4D13D6532`, Git blob `214f87fd55aa24d0930b5212aeb9b598a8d4507e`.
- Local source/test checkpoint: `e3e7cf0f912499046398ee0da328044916ae8fab`, tree `50068dd3ded4cdcdab40a29956a43cd1ad3e1fd3`; published checkpoint: [`2068ab658553e1a2cb43734135ed0e2f25bab5cd`](https://github.com/kerryhigh/zzt-port/commit/2068ab658553e1a2cb43734135ed0e2f25bab5cd), same tree.

Raw DOS output uses CRLF; the pinned text capture uses LF and the verifier normalizes only line endings. The probe is staged outside the clean reference tree. `TXTWIND.PAS` itself and the production gameplay/editor routine are unchanged. The Pascal fixture initializes the three lines and injects only the deterministic key tape through the existing input hook; capture hooks observe state after the original routine. The production harness executes the shared editor functions. Alias evidence is represented as identity booleans and observed line bytes; no numeric segment:offset or host pointer equality is required.
