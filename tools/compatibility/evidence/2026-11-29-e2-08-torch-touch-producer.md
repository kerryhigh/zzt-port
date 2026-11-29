# E2-08-AC003 supplemental Torch-touch sound producer evidence

**Date:** 2026-11-29  
**Result:** passed (D/DP)  
**Acceptance status:** E2-08-AC003 remains partial; no new acceptance ID and no E2-10 fixture credit.

## Comparison

The existing compiled reconstructed Pascal `ElementTorchTouch` probe and production `zoo_e_torch_touch` callback match in both first-use and repeat-pickup cases: 2/2 cases and 35/35 state/sound fields. First use starts with the 16-bit torch counter at 32767 and wraps it to -32768, empties the torch tile while preserving its color, shows the first-use message and creates the 40-tick message stat, clears the one-time-message flag, and queues priority 3 with bytes `[48,1,57,1,52,2]`. Repeat pickup increments 0 to 1, does not recreate the message or timer stat, and still queues the same priority-3 event. Both cases preserve touch deltas `(2,-1)`.

The Pascal probe sets `SoundEnabled=false` while capturing `SoundBuffer`; this verifies the logical queue event independently of hardware output. The production harness separately asserts the exact message text, Torch sidebar update flag, sound bytes, and touch deltas. The differential compares message length rather than text bytes, and its 35-field total excludes the sidebar adapter update assertion. Physical speaker output and the frontend sidebar are outside this engine comparison.

## Verification

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TorchTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'`
- Engine unit build: exit 0 using `TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS`.
- Direct Pascal compile/run: exit 0; one focused producer session. The runner compiles `TORCHPR.PAS` and runs `BIN\TORCHPR.EXE` in a separate clean DOSBox-X session because the probe's output depends on allocator history.
- Runtime compatibility suite: exit 0.
- Pascal/production comparator: exit 0; 2/2 cases and 35/35 fields matched; unexplained differences: 0.
- Output: `build/pascal-compat-torch-touch/TORCH.OUT`, 129 bytes, SHA-256 `C6BE21C959C90ED9DEC9F3549BB1286BC99E43E4DA2C21CA85B2472BEA0018EF` (ignored build output; hash recorded, not retained as a repository fixture).
- Production harness: `build/runtime-compatibility/oop_movement.wasm`, 184,681 bytes, SHA-256 `88A30F094C1296BD084C9EDBEFC7996003C5178486F04F8732CA44258E48B64F`.
- Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 Clang 18.0.3.

## Instrumentation and boundaries

The clean reconstructed `ELEMENTS.PAS` and production `zoo_elements.c` gameplay routines were not changed. The focused runner copies the source into ignored build staging, compiles the Pascal engine units, compiles `TORCHPR.PAS`, and executes it in a fresh DOSBox-X session. It calls the original `ElementDefs[E_TORCH].TouchProc`; the production capture invokes the actual `zoo_element_defs[ZOO_E_TORCH].touch_func`. Only deterministic state capture was added to the runtime test harness. No Pascal gameplay semantics were patched.

The probe and runtime suite cover both one-time-message and repeat-pickup branches, including the source-defined signed 16-bit counter wrap. The D/DP field count covers only the fields listed in the output rows. Hardware output and the separate sidebar callback result are not claimed as matched here. This supplemental comparison is excluded from last completed clean-suite totals and integrated replay fixture counts.

## Source and fixture hashes

- Clean reconstructed `ELEMENTS.PAS`: `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`
- Production `zoo_elements.c`: `02DB24F38E1EA76383CA0847AFC7D2AD86650FA792999E2691D651EADA030EEF`
- `TORCHPR.PAS`: `8A6F16581FBCA0545FC923CD8307BFF8E3F2CDE82B0505E1D45F1EE76709F4FF`
- `compare-torch-touch.js`: `F04CAED928DEF85BF74DEB93F20F4DB12B8E92DB076464FDB87AAF2F5CCF872E`
- `oop_movement.c`: `2FE0B0D368D8ADC6A62EE0D5B37D0E448D56B4587F0F21784C8ECFCE9BA56375`
- Runtime runner `run.js`: `AD0CC001CC451A49D3417FBF33FF928660F4DFBA37233B1EA62C97EE85809AD7`
- Pascal runner `verify.ps1`: `F39DF7957142314F448F2B0DD0D3E7FBD98420120A07FF1B4CC6170FB4AFAC0E`
- Runtime runner `verify.ps1`: `B8ECEAD001796126E24C7204479463096AC1812CE49537B03E399C0963A00A85`

Tested local source commit: `80674b39221adce318d5fb535ca49b4ff680ce76` (tree `5d2351c6f66287f8c55a4f802c21c4be82d3647d`). Published mirror: `60c26cedf3bf72d4a128b3483572c473da449a35` (same tree). The public implementation files were verified through the connected GitHub integration. The frozen acceptance inventory remains 54 cases.
