# E2-08 text-window missing-label and selection-link paths

**Result:** focused D/DP pass for the two label branches that previously had production-only checks. E2-08-AC002 remains partial; no new acceptance case, E2-10 fixture, clean-suite, or blocker-closure credit is added.

**Verification date:** 2026-12-10  
**Probe implementation commit:** `ad00b3f72be302892d5eb97c843e6ba5f8000e5a` (tree `351eb84ffffc969a99305ba82ff2945203b6e67e`)  
**Published checkpoint:** [`02e530830428cf973ca83991eb7a81e4f9fb35af`](https://github.com/kerryhigh/zzt-port/commit/02e530830428cf973ca83991eb7a81e4f9fb35af), parent [`bc924bdadf6abb203aadf1d8f4cab22092ae0d54`](https://github.com/kerryhigh/zzt-port/commit/bc924bdadf6abb203aadf1d8f4cab22092ae0d54), same tree.

## Behavior compared

The compiled original `TextWindowSelect` now runs four controlled cases: the existing mixed-case and prefix jumps, an unmatched label, and hyperlink-as-select. It records `LinePos`, `TextWindowRejected`, the remaining input key, `Hyperlink`, ordered `VideoWriteText` calls, and the final 80×25 virtual screen.

- Mixed-case and prefix jumps still match: each selects the expected one-based Pascal line and redraws it.
- Missing label accepts Enter, leaves Pascal `LinePos=1`, leaves Enter pending (`13`), and does not set `TextWindowRejected`. Production retains zero-based `line_pos=0`; `zoo_window_hyperlink` requests close and leaves the hyperlink empty.
- Hyperlink-as-select accepts Enter, leaves Pascal `LinePos=1`, leaves Enter pending, and stores `mIxEd`. Production retains `line_pos=0`; `zoo_window_hyperlink` requests close and stores the same `mIxEd` target.

The line positions above differ by the expected Pascal one-based versus LibZoo zero-based convention. The comparison checks the resulting location, close request, preserved link, draw writes, and framebuffer. It exercises the original selector and the shared production hyperlink handler, not the full modal animation/close caller or its screen-restore policy; those caller paths remain outstanding under AC002.

## Verification

- Compiled-Pascal cases: **4/4** matched (the two previous jump cases were rerun; the missing-label and selection-link branches add the new Pascal evidence).
- New branches: **2/2** outcomes matched, including Enter/rejection state and stored hyperlink text.
- Ordered text-window cell writes: **5,112/5,112**; `(x, y, attribute, CP437 byte)` fields: **20,448/20,448**. Mixed/prefix emitted 1,704 writes each; missing/select emitted 852 each.
- Final 80×25 character/attribute bytes: **16,000/16,000**.
- Unexplained mismatches: **0**.
- Direct Turbo Pascal sessions: **1**; focused production differential: **1**; shared runtime compatibility suite: **passed**. This is not a full clean-suite run.

## Staging interventions

`tools/pascal-compat/verify.ps1 -TextWindowLabelOnly` stages a copy of the reconstructed source under ignored `build/pascal-compat-window-label/SRC`. The staged `VIDEO.PAS` uses the deterministic virtual framebuffer already used by the Scroll probe. In staged `TXTWIND.PAS`, an opt-in input tape writes Enter, then Escape, only after the original `InputUpdate` inside `TextWindowSelect`; matched jumps consume Enter before Escape, while missing/select finish on Enter. The original selector, label scan, hyperlink assignment, and draw routines are not modified. The probe captures the existing display callback and does not alter expected results.

The production harness calls `zoo_window_draw_text` and `zoo_window_hyperlink` from the shared classic-window implementation on the same document text and seeded screen. It redraws after matched jumps and retains the initial draw for close-request cases. Small file-close/I/O stubs remain unrelated harness setup. No Pascal gameplay semantics or production engine routine was patched for this test.

## Reproduction

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -TextWindowLabelOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

The command exited **0** after compiling/running the direct Pascal probe, rebuilding and passing `tools/runtime-compat/verify.ps1`, and passing `compare-window-label.js` against the production WASM harness.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); PowerShell 7.6.9; Node.js v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 / Clang 18.0.3. Proprietary toolchain binaries remain external and are not redistributed.

## Retained oracle outputs

The exact direct-Pascal outputs are retained with CRLF bytes:

| Output | Bytes | SHA-256 |
|---|---:|---|
| [`WINLAB.OUT`](2026-12-10-e2-08-text-window-label-close-select.out) | 78 | `4A7989197CD334F170AA004DB25B137AC61230F98CAA2B284491E65170DCC9E3` |
| [`WINLABCE.OUT`](2026-12-10-e2-08-text-window-label-close-select-events.out) | 99,786 | `747B431E371D731F64F2CBEBF988488BE17AB3A8B121F1AAF5A8AA2A873C33E1` |
| [`WINLABSC.OUT`](2026-12-10-e2-08-text-window-label-close-select-screen.out) | 54,432 | `752197B49C3A64436932055D8960A46C8CD03D96D47CDBAF95C5B64E88949510` |
| `window_label.wasm` (generated) | 6,046 | `A6228ED1E05EDB29D822239F46D3F55F035D4A5486A95351F70318A311A41B25` |

Clean reconstructed reference source hashes: `TXTWIND.PAS` `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`; `VIDEO.PAS` `79BECDF46717AF20002048C916A4F6274027F8FF6825DFEBB0F012E778E601CC`. Probe hashes: `WINLABEL.PAS` `61BEBD2B7F1196FE4BCEC132BFF11DEA7938C7E2D2BA8F10BD25FD4E12C94DBE`; comparator `compare-window-label.js` `F0CB11182180A3B01F0CA77BDE1D4C3DAF91758F689CBC089B91C9E20D889CBB`; production harness `window_label.c` `5070F04F6F253ABA4CFAA1880295DE068E55D8124E40B20824391CE7961A3253`; runtime verifier `verify.ps1` `E42657553064E2BF8E5B57FAD2A15D94660259D45F54EA8853810395136554C6`.

The direct compiled-Pascal evidence and production comparison are distinct from source-derived expectations and production-only regressions. This result fills the already named missing-label and selection-link gaps only; AC002 remains partial because its complete 80×25 draw/caller coverage is still open.
