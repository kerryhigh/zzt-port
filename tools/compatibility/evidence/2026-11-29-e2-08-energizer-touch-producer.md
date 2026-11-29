# E2-08-AC003 supplemental Energizer-touch sound producer evidence

**Date:** 2026-11-29  
**Result:** passed (D/DP)  
**Acceptance status:** E2-08-AC003 remains partial; no new acceptance ID and no E2-10 fixture credit.

## Comparison

The compiled reconstructed Pascal `ElementEnergizerTouch` probe and production `zoo_e_energizer_touch` callback match for the first-use case. The comparison covers 18 state fields plus the complete 112-byte logical sound queue: 130/130 fields. Both empty the Energizer tile but retain its color, set the Energizer timer to 75, queue priority 9, show `Energizer - You are invincible`, clear the first-message flag, create the 22-tick message stat, advance the target object's script position to 7 through `ALL:ENERGIZE`, and preserve touch deltas `(3,-2)`. Every frequency and duration byte in the 112-byte tune matches.

The Pascal probe sets `SoundEnabled=false` while capturing `SoundBuffer`, so this compares queued logical sound data independently of hardware output. The production runtime assertion separately checks the sidebar update flag and exact message; physical speaker and frontend sidebar output remain outside the comparison.

## Verification

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EnergizerTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'`
- Engine unit build: exit 0 using `TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS`.
- Direct Pascal compile/run: exit 0; one focused producer session using `TPC.EXE /B /EBIN /UBIN ENERGYPR.PAS` and `BIN\ENERGYPR.EXE`.
- Runtime compatibility suite: exit 0.
- Pascal/production comparator: exit 0; 130/130 fields matched, including all 112 sound bytes; unexplained differences: 0.
- Output: `build/pascal-compat-energizer-touch/ENERGY.OUT`, 370 bytes, SHA-256 `9D6425D1240CEC3C3A4F4087BE5BA6A513B15ACF3D3A35965B2E958A3F6E5347` (ignored build output; hash recorded, not retained as a repository fixture).
- Production harness: `build/runtime-compatibility/oop_movement.wasm`, 185,251 bytes, SHA-256 `E24541B6DD561EC1A0B2589A34C182A14A2362D166D239A3780E603598B50725`.
- Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 Clang 18.0.3.

## Instrumentation and boundaries

The clean reconstructed `ELEMENTS.PAS` and production `zoo_elements.c` gameplay routines were not changed. The focused runner stages the reconstructed sources in ignored build output, compiles the Pascal units, and runs the probe's original `ElementDefs[E_ENERGIZER].TouchProc`. The production capture invokes the actual `zoo_element_defs[ZOO_E_ENERGIZER].touch_func`, including its real `zoo_oop_send` side effect. The only additions are probe output for every queued byte and deterministic production-harness capture; no Pascal gameplay semantics were patched.

The comparison covers the 112-byte queue payload as well as the corresponding deterministic state. Sound timer advancement, PC-speaker output, sidebar rendering, and other gameplay sound producers remain outstanding under AC003. This supplemental comparison is excluded from last completed clean-suite totals and integrated replay fixture counts.

## Source and fixture hashes

## Follow-up

The later [Energizer broadcast-recipient differential](2026-11-29-e2-04-energizer-broadcast.md) extends direct D/DP sound-producer coverage to three routes and compares 336/336 logical tune bytes. It is the same compiled-Pascal/production run recorded for E2-04-AC003, so its evidence is cross-referenced and is not an additional global run count. E2-08-AC003 remains partial.

- Clean reconstructed `ELEMENTS.PAS`: `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`
- Production `zoo_elements.c`: `02DB24F38E1EA76383CA0847AFC7D2AD86650FA792999E2691D651EADA030EEF`
- `ENERGYPR.PAS`: `F6F135E84BCE6C9C9D48AEF2B11FF40AAF899536353B0586C5877935A85A0544`
- `compare-energizer-touch.js`: `E7C8780145DC897D86AB5AB56F972B443565DBFE2EF12E9F44D7B0E73EBE17F7`
- `oop_movement.c`: `1575360C2988B1F26AD694893BB7495CCEE86F1E309C6223DD6AA8BC4E41CFE2`
- Runtime runner `run.js`: `163841B44A3EE83B3359758C41CF30ED0E2C0DB1CE7B00908302FFB8E9192D75`
- Pascal runner `verify.ps1`: `19FE0B02CD4B13018C3517E5D78397D1AC80B2A1EBEBB4340F0E024C3A2798C0`
- Runtime runner `verify.ps1`: `089625579BECBA84FD76BFF787EDC0BF3FA29EE8F9F140CA7EBACF780BCB643E`

Tested local source commit: `1773b11043ed81d58e7b869727e6dc356c8539fa` (tree `b70b0c9d59377f275be76746e77b4c78e0d9962b`). Published mirror: `7220ed35363ac8a7716ca8b8b6c0e4bbb609e4f6` (same tree). The public implementation files were verified through the connected GitHub integration. The frozen acceptance inventory remains 54 cases.
