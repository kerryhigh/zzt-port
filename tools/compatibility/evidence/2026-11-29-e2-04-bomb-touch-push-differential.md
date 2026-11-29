# E2-04 ElementBombTouch push and blocked-route differential

**Date:** 2026-11-29  
**Acceptance status:** E2-04-AC003 remains partial; no acceptance case or blocker is closed.  
**Evidence:** D / DP, with the existing exact-message runtime assertions recorded as P.

## Coverage

The existing direct probe called the reconstructed Pascal ElementBombTouch for activation, successful push, and blocked push. The production runtime harness already exercised all three outcomes, but its D/DP comparator previously compared only activation. This update aligns all three rows and compares **28 fields per case**, for **3/3 cases and 84/84 fields**:

| Direct Pascal row | Route | Compared results |
| --- | --- | --- |
| bomb-start | P1=0 activates the bomb | Fuse, stat count/position, bomb and destination tiles, under tile, message length/timer, logical sound priority/length/bytes, and touch deltas match. |
| bomb-push | P1=9 with an empty destination | Bomb/stat movement, old/new tiles, under-tile color, quiet sound state, and deltas match. |
| bomb-blocked | P1=9 with a Normal destination | Bomb/stat/tile state is retained, sound remains idle, and deltas match. |

The direct probe now gives the activation destination a known Empty/$31 tile, matching the production harness pre-callback state. The first expanded comparison correctly stopped on a non-equivalent fixture: Pascal had left that neighboring tile at BoardCreate's default color 0, while production setup used color 49 ($31). No production routine changed; aligning the direct fixture resolved the comparison. The first run's runtime compatibility suite still passed.

The probe captures only the listed engine state and logical sound queue. Existing production assertions check the exact Bomb activated message; exact message bytes and ordered video-cell writes remain under E2-08's separate evidence requirements. Both source-level outcomes of if P1 = 0 now have D/DP evidence, including successful and blocked outcomes of the nonzero push route.

## Run history

| Attempt | Direct Pascal | Runtime compatibility suite | D/DP comparison | Result |
| --- | ---: | ---: | ---: | --- |
| Initial expanded fixture | 0 | 0 | 1 | Stopped at unequal activation destination-color setup (Pascal 0, production 49); setup issue, not comparable behavior. |
| After aligning initial state, before commit | 0 | 0 | 0 | 3/3 cases and 84/84 fields match. |
| Rerun on tested local commit | 0 | 0 | 0 | 3/3 cases and 84/84 fields match. |

All three engine-unit builds and direct Pascal sessions completed successfully. Two of three comparator invocations passed; the single setup mismatch is retained in the run record. The full focused runtime compatibility suite passed on all three attempts. This focused run does not receive clean-suite or E2-10 integrated-fixture credit.

Latest tested code: local commit 3b2adfc9ecaa2c722877c66ec7177b0bb25bcc87 (tree cdc7eeca7ebf14e8fefaf61629506609062e247b), published code mirror 1bab619c19f089c1c1361641e3b9571632c766a6 (same tree). Command:

    powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BombTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'

## Captures and provenance

| Artifact | Bytes | SHA-256 |
| --- | ---: | --- |
| build/pascal-compat-bomb-touch/BOMB.OUT | 645 | 86D97098F2E819F137E1B84FCC2FFE58EFF08BBD2F86F72AFFE7A0117FE876F7 |
| build/runtime-compatibility/oop_movement.wasm | 192,709 | 9061277C988A29DEBA27FB8BA3F751D223AA7A12D4C3767DC1A55D73B880E440 |
| tools/pascal-compat/BOMBPRB.PAS | 8,099 | E0CDE8D1528DEE037DA9D4CB0164C5B28CA17134A25A3B09CA7A1464AD57CC09 |
| tools/pascal-compat/compare-bomb-touch.js | 2,538 | 6E12A7DA99CB4D28CC15195C5C405523C67031C718A33CED17C653EDB158B743 |
| tools/runtime-compat/oop_movement.c | 312,642 | 6E7B95F3815D7100289B622EA9CCCE891192DB6D196D0C31650160144F940CD8 |

Reconstructed reference ELEMENTS.PAS SHA-256: 9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71; reference gameplay source was not modified. Toolchain: Borland Turbo Pascal 5.5 (TPC.EXE SHA-256 3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909), DOSBox-X 2022.09.0 (executable SHA-256 B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6), Node v22.19.0, Python 3.13.7. Proprietary compiler binaries are excluded from the repository.
