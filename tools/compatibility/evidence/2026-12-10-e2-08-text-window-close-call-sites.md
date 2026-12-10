# E2-08 text-window close call-site verification

**Result:** the two frozen `TextWindowDrawClose` cell-write sites have direct compiled-Pascal and current production differential evidence. E2-08-AC002 remains partial and E2-08-AC005 remains pending; this adds no top-level acceptance case and no integrated replay credit.

## Frozen source rows

| Inventory ID | Reconstructed Pascal location | Statement |
|---|---|---|
| `E2-08-CELL-TXTWIND-0136` | `third_party/reconstruction-of-zzt/SRC/TXTWIND.PAS:136` | `VideoWriteText(TextWindowX, TextWindowY + iy, $0F, TextWindowStrTop);` |
| `E2-08-CELL-TXTWIND-0137` | `third_party/reconstruction-of-zzt/SRC/TXTWIND.PAS:137` | `VideoWriteText(TextWindowX, TextWindowY + TextWindowHeight - iy, $0F, TextWindowStrBottom);` |

These are the top- and bottom-border writes in the close animation. The capture is attributed to these lines by the untouched Pascal routine and its deterministic video boundary hook; the output format itself does not add call-site tags.

## Direct Pascal and production comparison

The focused `WNCLOSE.PAS` probe ran the original `TextWindowDrawOpen` and `TextWindowDrawClose` routines against a deterministic 80×25 byte framebuffer. The production WebAssembly harness used the current `zoo_window_draw_close` implementation and the production display snapshot, restore, and free functions. The Pascal-captured open image seeded the production close test so the comparison isolates close and restore behavior.

- **10/10** close animation frames matched.
- **1,980/1,980** ordered `(x, y, attribute, CP437 byte)` writes matched, across **7,920/7,920** fields.
- **40,000/40,000** per-frame screen bytes matched.
- **4,000/4,000** final screen bytes matched the original seeded framebuffer.
- The focused runtime compatibility suite passed once; direct Pascal compilation/execution and the D/DP comparator exited 0.
- This was one fresh Pascal session, not a repeatability test. No engine blocker or integrated-fixture closure is claimed.

## Reproduction

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TextWindowCloseOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The probe's compile/run commands are `TPC.EXE /B /EBIN /ISRC /USRC WNCLOSE.PAS` and `BIN\WNCLOSE.EXE`. The verifier runs `tools/runtime-compat/verify.ps1` and then `node tools/pascal-compat/compare-window-close.js` with the four Pascal outputs and `build/runtime-compatibility/window_close.wasm`.

## Oracle intervention and limits

The reconstructed `TXTWIND.PAS` gameplay and drawing routines are unmodified. The verification staging copy of `VIDEO.PAS` supplies the deterministic framebuffer and captures `VideoWriteText`/`VideoMove` writes. The production harness starts from the captured open image and extracts the display snapshot/restore/free function bodies from `zoo.c`; only an unreachable no-snapshot fallback symbol is stubbed. The test covers the configured classic close geometry and restoration route. Other callers, modal close policies, and the wider cell-output inventory remain open under AC002/AC005.

## Preserved raw Pascal outputs

The four checked-in `.out` files are the fresh compiler/runtime capture and retain their original bytes (including CRLF line endings):

| File | Bytes | SHA-256 |
|---|---:|---|
| `2026-12-10-e2-08-text-window-close-result.out` | 12 | `DBE9514DFB12C1923AB18D8CB48CA21EBE070817164F68546CF5973DA20633DC` |
| `2026-12-10-e2-08-text-window-close-events.out` | 39,115 | `79385448BF223BBB88B71EE4A17C9B9400FC1416EB349CD0B4F222BBD85F4515` |
| `2026-12-10-e2-08-text-window-close-open-screen.out` | 13,455 | `604F7FA441DF44EAE103D66C61B249BA12ADA06FFC5CD90D546E08B6EA779575` |
| `2026-12-10-e2-08-text-window-close-frames.out` | 14,585 | `448BB33BA836678C44D3F9172191AEDDB8C3B58E211A956C362D6CBFBA894C33` |

## Tested source and tool identities

| Item | SHA-256 |
|---|---|
| Clean reconstructed `TXTWIND.PAS` | `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A` |
| Clean reconstructed `VIDEO.PAS` | `79BECDF46717AF20002048C916A4F6274027F8FF6825DFEBB0F012E778E601CC` |
| `WNCLOSE.PAS` | `3FDE56F441B54A582102DA00F3A777033940DBF8642A154C37ABB0785F968EBF` |
| `compare-window-close.js` | `99C899650F750D70F57B5B894A39538B1020F2A58D0540CBE3602A01A6346855` |
| `window_close.c` | `6883A16BB1622E50BA12132FD70418B63DC9607518D648FC5041248FC267562C` |
| `zoo_window_classic.c` | `3EB8014A64BBC0F3C3280A255D04CAD0E9BECDAD100B5F33239DDA0F42B64313` |
| `zoo.c` | `F0C9386219231DC27ED08A5769D3CED44F9CF8B9FE1E3C235E930C5A9EC55442` |
| `window_close.wasm` (ignored build output) | `5517A42F454EAD71755347FDF561C724DCC69435B49A7CC97D2E4FAE9F83CAD9` |

Turbo Pascal 5.5 and DOSBox-X 2022.09.0 were used, with the same compiler and emulator identities recorded in [the earlier close/restore verification](2026-11-28-e2-08-text-window-close-restore.md). The new raw captures and source-to-inventory mapping are retained here; the earlier report contains the original detailed tool hashes and instrumentation history.
