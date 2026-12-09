# E2-04 `ElementTransporterDraw` StepX branch

**Status:** the frozen `E2-04-BR-ELEMENTS-0662` source branch now has direct D/DP evidence for both outcomes. E2-04-AC001 and AC005 remain partial; this does not close the callback inventory.

## Direct comparison

`DRAWPRB.PAS::CaptureTransporterDraw` runs all four source directions at each of four animation phases. The fixture sets `StepX` to zero for north/south and to `-1`/`1` for west/east. This makes the `StepX = 0` true route the two vertical directions (eight cases) and the false route the two horizontal directions (eight cases). The predicate assignment is source-derived from those explicit fixture inputs; the Pascal routine itself is not instrumented.

The freshly compiled Turbo Pascal output and current production capture match all **16/16 transporter glyph values**. The output records each direction/phase pair and the CP437 character byte. The runtime compatibility suite passed twice: once as a standalone rebuild/run and once through the focused Pascal verifier. No unexplained mismatch was observed.

| Outcome | Routes | Cases | Matched values |
|---|---|---:|---:|
| `StepX = 0` | North and south, phases 0–3 | 8/8 | 8/8 |
| `StepX <> 0` | West and east, phases 0–3 | 8/8 | 8/8 |

## Reproduction and evidence

From the repository root, run the production runtime harness, then the focused direct-Pascal verifier. Supply the local DOSBox-X executable path configured for the machine:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -ElementDrawOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable <configured-DOSBox-X-executable>
```

Both commands exited 0 on 2026-12-09. The focused verifier built the reconstructed Pascal engine, compiled and ran `DRAWPRB.PAS`, rebuilt the production runtime harness, and ran the D/DP comparator. The local DOSBox-X file version was 2026.10.01; Turbo Pascal 5.5, Android NDK 27.2.12479018, Node v22.19.0, and Python 3.13.7 were used. The proprietary compiler and emulator binaries are external dependencies and are not included.

- Direct Pascal output, retained for reproduction: [`DRAWPRB.OUT`](../../pascal-compat/oracle-outputs/DRAWPRB.OUT), 3,494 bytes, SHA-256 `f0fdba2171cd680daee04e4c60a89f9a384be45e39a3cf2e62886a55a1f17848`.
- Production capture used by the focused comparator: `build/runtime-compatibility/oop_movement.wasm`, 287,524 bytes, SHA-256 `dbd94bd1983f8c0f27b665346fd3c9aadf00c6218fc2f0a7d798712bf1324e49`.
- Reconstructed source SHA-256: `ELEMENTS.PAS` `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Production source SHA-256: `zoo_elements.c` `09d754012504974ab46ca6349b94454ee3a8220d31c4b45a838b95c7268711e8`.
- Tested source revision: `f03cf332a26ad23f17d4e938b6e7067345267b34`, tree `90d64c22047bcf5fcd3cc2241398ae819d1e04d4`.

This verifies one branch site and its 16 controlled draw cases. It adds no acceptance case, integrated replay fixture, clean-suite credit, or blocker-closure credit. It does not prove other draw contexts or any other element callback.
