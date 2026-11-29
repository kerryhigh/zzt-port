# E2-08-AC003 supplemental Bomb-tick sound producer evidence

**Date:** 2026-11-29  
**Result:** passed (D/DP)  
**Acceptance status:** E2-08-AC003 remains partial; no new acceptance ID and no E2-10 fixture credit.

## Comparison

The focused direct compiled-Pascal BOMBPRB.PAS run and production zoo_e_bomb_tick callback match in five cases and all 115 captured fields (23 fields per case):

- Fuse zero remains idle with no sound.
- A countdown from 3 to 2 queues the priority-1 even-count beep [248,1].
- The warning-threshold tick updates the bomb state and queues the full priority-1 melody [96,1,80,1,64,1,48,1,32,1,16,1].
- The following tick removes the bomb stat without a sound queue.
- The probe's P1 := -1 assignment wraps to byte value 255; the tick decrements it to 254 and queues [248,1].

The 23 fields are the case number, stat count and bomb P1/under-tile state, bomb and adjacent tile element/color, sound priority and length, and twelve queue bytes. The final warning case verifies the complete sound buffer and captured local state; it does not compare every blast-radius cell.

Direct Pascal source: third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS::ElementBombTick (line 555). The production callback is third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_bomb_tick (line 543). The probe invokes ElementDefs[E_BOMB].TickProc(1) in each deterministic state; the production capture invokes zoo_element_defs[ZOO_E_BOMB].tick_func.

## Verification

- Command: powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BombTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
- Reconstructed engine unit build: exit 0.
- Direct Turbo Pascal probe compile and run: exit 0 (one focused DOSBox-X session).
- Runtime compatibility suite: exit 0.
- Pascal/production Bomb-tick comparator: exit 0; 5/5 cases, 115/115 fields, zero unexplained differences.
- Direct output: build/pascal-compat-bomb-touch/BOMB.OUT, 536 bytes, SHA-256 F2AB559C7E0CCB93F772934F738B49C91F3B3F695DAC22AA37C511DCFA5D9056 (ignored build output; hash recorded, not retained as a repository fixture).
- Production harness: build/runtime-compatibility/oop_movement.wasm, 187,986 bytes, SHA-256 0E6FB2031B2B03EE7561E2EA875978C5DA888DC033091D21148F2478CC9FD34C.
- Toolchain: Borland Turbo Pascal 5.5 (TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909); DOSBox-X 2022.09.0 (dosbox-x.exe SHA-256 B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6); Node v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 / Clang 18.0.3.

## Instrumentation and boundaries

The reconstructed ELEMENTS.PAS and production zoo_elements.c gameplay routines are unchanged. The focused Pascal runner stages the reference source in ignored build output and compiles BOMBPRB.PAS; the probe calls the original callback with deterministic board and logical sound state. The C capture invokes the production callback. Before the warning-threshold tick, each probe resets only SoundIsPlaying/is_playing to false and keeps the sound queue empty, isolating the source's warning-melody request from the preceding beep. Only deterministic state/output capture and this controlled test state were changed; no Pascal gameplay semantics were patched. Logical sound queue state and bytes are compared, not physical speaker output.

The verified warning melody closes the probe setup gap; other sound producers, event order, duration progression, stop boundaries, and integrated sound paths remain in AC003's outstanding work.

This supplemental result does not change AC003's partial status, the frozen 54-case acceptance denominator, the last completed clean-suite totals, or the ten-fixture E2-10 corpus.

## Source and fixture hashes

- Clean reconstructed ELEMENTS.PAS: 9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71
- Production zoo_elements.c: 02DB24F38E1EA76383CA0847AFC7D2AD86650FA792999E2691D651EADA030EEF
- BOMBPRB.PAS: AF8D8B47E1D8CB4E984D511BD8691E35B35DD3B78C653F165B6859DB7AA543B9
- compare-bomb-tick.js: E5161A9BC634B0317169508335808CDB446DB36508A2345EAF23381D5CBDCE9A
- oop_movement.c: 87D55C31FD19CDFD478C58C63551037FDD4C8A863DB68624609105E5A36BE710
- Runtime runner run.js: 9A151EA1FA2B3680C667A7C46CBBEE34D60EB4B8306C51342E6D5760B23FFC4F
- Pascal runner verify.ps1: 85D7615648FFC4A2E17BC36FF66BE8CEA79A07647E84A51DB97748BD6B4D40BC
- Runtime runner verify.ps1: 4C530B93AFA7754184EEB39EE65A0D5E4395E96DE0452BBF18B5D9C9929021D2

Tested local source commit: f3a240dd756f19af60dc306f1a2016eed887c6a4 (tree e7371a2292f8a0b5cc7de203c8f9d54b0fedf9d5). Its published mirror is https://github.com/kerryhigh/zzt-port/commit/80fbd31a1c0c59fc9971310f30b01e5f73346735, with the same tree. The frozen acceptance inventory remains at 54 cases.
