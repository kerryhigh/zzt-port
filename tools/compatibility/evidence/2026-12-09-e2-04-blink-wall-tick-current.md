# E2-04 current-source Blink Wall tick matrix

## Result

The current-source direct compiled-Pascal `ElementBlinkWallTick` probe passed its production comparison: **15/15 routes and 600/600 fields matched**. The shared runtime compatibility suite passed with exit code 0. The 16 existing frozen branch rows now have route/loop mappings based on their exact fixture setup. No acceptance ID was added; E2-04-AC001 remains partial, with no E2-10 or clean-suite credit.

| Route | Branch behavior |
| --- | --- |
| delay countdown | P3 decrements while phase is not active |
| P1-derived delay | P3=0 initializes from P1+1, then remains delayed |
| horizontal ray growth | horizontal ray propagates through empty cells to a boundary |
| matching horizontal ray clear | same-color east-west rays clear before boundary processing |
| wrong-color ray target | color mismatch stops the ray-clear loop |
| horizontal destructible Gem target | Gem damage then ray propagation |
| horizontal solid target | nondestructible boundary |
| horizontal player push up / down | upper opening first; lower opening fallback |
| horizontal trapped player damage | both vertical openings blocked |
| vertical player push right | right opening succeeds |
| vertical fallback left-check/right-move quirk | left is checked, but the original routine moves right |
| vertical trapped player damage | both horizontal openings blocked |
| matching vertical ray clear | same-color north-south rays clear |
| vertical destructible Gem target | Gem damage then ray propagation |

The frozen 16 branch IDs are `E2-04-BR-ELEMENTS-0810`, `0812`, `0816`, `0821`, `0831`, `0833`, `0834`, `0837`, `0839`, `0840`, `0842`, `0845`, `0847`, `0851`, `0852`, and `0858`. The `repeat until hitBoundary` row records per-route body iterations and stop outcomes. Predicate booleans and loop counters are not instrumented; route assignments are **S-derived**. Captured Pascal and production states are direct **D/DP** evidence, while the runtime suite is **P** evidence.

## Reproduction and captures

- Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BlinkWallTickOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'`; exit code 0.
- The command freshly compiled the reconstructed Pascal engine with Turbo Pascal 5.5 under DOSBox-X, ran `BLINKPRB.PAS`, ran the shared runtime compatibility suite, and compared the direct Pascal output against the current shared production callback.
- Raw direct-Pascal capture: [`2026-12-09-e2-04-blink-wall-tick-current.out`](2026-12-09-e2-04-blink-wall-tick-current.out), 1,580 bytes, SHA-256 `9BF9B8367841B4101C370CC50782D6046F2FA70EB2035EBFFF6D430D01CF2251`. This matches the raw capture hash from the earlier 15-route matrix; this checkpoint nevertheless ran one fresh direct Pascal session.
- Production capture: `build/runtime-compatibility/oop_movement.wasm` (ignored), 292,013 bytes, SHA-256 `A6E23682764AF58EFCE90142E9EA1652A871BD820D495A1332553042C21C8526`.
- Toolchain: Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0 SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node v22.19.0; Python 3.13.7. The proprietary toolchain remains external and is not distributed.

## Interventions and limits

The fixture controls player and Blink Wall positions, phase fields, direction, ray colors, target tiles, and adjacent cells. `VideoWriteText` alone is redirected to a no-op so display output does not contaminate the capture. The original Pascal callback, movement, tile damage, and player damage routines execute. No gameplay source was modified.

This focused callback matrix does not capture logical sound queue bytes, malformed or out-of-board coordinates, or integrated gameplay. Other callback and interaction criteria remain open; the matrix does not close E2-04 or any release blocker.
