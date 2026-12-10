# E2-08 OOP `#CHAR` cell writes

**Date:** 2026-12-10  
**Classification:** direct compiled Pascal plus direct Pascal/production differential (**D+DP**). No integrated-fixture or blocker-closure credit.  
**Frozen call-site row:** `E2-08-DRAW-OOP-0785` (`OOP.PAS:785`); no acceptance case was added or changed. E2-08-AC002 remains partial and AC005 remains pending.  
**Engine source revision:** `bcc4891502fe1771c923662b1dbb8eb74289157f`, tree `79945080d53237370241a41f9c926a24477ed6f4`; the shared engine checkpoint is published as [`9867867cf645ddaa00991a0ac2ab2a5330f5b8a8`](https://github.com/kerryhigh/zzt-port/commit/9867867cf645ddaa00991a0ac2ab2a5330f5b8a8). The work in this verification change is probe, comparator, and harness only; Pascal and production gameplay source are unchanged.

## Result

The existing OOP `#CHAR` boundary values are now checked through the actual cell-output path. Two fresh DOSBox-X sessions ran the Turbo Pascal 5.5-compiled `OOPCHARC.PAS` executable. Each produced the same 93-byte capture, byte-for-byte matching the pinned [`OOPCHARC.OUT`](../../pascal-compat/oracle-outputs/OOPCHARC.OUT), SHA-256 `8dd9b0a5befc7e14db869e4b556ab7a0fa320e54f9fd9f366d970e79ed5bddff`.

The direct Pascal/production comparator passed all eight value routes, all 24 route/header fields, all 12 cell fields across three redraws, and all three one-byte text-length assertions. Values `1`, `127`, and `255` redraw Object board tile `(10,10)` at screen cell `(9,9)`, attribute `$0F`, with the exact CP437 byte. Values `-32768`, `-1`, `0`, `256`, and `32767` emit no cell write. Production also retains the expected Object `P1` value for each route.

The complete focused runtime compatibility suite exited 0. The focused direct verifier exited 0, including the repeat-capture check, pinned-oracle comparison, and D/DP comparison. This verifies the frozen `OOP.PAS:785` call-site row for these eight existing boundary cases only; it does not close AC002, AC005, E2-08, or any integrated replay fixture.

## Oracle intervention

`OOPCHARC.PAS` initializes a deterministic Object stat at `(10,10)`, with initial `P1=$A5`, cycle `3`, and one of the eight existing `#CHAR` scripts. It replaces only `VideoWriteText` with a callback that suppresses physical output and captures the ordered writes for screen cell `(9,9)`. It then calls the original `OopExecute`. No reconstructed Pascal gameplay routine is edited or replaced.

The production harness calls the shared `zoo_oop_execute`, actual `zoo_board_draw_tile`, and actual Object draw callback with the same scripts and state. Its video callback captures cell writes. The freestanding WASM test harness supplies defined C string and memory helpers rather than allowing its unresolved imports to behave as no-ops; these helpers are test infrastructure only. No production gameplay source or platform adapter is changed.

## Reproduction

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -OopCharCellOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

The command exited 0. It compiles the reconstructed Pascal engine and probe, runs the eight cases in two fresh DOSBox-X sessions, checks byte identity against the pinned output, builds/runs the complete focused runtime suite, and performs the direct differential. The comparator reports `8/8 routes`, `24/24 route/header fields`, `12/12 cell fields`, and `3/3 one-byte text lengths`.

## Source and toolchain

- Reconstructed Pascal `OOP.PAS`: SHA-256 `d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`.
- Production `zoo_oop.c`: SHA-256 `25c4ea0b5865ed67d6b8a78032a47cde138d932c623bd5fdd6efb0c35971211f`; `zoo_game.c`: `c7015a92de656529f82463128c7e611660578e9e308709e55f03279eb4af5606`; `zoo_elements.c`: `507f742c07739db55c8a81ab4b151dd85bbbe828bd7cf16f62740e19f43e9aac`.
- Probe `OOPCHARC.PAS`: SHA-256 `d67f549388995b40d0242c06be07ab92eb7639134bf2de8f2213208700248055`; comparator `compare-oop-char-cells.js`: `e6bafac33cc946bd8c604386ea2795863b5b0cdc31c2e0641e2392aaaee97855`; Pascal verifier `verify.ps1`: `43bceb643d66def3aba3aa21f67cbd1d23ee7341e0e193a23cc683a05a7f9507`.
- Production harness `oop_place_tile_cell.c`: SHA-256 `7c41b86c1aea9de36f32cd1994076c468a1c5ae46164cdbbdd332f6eb0806123`; runtime verifier `verify.ps1`: `ff29b7679f8a03997877b8302105745e3f02163a4ecf3599389162eb97e07c37`.
- Generated capture WASM: 58,534 bytes, SHA-256 `2e927b8ec91c580c41095d85bfda432c8213e96d578d92c7d3f5759679dd923c` (ignored build output).
- Turbo Pascal 5.5 `TPC.EXE`: SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; DOSBox-X 2022.09.0: SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`.
- Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9.

## Diagnostic history and limits

The initial harness run exposed that the freestanding test module had unresolved `strlen`, `strcmp`, and related C helpers bound to no-op test imports. This made the production-side script appear empty; it was a harness defect, not a Pascal/engine mismatch. The harness now provides defined local helpers, and the final focused run and all eight differentials pass. No unexplained compatibility mismatch remains from this probe.

The probe verifies only these eight `#CHAR` values and the single Object cell redraw. AC002's complete output-producer matrix and AC005's integrated gameplay requirements remain open. No integrated-fixture, clean-suite, or blocker-closure credit is claimed.
