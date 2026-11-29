# E2-08-AC002: text-window close and restoration

**Result:** focused direct compiled-Pascal and production D/DP comparison passed. **AC002 remains partial.** No acceptance case was added and no E2-10 fixture credit is claimed.

## Compared behavior

The staged Turbo Pascal 5.5 program runs the original `TextWindowDrawOpen` to save a deterministic background and create the open-window screen, then runs the original `TextWindowDrawClose`. Its `VideoWriteText` and staged `VideoMove` boundary capture ordered cell writes and the final 80×25 screen.

The production harness calls LibZoo's actual `zoo_window_draw_close` for counters 0–9. It uses the actual `zoo_store_display`, `zoo_restore_display`, and `zoo_free_display` bodies extracted from `third_party/libzoo/src/libzoo/zoo.c` on every runtime-harness build. LibZoo independently snapshots the same deterministic background. The Pascal-generated open-window framebuffer is then used as the production harness's starting visible image, isolating the close/restoration path from opening-animation behavior.

The comparator checks all ten frames and the ordered `(x, y, attribute, CP437 byte)` write stream. It replays the Pascal write stream from the captured open image at each 198-write frame boundary and compares every byte of those intermediate screens against production snapshots. It also checks the final Pascal and production screens against the complete seeded initial framebuffer.

## Results

- **10/10** close frames matched, with **198 writes per frame**.
- **1,980/1,980** ordered cell writes and **7,920/7,920** event fields matched.
- **40,000/40,000** per-frame screen bytes matched (10 complete 80×25 snapshots).
- **4,000/4,000** final screen bytes matched and were restored to the original seeded framebuffer.
- Zero unexplained differences; the focused runtime compatibility suite exited 0.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TextWindowCloseOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Direct Pascal invocation in its fresh DOSBox-X session:

```text
TPC.EXE /B /EBIN /ISRC /USRC WNCLOSE.PAS > WNCLOSE.LOG
BIN\WNCLOSE.EXE
```

The focused command runs `tools/runtime-compat/verify.ps1` before the D/DP comparator. The direct Pascal compile/run, runtime suite, and comparator all exited 0.

## Instrumentation and limits

`verify.ps1` copies the reconstructed Pascal units into ignored `build/pascal-compat-window-close` staging. Its staged `VIDEO.PAS` uses a deterministic 80×25 byte framebuffer and converts `VideoMove` restoration into ordered cell-write callbacks. `WNCLOSE.PAS` itself runs the original open and close procedures; no reference drawing or restoration semantics are replaced. Production display-store/restore source is extracted unchanged from `zoo.c`; only the no-snapshot fallback's `zoo_board_draw_tile` symbol is stubbed, and this test always supplies a non-null snapshot so that fallback is unreachable.

The production harness starts from the Pascal-captured open image to focus this comparison on close behavior. This result verifies the tested classic text-window geometry, all ten close counters, and restoration to the seeded background. It does not verify every caller's modal-close policy or the complete gameplay-wide cell-write inventory; those remain within the open AC002 requirement.

## Source and tool identities

| Source or probe | SHA-256 |
|---|---|
| Clean reconstructed `TXTWIND.PAS` | `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A` |
| Clean reconstructed `VIDEO.PAS` | `79BECDF46717AF20002048C916A4F6274027F8FF6825DFEBB0F012E778E601CC` |
| `WNCLOSE.PAS` | `3FDE56F441B54A582102DA00F3A777033940DBF8642A154C37ABB0785F968EBF` |
| `compare-window-close.js` | `99C899650F750D70F57B5B894A39538B1020F2A58D0540CBE3602A01A6346855` |
| `window_close.c` | `6883A16BB1622E50BA12132FD70418B63DC9607518D648FC5041248FC267562C` |
| `extract_window_display.py` | `22D5900024CE84852E431DF093613C8BB702B763F7F1B71D7FA5681E5A2A2A16` |
| Clean `third_party/libzoo/src/libzoo/zoo.c` | `963E542C97C5DBBA9246A6C92D91FFD7D6908AC1F427051247D1961712B068FF` |
| `zoo_window_classic.c` | `6DA36723F1EC077A54CC0B7AA28123884E36608BC83B6D7B9E9096E41DA8061F` |

| Tool | Version / identity |
|---|---|
| Pascal compiler | Borland Turbo Pascal 5.5; `TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909` |
| DOSBox-X executable | File version `2022.09.0`; SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6` |
| Node.js | `v22.19.0` |
| Android NDK Clang | `18.0.3`, NDK `27.2.12479018` |

## Generated outputs

These outputs remain local under ignored `build` directories and are not redistributed:

| Output | Bytes | SHA-256 |
|---|---:|---|
| `WNCLOSE.OUT` | 12 | `DBE9514DFB12C1923AB18D8CB48CA21EBE070817164F68546CF5973DA20633DC` |
| `WNCLOCE.OUT` | 39,115 | `79385448BF223BBB88B71EE4A17C9B9400FC1416EB349CD0B4F222BBD85F4515` |
| `WNCLOOP.OUT` | 13,455 | `604F7FA441DF44EAE103D66C61B249BA12ADA06FFC5CD90D546E08B6EA779575` |
| `WNCLOSC.OUT` | 14,585 | `448BB33BA836678C44D3F9172191AEDDB8C3B58E211A956C362D6CBFBA894C33` |
| `window_close.wasm` | 3,221 | `37F1184868AE5EDDC52868049DF844204BC7BA039C952F844035474917DE7D8C` |

Tested local source commit: `47e31f9cf6e31ff726b262da791a0685a328df03` (tree `664f1e00f2b6a8f99e3639a18c8e3a10636bc096`). Public mirror: [`f48e912fbce9039c11310ecef89751e061103d45`](https://github.com/kerryhigh/zzt-port/commit/f48e912fbce9039c11310ecef89751e061103d45), same tree. The 54-case acceptance inventory is unchanged, and E2-08-AC002 remains partial.
