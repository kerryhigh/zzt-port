# E2-06 repeated TextWindowEdit end split

This supplemental probe extends the existing TextWindowEdit start/end split checks with two consecutive Enter presses at the end of a line. It adds evidence to E2-06-AC002, AC003, and AC004 only; it adds no acceptance ID, integrated fixture, clean-suite credit, or blocker closure.

## Observed Pascal behavior

Starting with `ABCDE`, five Right keys position the cursor at the end. The first Enter creates an empty second line; the second Enter splits that empty line, creating a third empty line. Escape is observed while all three lines still exist. After the edit loop, `TextWindowEdit` executes one cleanup block: if the last line is empty, it disposes that line and decrements `LineCount` once. The final state is therefore two lines, `ABCDE` and an empty line.

The per-key trace captures line counts 2 after the first Enter, 3 after the second Enter, and 3 after Escape. The final capture records 2 after routine cleanup. This verifies the original routine's one-line cleanup behavior and the associated repeated allocation/free sequence. The original `TXTWIND.PAS` routine was not changed.

## Evidence classes and results

| Class | Result |
| --- | --- |
| **D — direct compiled Pascal** | Two fresh Turbo Pascal 5.5 / DOSBox-X sessions repeated the expanded final-state output and per-key trace byte-for-byte. `EDTEDGE.OUT` is 120 raw bytes, SHA-256 `F320C7FC54958FA9FCC906BF746614AE74936BBB1269A62867971FFDF8A5CE75`; the normalized pin is 117 bytes, SHA-256 `01FA46451D6889E4B7119FDBD1105EC2EB35154EC28A326F7B6C3DA921D3B271`, Git blob `4bfa785d9b15f04ea53275e54531c799d5b7a71b`. `EDGEDKEY.OUT` is 229 raw bytes, SHA-256 `4FB4325D51CB52E0073FF7B5EF8879F972AE6E6695251C83B6BCC9B5DE5C88A2`; the normalized pin is 209 bytes, SHA-256 `6F3C0E82F83BE667127D6795670020C669F1A0724F26B6CC58FB89C5F03816EC`, Git blob `2a28956536630c265e754de6b2f224749a5108ec`. The key trace is **D-only** and is not separately compared against production. |
| **S — source-derived** | `TXTWIND.PAS:511-513` contains a single trailing-empty-line disposal and one `LineCount` decrement after the edit loop. |
| **DP — direct differential** | The three final split states (start, one end split, repeated end split) matched the actual shared `zoo_window_edit_begin` / `zoo_window_edit_key` path: 3/3 routes and 51/51 fields. |
| **P — production regression** | The focused shared-engine runtime compatibility suite passed, exit code 0. |

The repeated-end final row is `3 2 1 0 1 5 65 66 67 68 69 0 0 0 0 0 0`: two lines remain, the original `ABCDE` allocation remains first, and the second line is empty. No numeric Pascal pointer values are compared.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorStatTextBranchesOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
node --check tools/pascal-compat/compare-editor-stat-text.js
node --check tools/runtime-compat/editor-flood-fill-smoke.js
git diff --check
```

The focused Pascal verifier ran two fresh captures, checked repeatability and the pinned outputs, then compared all three final-state routes. The production harness calls the real shared editor functions. The Pascal probe supplies only a deterministic key tape and output observation hook in a staging copy. `TXTWIND.PAS` gameplay semantics were not changed. This focused run is not the E2-11 clean-staging verification suite.

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), `TURBO.TPL` SHA-256 `98D24B53817139CB83B7F4ED2723DE103772AF93A43C9E1E9D8D6D01298B6949`, DOSBox-X 2022.09.0 SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`, NDK 27.2.12479018 / Clang 18.0.3, Node v22.19.0, Python 3.13.7, and PowerShell 7.6.9. The focused runtime WASM was 66,421 bytes, SHA-256 `F4DC342214E7D3EFB1BFC3D204C4B4A114CF6F670EB04C4710FAF2BE5D025960`.

Source hashes: untouched Pascal `TXTWIND.PAS` `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`; shared production `zoo_window.c` `DCD4385FB3174C7C111BB09185013F2C7A53BA4A87641722A35E0355DE933400`; probe `EDTBRCH.PAS` `5479D4C949348321403BFC81BAC24CF370441C6DC7DE2BB76864F5F3D2DE7767`; comparator `compare-editor-stat-text.js` `4430F210886BF77C2EDB447165DE7A97567B9A5429393536468B174F4AF57AF0`; Pascal verifier `verify.ps1` `05EB5D3119D1E78B02639C71C1A0F8327E0966B02452B39049AB5BBDB0ACB0CB`; production harness `editor_flood_fill.c` `C1242CCC538E2E3CFDC8958B2E88924475DB10A5D32BC0596140D9300F30FB96`; runtime smoke `editor-flood-fill-smoke.js` `135804EB1C850C02CFEE30744FF16B8C7C8DED4621990F4D1EC69A6DB02FC7D1`; runtime verifier `verify.ps1` `B43A05E05EAFA92E1C6FD47CE13AE439806BC47233C279691DC9DEE594A22550`.

## Milestone accounting and provenance

The frozen inventory remains 58 cases. E2-06-AC002, AC003, and AC004 remain partial; E2-06 remains open. This record adds zero inventory cases and zero E2-10 fixture or clean-suite credit. It reports zero unexplained mismatches for this focused run.

The source/test checkpoint is local commit `4fabe8bd10b8f89de250f0e63a5f7c6854c9e78f`, tree `67a308918d6c4cd72656890a5d4cb16d1234b4c2`. The GitHub integration published the same tree as [`d74b3cc`](https://github.com/kerryhigh/zzt-port/commit/d74b3ccfd43c30dde3e8c30dd41ba7b8d70bcfff), parented on remote `743d49b7c8374fd9718b8a3cc00da4e95f357194`; all six changed file blobs were read back and matched local hashes. The evidence note and generated report are a separate documentation checkpoint.
