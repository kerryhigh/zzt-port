# E2-08-AC002: text-window append and formatted-line differential

**Result:** focused direct compiled-Pascal and production differential passed after correcting one renderer discrepancy. **AC002 remains partial.** This probe adds no acceptance case and receives no E2-10 fixture credit.

## Scope and implementation

The probe exercises the reconstructed Pascal `TextWindowInitState`, `TextWindowAppend`, `TextWindowDraw`, and `TextWindowFree` routines. The production harness links the real LibZoo `zoo_window_append`, `zoo_window_draw_text`, `zoo_window_draw_line`, `zoo_window_line_at`, and `zoo_window_close` routines. A bounded deterministic arena supplies production `malloc`, `realloc`, and `free`; it preserves the append/reallocation sequence needed by this probe without depending on host pointer values. The Pascal-heap alias release hook is a no-op behind the null-alias guard because these cases do not create aliases.

The Pascal capture records ordered `(x, y, attribute, CP437 byte)` cell writes and the final 80×25 character/attribute framebuffer. The C capture records the same values. Each case starts from the same deterministic framebuffer pattern.

The first differential run exposed a four-column discrepancy in the production `$Centered` line: production wrote the first centered glyph at x=29 while Pascal wrote it at x=25. The Pascal source computes the start coordinate from the window's left edge and the full line length including `$`; LibZoo had applied the regular four-column inset again. `zoo_window_draw_line` now subtracts that already-applied inset from the centering offset. The rerun below passed.

## Cases and result

| Case | Pascal operation | Production operation | Result |
|---|---|---|---|
| `empty` | Append and draw one empty line | `zoo_window_append` with empty input, then draw | Passed |
| `full50` | Append a 50-byte line ending with CP437 bytes `0x80, 0xFF` | Append the identical 50 bytes and draw | Passed |
| `over50` | Append a `string[50]` containing the 50-byte prefix | Production receives that prefix plus one extra byte; `zoo_window_append` must clamp to 50, then draw | Passed |
| `multiple` | Append `First line`, `$Centered`, `Last line`; select the second line | Append the same lines, select the corresponding zero-based line, then draw | Passed; the centering defect was found here and fixed |

The final comparison matched **4/4** result rows, **3,403/3,403** ordered cell writes (**13,612/13,612** event fields), and **16,000/16,000** final screen bytes. There were zero unexplained differences after the fix.

## Reproduction

Focused command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TextWindowAppendOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Direct Pascal invocation in a fresh DOSBox-X session:

```text
TPC.EXE /B /EBIN /ISRC /USRC WNAPPEND.PAS > WNAPPEND.LOG
BIN\WNAPPEND.EXE
```

The focused command also ran `tools/runtime-compat/verify.ps1`; the runtime suite exited 0. The direct Pascal compile/run, runtime suite, and differential comparator all exited 0 on the passing rerun.

## Oracle interventions and source identity

The runner copies the reconstructed source into ignored `build/pascal-compat-window-append` staging before applying instrumentation. `VIDEO.PAS` receives the same deterministic virtual-framebuffer hook used by the focused Scroll probe. `TXTWIND.PAS` receives the existing controlled modal-exit variable at `TextWindowSelect`; this probe calls `TextWindowDraw` directly and does not call `TextWindowSelect`, so the injected selector path is not executed. The original append, format, draw, and free routines remain unchanged in the reference staging copy. No expected oracle output was edited to match production.

| Source or probe | SHA-256 |
|---|---|
| Clean reconstructed `TXTWIND.PAS` | `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A` |
| Clean reconstructed `VIDEO.PAS` | `79BECDF46717AF20002048C916A4F6274027F8FF6825DFEBB0F012E778E601CC` |
| `WNAPPEND.PAS` | `AF9CC89705BE9327DC4C1499F3A27B76A6884B6D2E00AEB02795297414A6D180` |
| `compare-window-append.js` | `9CA67CA00643970305AC1CF1C43354A14A0CE8E242465A227395C4B285B4F39A` |
| `window_append.c` | `210C96461EF6E8454A46EDE95618B9FCDD89C9E29D9E680A04AA1C1B5E58AF69` |
| `zoo_window_classic.c` after the fix | `6DA36723F1EC077A54CC0B7AA28123884E36608BC83B6D7B9E9096E41DA8061F` |

## Toolchain and generated outputs

| Tool | Version / identity |
|---|---|
| Pascal compiler | Borland Turbo Pascal 5.5; `TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909` |
| DOSBox-X executable | File version `2022.09.0`; SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6` |
| Node.js | `v22.19.0` |
| Android NDK Clang used for the WASM production harness | `18.0.3`, NDK `27.2.12479018` |

Outputs remain local under ignored `build` directories and are not bundled into the repository:

| Output | Bytes | SHA-256 |
|---|---:|---|
| `APPEND.OUT` | 73 | `452BE5F1A9F886B4EA88A5019548F7748876E909E44F65E1D64A7F00D9DDF4A7` |
| `APPENDCE.OUT` | 67,829 | `ACDF5381E13973566189F7F8044F809C6F343A529C63C87B7ECD6DFE3C1CD089` |
| `APPENDSC.OUT` | 54,382 | `7C68A1F858E717DE8A2B8EA84F54D107162AF581DE7BDDB10A2D8751C0487065` |
| `window_append.wasm` | 5,926 | `ADAD4D9F211B9C11033C990C006E9C551B574C1BD8F9F09C5F8EAA46066F87BF` |

Tested local source commit: `e3425e70dd932511f94061559f8b1a095f133ac0` (tree `7bd66e4cc1233e57ec7e06e4cd4eb5577e8adf51`). Public mirror: [`ef30d78cfd716e999e020a98a90d6246563a6be3`](https://github.com/kerryhigh/zzt-port/commit/ef30d78cfd716e999e020a98a90d6246563a6be3), same tree. The frozen acceptance inventory remains 54 cases. AC002 retains its existing partial status because gameplay-wide draws and broader close/restore paths are still unverified.
