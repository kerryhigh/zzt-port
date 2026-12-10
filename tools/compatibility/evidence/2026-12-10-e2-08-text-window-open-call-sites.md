# E2-08 text-window opening and title call-site verification

**Result:** seven frozen `TextWindowDrawTitle` and `TextWindowDrawOpen` cell-write rows passed direct compiled-Pascal and current production comparison. E2-08-AC002 remains partial and E2-08-AC005 remains pending; this adds no top-level acceptance case or integrated replay credit.

## Frozen source rows

| Inventory ID | Pascal location | Source routine | Output |
|---|---|---|---|
| `E2-08-CELL-TXTWIND-0104` | `TXTWIND.PAS:104` | `TextWindowDrawTitle` | inner blank/title-row write |
| `E2-08-CELL-TXTWIND-0105` | `TXTWIND.PAS:105` | `TextWindowDrawTitle` | centered title write |
| `E2-08-CELL-TXTWIND-0117` | `TXTWIND.PAS:117` | `TextWindowDrawOpen` | upper inner row |
| `E2-08-CELL-TXTWIND-0118` | `TXTWIND.PAS:118` | `TextWindowDrawOpen` | lower inner row |
| `E2-08-CELL-TXTWIND-0119` | `TXTWIND.PAS:119` | `TextWindowDrawOpen` | upper border row |
| `E2-08-CELL-TXTWIND-0120` | `TXTWIND.PAS:120` | `TextWindowDrawOpen` | lower border row |
| `E2-08-CELL-TXTWIND-0124` | `TXTWIND.PAS:124` | `TextWindowDrawOpen` | separator row |

The seven rows are attributed using the untouched compiled Pascal routine and its `VideoWriteText` output hook. The capture format does not add synthetic call-site tags.

## Direct Pascal and production comparison

`WNOPEN.PAS` initializes the original text window at `(5,3)` with dimensions `50×18`, seeds a deterministic 80×25 byte framebuffer, and runs the original `TextWindowDrawOpen` with title `Restore test`. Production uses its matching classic geometry `(5,3,50,19)`, executes LibZoo's actual `zoo_window_draw_open` for counters 9 through 0, then `zoo_window_draw_open_finish`, which uses its actual title and separator routines. The comparator compares each ordered cell write, replays the Pascal event stream over the seeded screen, checks all ten production frame snapshots, and compares the full final screen.

- **10/10** animation frames matched; LibZoo emitted **196/196** cell writes in each frame.
- **2,066/2,066** ordered cell writes and **8,264/8,264** event fields matched, including the separator and title writes after the animation.
- **40,000/40,000** replayed per-frame screen bytes and **4,000/4,000** final screen bytes matched.
- Two fresh direct Pascal sessions produced byte-identical result, event, and screen outputs. The D/DP comparator passed 3/3 invocations: once in each focused verifier run and once after correcting its summary line. The focused production runtime suite passed 2/2 runs.

## Reproduction

Run the following command twice to repeat the direct capture and D/DP comparison; both runs exited 0 and produced byte-identical Pascal outputs.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TextWindowOpenOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The probe compiles and executes `WNOPEN.PAS` in DOSBox-X. The verifier also runs `tools/runtime-compat/verify.ps1`, then `node tools/pascal-compat/compare-window-open.js` against the compiled production `window_close.wasm` harness.

## Instrumentation and limits

The reconstructed Pascal drawing routines and production drawing routines are not changed. The staged `VIDEO.PAS` provides the deterministic virtual framebuffer; `VideoMove` copies the source screen into the Pascal window snapshot, and the `VideoWriteText` callback captures ordered output. Production reuses the real classic text-window implementation and a bounded host allocator. The production harness calls the actual open-drawing and finish routines directly; this probe does not verify callback scheduling, the input wait, modal close policy, or background-snapshot restoration. Those remain within E2-08-AC002/AC005 scope.

## Preserved raw Pascal outputs

These files retain the direct capture bytes, including original line endings:

| File | Bytes | SHA-256 |
|---|---:|---|
| `2026-12-10-e2-08-text-window-open-result.out` | 11 | `00A1374FCC293D58AB1522F19BF42C30F5EA04E671FF5720C1157B6CF8700533` |
| `2026-12-10-e2-08-text-window-open-events.out` | 37,329 | `F18105B9D5EB25A30DDB498D4525270A606019D691D514BDAD3B1E40C24E67A4` |
| `2026-12-10-e2-08-text-window-open-screen.out` | 13,455 | `604F7FA441DF44EAE103D66C61B249BA12ADA06FFC5CD90D546E08B6EA779575` |

## Tested source and tool identities

| Item | SHA-256 |
|---|---|
| Clean reconstructed `TXTWIND.PAS` | `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A` |
| Clean reconstructed `VIDEO.PAS` | `79BECDF46717AF20002048C916A4F6274027F8FF6825DFEBB0F012E778E601CC` |
| `zoo_window_classic.c` | `3EB8014A64BBC0F3C3280A255D04CAD0E9BECDAD100B5F33239DDA0F42B64313` |
| `window_close.c` | `E18196819068E7CFC5A63E2F2852548F3F1A729E7BAA17D89E7B2268F519C388` |
| `WNOPEN.PAS` | `8400352B908D028FB29DF1BB01649325997289F5591596E831C00D983E4A5F50` |
| `compare-window-open.js` | `B4D91608BB0763A1CE329899974DE1556E64DC1EDC2F9ED85B2B0709B426676E` |
| `window_close.wasm` (ignored build output) | `00994A726F2E6F2492EC03E769225DF8673FED75C4544BB0F00EF273A63161FF` |

Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`) and DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`) were used. The frozen top-level acceptance inventory remains 58 cases.
