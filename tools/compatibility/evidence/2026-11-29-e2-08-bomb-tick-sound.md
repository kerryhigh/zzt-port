# E2-08-AC003 supplemental Bomb-tick sound producer evidence

**Date:** 2026-11-29  
**Result:** passed (D/DP)  
**Acceptance status:** E2-08-AC003 remains partial; no new acceptance ID and no E2-10 fixture credit.

## Comparison

The focused direct compiled-Pascal BOMBPRB.PAS run and production zoo_e_bomb_tick callback match in five cases and all 115 captured fields (23 fields per case):

- Fuse zero remains idle with no sound.
- A countdown from 3 to 2 queues the priority-1 even-count beep [248,1].
- The warning-threshold tick updates the bomb state. Its warning melody is **not** verified: after the prior beep, the probe clears the priority and buffer but leaves SoundIsPlaying true, so the priority-1 queue request is rejected.
- The following tick removes the bomb stat without a sound queue.
- The probe's P1 := -1 assignment wraps to byte value 255; the tick decrements it to 254 and queues [248,1].

The 23 fields are the case number, stat count and bomb P1/under-tile state, bomb and adjacent tile element/color, sound priority and length, and twelve queue bytes. The final warning case therefore verifies its captured local state and the rejected queue outcome, not the warning melody bytes or every blast-radius cell.

Direct Pascal source: third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS::ElementBombTick (line 555). The production callback is third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_bomb_tick (line 543). The probe invokes ElementDefs[E_BOMB].TickProc(1) in each deterministic state; the production capture invokes zoo_element_defs[ZOO_E_BOMB].tick_func.

## Verification

- Command: powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BombTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
- Reconstructed engine unit build: exit 0.
- Direct Turbo Pascal probe compile and run: exit 0 (one focused DOSBox-X session).
- Runtime compatibility suite: exit 0.
- Pascal/production Bomb-tick comparator: exit 0; 5/5 cases, 115/115 fields, zero unexplained differences.
- Direct output: build/pascal-compat-bomb-touch/BOMB.OUT, 542 bytes, SHA-256 8396E1B20F655688951AF1E9695F685586551B8902EBB819197DAEA735CECC3A (ignored build output; hash recorded, not retained as a repository fixture).
- Production harness: build/runtime-compatibility/oop_movement.wasm, 187,975 bytes, SHA-256 7509A533B7CF43DC98052C493EA2E814305212B6E9FD10C5EF075C11CAC857C1.
- Toolchain: Borland Turbo Pascal 5.5 (TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909); DOSBox-X 2022.09.0 (dosbox-x.exe SHA-256 B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6); Node v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 / Clang 18.0.3.

## Instrumentation and boundaries

The reconstructed ELEMENTS.PAS and production zoo_elements.c gameplay routines are unchanged. The focused Pascal runner stages the reference source in ignored build output and compiles BOMBPRB.PAS; the probe calls the original callback with deterministic board and logical sound state. The C capture invokes the production callback. Only deterministic state/output capture was added; no Pascal gameplay semantics were patched. The comparison covers logical sound queue state and bytes, not physical speaker output.

The warning case's retained SoundIsPlaying flag is an explicit probe setup carried from the beep case. It suppresses the priority-1 queue request, so the warning melody still needs a controlled D/DP case. Other sound producers, event order, duration progression, stop boundaries, and integrated sound paths also remain in AC003's outstanding work.

This supplemental result does not change AC003's partial status, the frozen 54-case acceptance denominator, the last completed clean-suite totals, or the ten-fixture E2-10 corpus.

## Source and fixture hashes

- Clean reconstructed ELEMENTS.PAS: 9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71
- Production zoo_elements.c: 02DB24F38E1EA76383CA0847AFC7D2AD86650FA792999E2691D651EADA030EEF
- BOMBPRB.PAS: A8E10FC8CC92C6831EF84C1140A8B0F6574A1F078FD4A7619197C88C4FADFC4A
- compare-bomb-tick.js: 48BBF5D270A8D86BC68285AEAD21DCFF5ED08E98105D0370B480E1DC63556B6B
- oop_movement.c: 6C4F2AF0FB6610EA3378E283158FF3F57740F196FC8E6ACCEEB26738004F83F1
- Runtime runner run.js: 9A151EA1FA2B3680C667A7C46CBBEE34D60EB4B8306C51342E6D5760B23FFC4F
- Pascal runner verify.ps1: 85D7615648FFC4A2E17BC36FF66BE8CEA79A07647E84A51DB97748BD6B4D40BC
- Runtime runner verify.ps1: 4C530B93AFA7754184EEB39EE65A0D5E4395E96DE0452BBF18B5D9C9929021D2

Tested local source commit: 807d7e7a9286b7ac8005c95633bd9ec36282ce64 (tree 5528a91041eea5c569804bb7fc40923d1e14d323). Its published mirror is https://github.com/kerryhigh/zzt-port/commit/2cc5763eaa2300dc37e76bf89fcc385fe87fc118, with the same tree. The focused run was repeated at this source revision; the frozen acceptance inventory remains at 54 cases.
