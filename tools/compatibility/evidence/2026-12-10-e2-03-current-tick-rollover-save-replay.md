# E2-03 CurrentTick rollover in the player-save replay

Date: 2026-12-10  
Classification: D+DP+P+S supplemental evidence for E2-03-AC001 and E2-03-AC004.

This reruns the existing accepted keyboard-save path through the original
`GamePlayLoop(false)`, `ElementPlayerTick`, `GameWorldSave`, and `WorldSave`,
with its start phase placed at the source-defined 420-tick rollover. It adds no
acceptance ID or E2-10 fixture and does not close E2-03-AC001 or AC004.

## Source behavior and controlled setup

The untouched Pascal reference `GAME.PAS` selects an initial phase with
`CurrentTick := Random(100)` (line 1515), then increments it after the final
stat tick and resets values greater than 420 to 1 (lines 1582–1589). Shared
production performs the corresponding increment and reset in
`third_party/libzoo/src/libzoo/zoo_game.c:1339-1346`.

The focused verifier instruments a clean staging copy only: in the existing
mode-9 accepted keyboard-save route, immediately after the original random
phase assignment, it sets `CurrentTick := 419`. The original Pascal gameplay
loop and save routines then run with the existing typed-key tape and zero-speed
schedule. Its scripted clock returns the same 24-hundredth sample used by the
existing probe; video output is captured through the existing no-op callback.
The production replay sets `state.current_tick = 419` after `zoo_game_start`
and then uses the actual shared gameplay tick and save path. These are explicit
test setup interventions; neither reference gameplay semantics nor production
gameplay code was altered to force the expected transition.

The accepted save route records these full-state checkpoints:

| Checkpoint | Pascal CurrentTick | Meaning |
| --- | ---: | --- |
| P | 419 | Initial phase after controlled setup |
| C | 420 | First completed logical cycle |
| F | 1 | Second completed logical cycle wraps 420 to 1 |

The direct cycle row is `PLAYER-KEYBOARD 419 1 2`. Other accepted-empty and
Escape routes retain their existing start phases and expected results.

## Verification results

First, the capture-mode run completed two fresh Turbo Pascal sessions and the
production/runtime comparison before the new rows were pinned. Then the normal
focused verifier was run twice against the pinned outputs:

```text
pwsh -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorSaveChangedOnly -CaptureE2_03KeyboardOracle -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
pwsh -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorSaveChangedOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
pwsh -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorSaveChangedOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

All three invocations exited 0. Across them, six direct compiled-Pascal
sessions formed three fresh-session repeatability pairs. Each production replay
matched all 9 P/C/F snapshots across the three save outcomes, with 30,672 of
30,672 comparable state fields matching. The comparator normalized only the
nine relative clock-phase values and the eighteen environment-dependent RNG
words. Each run also matched 3/3 save outcomes and 51/51 selected save/return
fields, plus the accepted 835-byte `.SAV`; the runtime and serializer suites
passed in all three invocations. No unexplained mismatch occurred.

Pinned direct output:

- `tools/pascal-compat/oracle-outputs/EDSTCYC.OUT`: 86 bytes,
  SHA-256 `17FCF7FE96F6717BF4087345A6E28C1B2B8E2CB3105F876CE2B2AD8BB1F3630C`.
- `tools/pascal-compat/oracle-outputs/EDSTSTA.OUT`: 64,688 bytes,
  SHA-256 `781E488E17632473AEAAD46B39E6EC9200A4DFDF9BBF227873C3EA902E0DFD3F`.
- Untouched reference source `third_party/reconstruction-of-zzt/SRC/GAME.PAS`:
  SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.

The three changed full-state rows differ from the prior pin only in the
`CurrentTick` value at token 30: `9→419`, `10→420`, and `11→1`. The output
keeps the Pascal capture's intentional trailing spaces; `.gitattributes`
disables only the trailing-space diff warning for this fixture.

Toolchain: Turbo Pascal 5.5 (`TPC.EXE`, SHA-256
`3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`),
DOSBox-X 2022.09.0 (SHA-256
`B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`),
Android NDK 27.2.12479018 / Clang 18.0.3 for the shared WebAssembly replay,
and Node v22.19.0. The verification checkpoint is local source commit
`a0f0741e2e99a62a726523862c8d1923ad7838b3` (tree
`70f9ad12faca83e53d0eeedcd3d38fe827b6d9f6`), published through the connected
GitHub integration as
[`e0ecdb1a294ca4fe2f2fed523c36d04eab7830ea`](https://github.com/kerryhigh/zzt-port/commit/e0ecdb1a294ca4fe2f2fed523c36d04eab7830ea).

## Remaining scope

This verifies the 420-to-1 rollover on one accepted player-save route and its
two following real game cycles. It does not establish every lifecycle or clock
schedule row, nor does it earn E2-10 integrated-fixture or clean-suite credit.
E2-03-AC001 and AC004 remain partial; the broader transition matrix and other
schedule edges remain release work.
