# E2-08 `DrawPlayerSurroundings` phase-1 origin matrix

**Classification:** supplemental D+DP evidence for E2-08-AC002. The acceptance case remains partial; this adds no acceptance ID, E2-10 fixture, clean-suite credit, or blocker-closure credit.

## Scope and result

The existing `DRAWRNG.PAS` direct compiled-Pascal probe calls the original `DrawPlayerSurroundings(x,y,1)` for every legal player origin (`x=1..60`, `y=1..25`). The comparator runs LibZoo's actual `zoo_draw_player_surroundings` routine for the same ordered origins. For each independent matrix row, both sides start with deterministic seed zero and player health 100. Since the player tile is at the bomb origin, every case also executes `BoardDamageTile` → `DamageStat(0)` and `DisplayMessage`; the comparison now captures the resulting player, message-timer, and sound-queue state alongside ordered cell writes. Neither reference gameplay nor production engine code was changed.

All **1,500/1,500 origins** matched. The capture contains **297,256 ordered cell writes**, **1,189,024 event fields**, **12,000 origin/header fields**, and **55,500 post-damage state fields** (37 per origin), for **1,256,524 compared fields**. Those state fields include health, board time, message bytes, player tile/stat, the message-timer tile and stat parameters, and sound queue priority plus the exact eight queued pattern bytes. Every row matched its write count, overflow state, resulting RNG words, captured tile element and color, coordinates, DOS attribute, CP437 character byte, and captured state. There were no capture overflows, out-of-board writes, or unexplained differences. The controlled seed changed at 106 origins. The maximum row contained 248 events.

The raw Turbo Pascal `file of integer` output is [`2026-12-10-e2-08-draw-surroundings-phase1-origin-matrix.bin`](2026-12-10-e2-08-draw-surroundings-phase1-origin-matrix.bin), 2,513,048 bytes, SHA-256 `BA9613A9A9A749ED3855EB0E4D241A19AB6F9CEF8ABED8F511F564A178AEC2E5`. Each variable-length row stores the eight origin/RNG/tile header integers, ordered four-integer cell events, then 37 fixed state integers for health, board time, message length and five bytes, player position/tile, message tile/stat fields, and sound priority/length/eight logical pattern bytes. All integers are 16-bit little-endian Turbo Pascal `integer` values.

## Controlled setup and diagnostics

Each origin calls the same staged `BoardCreate` setup, prepares the probe's solid board and special cells, moves the player stat/tile to that origin, explicitly sets `World.Info.Health := 100`, and sets `RandSeed := 0` immediately before the original call. The production harness initializes the matching `BoardCreate` outside ring (`E_BOARD_EDGE`, color 0), solid interior, player state, health, and seed. The health reset makes the 1,500 rows independent; it does not change either implementation's gameplay semantics. This direct routine probe starts with `TickTimeDuration`/`state.tick_duration` at zero, as no `GamePlayLoop` has assigned a play-cycle duration.

Harness diagnostics were corrected before the passing comparison and are not counted as engine differentials. The Pascal `WorldCreate` call is performed once for the probe, so health otherwise carried across rows; making the Pascal per-row health explicit aligned the intended independent-case setup. An early comparator also assumed the phase-0-specific 247-event maximum; origin `(24,12)` emits 248 phase-1 events, so the capture uses its existing 512-event capacity. The first state-capture attempt showed that the C harness had left `[0][0]` zeroed while Pascal `BoardCreate` seeds the out-of-board ring; the harness was aligned with `E_BOARD_EDGE`, and the repeat run then matched. This was a controlled-input discrepancy, not an engine defect.

The original sound timer interrupt can advance `SoundBufferPos`, `SoundDurationCounter`, and `SoundIsPlaying` between a routine return and capture, depending on host timing. Those interrupt-driven playback fields are deliberately excluded from this direct call comparison. The stable sound queue priority, logical buffer length, and exact pattern bytes are compared; sound timer/playback behavior remains covered by its existing timing probes.

The direct Pascal callback capture records output at the original `VideoWriteText` boundary and suppresses physical display output. The production capture wraps the actual shared routine and copies its ordered callback events. There is no replacement movement model, changed oracle expectation, synthetic timer, physical audio device, allocator-address comparison, or framebuffer substitute in this probe.

## Verification

Focused verification command from the repository root:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -DrawSurroundingsRngOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

Exit code: **0**. It compiled the reconstructed Pascal engine and probe with Turbo Pascal 5.5, executed two fresh DOSBox-X capture sessions and verified byte-identical output, ran the shared runtime compatibility suite (exit 0), and passed the D/DP comparator. A second standalone comparator replay over the retained outputs also passed. The complete clean E2-11 suite was not run by this focused command.

Per-run totals: 1,500 origins, 297,256 ordered writes, 55,500 post-damage state fields, 1,256,524 total fields, zero overflows, zero out-of-board writes, and zero unexplained mismatches. The same run retained the earlier phase-0 matrix result (1,500 origins / 297,150 writes) and the seven centered phase-1 RNG cases (77/77 state fields and 1,736 writes); those totals are not added to the phase-1 origin count.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9.

## Revisions and hashes

The state-capture probe/harness checkpoint is local commit `0b869ebe1f6a37c2296a02385381bba11a322975`, tree `76920630ee808b863b12dd93fd592b69940ce559`. Its connected-integration publication is commit [`01291954b09fb243b7c2add35214fd4697984f10`](https://github.com/kerryhigh/zzt-port/commit/01291954b09fb243b7c2add35214fd4697984f10), parent `0af80a73e2a7fafd615ed4708d97b4610e12c0e6`, same tree.

| Input or tool | SHA-256 |
| --- | --- |
| Untouched reference `ELEMENTS.PAS` | `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71` |
| Untouched reference `GAME.PAS` | `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596` |
| Pascal probe `DRAWRNG.PAS` | `68A5F24B7B885F15A4F610A3EC9289D7CE8F4CC392CFF60C6588BBC4FFCF8663` |
| Comparator | `FA9176134B53D51D4824F20634630CCB5518A573E8ABEA91EB6E74809DEBA06F` |
| Production capture harness | `4870EC93DAB209E3597DD58F5E9ED93CF05845F600792936D201BAA6DB257953` |
| Pascal verifier | `3FAE8AA6C1B73FC7AB778ADE0F1244FB6EBC6DF156DF758EF3684C91BC86E5DC` |
| Runtime verifier | `CA3E2A655035A090F6CADA270AD0D5A1EEA091D28530C2E6EBBB4E694743DA96` |
| Built `oop_movement.wasm` (312,448 bytes) | `A3B9A872212EFA5EA94D01C79D27F5970C18269F6451B96975B9F0285A77B2F2` |
| Raw phase-1 capture | `BA9613A9A9A749ED3855EB0E4D241A19AB6F9CEF8ABED8F511F564A178AEC2E5` |

The frozen acceptance inventory remains at 58 top-level cases. E2-08-AC002 remains partial because the broader cell-output/caller inventory is still open. This evidence does not claim an integrated replay, clean-suite result, or blocker closure.
