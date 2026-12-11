# E2-03 DisplayMessage replacement and empty-message paths

Date: 2026-12-10  
Classification: D+DP+P supplemental evidence for E2-03-AC001. The 58-case inventory and the AC001 partial status are unchanged.

## What was verified

The reconstructed `GAME.PAS::DisplayMessage` at `third_party/reconstruction-of-zzt/SRC/GAME.PAS:1149` first removes an existing message timer and redraws the border. It then creates a replacement timer only when the new message is nonempty. The empty request therefore removes the active timer while retaining the previous `Board.Info.Message` bytes. Shared production uses `zoo_display_message` / `zoo_display_message_bytes` in `third_party/libzoo/src/libzoo/zoo_game.c:790-813`.

The two additional direct routes start with an active timer for `OLD` and `CurrentStatTicked=1`:

| Route | Direct Pascal result | Ordered row/border writes |
|---|---|---:|
| `DisplayMessage(200, 'NEW')` | one timer stat remains; cursor 1; text `NEW`; timer P2=200 | 62 |
| `DisplayMessage(0, '')` | no timer stat; cursor remains 1; text remains `OLD`; no timer P2 | 62 |

The existing seven `ElementMessageTimerTick` routes remain in the same comparison. Across all nine cases, direct Pascal and production match all **1,242/1,242** state and final-row fields and **281/281** ordered y=24 cell writes (**1,142/1,142** event fields), including cell attributes and CP437 bytes.

## Oracle and production setup

`tools/pascal-compat/MSGTIK.PAS` calls the real Pascal `DisplayMessage`, `RemoveStat`, and `BoardDrawBorder` routines. Its only capture intervention is assigning `VideoWriteText := CaptureWrite` so character writes can be recorded. The added routes use the fixture's normal `WorldCreate`/`BoardCreate`, zero tick duration, and active-timer setup; they do not patch reference gameplay semantics or control RNG, clock, or allocator behavior.

`tools/runtime-compat/oop_movement.c::run_message_timer_capture_checks` calls the production `zoo_display_message` entry point with equivalent initialized state. `tools/pascal-compat/compare-message-timer.js` first requires the generated Pascal files to match the pinned raw outputs, then compares all nine direct oracle cases with the production capture.

Two fresh DOSBox-X sessions produced byte-identical direct-Pascal output:

- [`MSGTIK.OUT`](../../pascal-compat/oracle-outputs/MSGTIK.OUT): 3,442 bytes; SHA-256 `0E9494E56199C70B7F9306F9D3858A8173EB5887D4031A329BA57D67EC960561`.
- [`MSGCEL.OUT`](../../pascal-compat/oracle-outputs/MSGCEL.OUT): 3,711 bytes; SHA-256 `E2BDA6F718720E950D73CC3345397CC1183BE58F36705316590421A65F8B50AF`.

The files are stored byte-exactly with `-text` attributes because the DOS text-file CRLF bytes are part of the reproducible oracle capture.

## Commands and results

| Command | Result |
|---|---|
| `pwsh -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1` | Exit 0; shared runtime compatibility suite passed. |
| `pwsh -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify-message-timer.ps1` | Exit 0; recompiles MSGTIK, captures two fresh Pascal sessions, checks pinned output, and passes all nine Pascal/production cases. |
| `pwsh -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -DosboxExecutable C:/DOSBox-X/dosbox-x.exe` | Exit 1 before MSGTIK: the existing `DRAWRNG` DOSBox-X session exceeded its 30-second harness timeout. This is not a message-timer mismatch; the focused verifier passed. The interrupted broad run receives no full-suite credit. |

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3 for the production WebAssembly harness; Node v22.19.0; Python 3.13.7.

Source hashes: untouched reference `GAME.PAS` SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; production `zoo_game.c` SHA-256 `C7015A92DE656529F82463128C7E611660578E9E308709E55F03279EB4AF5606`.

## Scope and remaining work

This verifies the `DisplayMessage` replacement/empty branches directly and adds a production regression. It is not a full `GamePlayLoop` interaction replay and does not establish every message-timer caller, expiry, scheduling, or UI outcome. E2-03-AC001 remains partial; no acceptance case, E2-10 fixture, clean-suite credit, or blocker closure is added. The nine-case focused comparison has zero unexplained mismatches. The broad Pascal verifier still needs a successful run beyond its earlier `DRAWRNG` timeout.

The implementation checkpoint is local `7c182b7422e1d70c19642ac7046007c9e0971a9b` (tree `14bf9c54c9fbef862e6efdbf4273a332a86563a7`), published through the connected GitHub integration as [`1a7b5dfc5aff3d712a7705f9cb81d5ba2adcdc03`](https://github.com/kerryhigh/zzt-port/commit/1a7b5dfc5aff3d712a7705f9cb81d5ba2adcdc03). The tree matches exactly; both intermediate commits are in the remote ancestry.
