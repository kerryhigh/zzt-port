# E2-03 — typed keyboard player-save routes

**Result: supplemental D/DP/P evidence for the accepted save, empty-name refusal, Escape refusal, and selected final state.** E2-03-AC001 and E2-03-AC004 remain partial. This adds no acceptance case, does not close a blocker, and is not one of the ten E2-10 integrated fixtures or a clean-suite run.

## Routes and comparison

The direct probe runs reconstructed Turbo Pascal gameplay through `GamePlayLoop(false)`, `ElementPlayerTick`, `GameWorldSave`, `WorldSave`, original `PromptString`, and `InputReadWaitKey`. It now captures three typed-key outcomes:

- Accepted name: `S`, `P`, `L`, `Y`, Left, `S`, Enter, followed by direct-Pascal-only `Q`. The final filename is `PLS`.
- Accepted empty name: `S`, eight Backspaces, Enter, then `Q`. The final filename remains `OLDNAME`; `WorldSave` is not called.
- Escape: `S`, Escape, then `Q`. The final filename remains `OLDNAME`; `WorldSave` is not called.

The accepted save-prompt response is supplied at the existing `SidebarPromptYesNo` boundary. Staged `SidebarPromptString` modes call original `PromptString`; staged `InputUpdate` supplies the deterministic tapes; video writes are suppressed. These hooks only capture output and control inputs in ignored verification staging copies. The reconstructed Pascal gameplay source remains unchanged.

The pinned direct output is 314 bytes and records the three routes plus ten state fields for each:

```text
PLAYER-KEYBOARD PLS ORIGINAL 1 1 1 100 30 12 8 1
PLAYER-KEYBOARD-STATE 0 1 0 1 0 0 0 0 0 0
PLAYER-KEYBOARD-EMPTY OLDNAME ORIGINAL 1 1 0 100 30 12 11 1
PLAYER-KEYBOARD-EMPTY-STATE 0 1 0 1 0 0 0 0 0 0
PLAYER-KEYBOARD-CANCEL OLDNAME ORIGINAL 1 1 0 100 30 12 3 1
PLAYER-KEYBOARD-CANCEL-STATE 0 1 0 1 0 0 0 0 0 0
```

Each route line includes filename/world name, `IsSave`, save/open request count, `WorldSave` count, health, player position, direct input-poll count, and the direct-Pascal `Q` exit result. Each state line records current board, board count, paused state, player cycle, score, ammo, gems, torches, torch ticks, and energizer ticks. Input-poll counts are recorded but not compared.

Two capture sessions repeated the direct output identically. Two more fresh sessions matched the pinned output and save. The production replay sends the same accepted, empty-name, and Escape key sequences through the real player tick, shared prompt/keyboard path, UI save consumer, and production serializer. Across two runtime-suite runs:

- The accepted route matched the complete `.SAV`: **835/835 bytes** per run. Both sides also assert filename `PLS` and world name `ORIGINAL`.
- Empty-name and Escape routes each matched the selected no-save outcome and preserved `OLDNAME`.
- All three routes matched **16/16 selected numeric state fields each**, or **48/48 fields per run**: `IsSave`; save/open and `WorldSave`/close counts; health; player X/Y; current board; board count; paused state; player cycle; score; ammo; gems; torches; torch ticks; and energizer ticks.

Both focused Pascal invocations passed the runtime suite and serializer suite (**2/2 each**). The production replay stops after each prompt continuation; it does not send the Pascal-only trailing `Q`. The quit-only `GamePlayExitRequested` result and direct input-poll counts are outside the differential. These are selected final-state checkpoints, not per-cycle comparisons or a complete E2-03 transition/schedule matrix. Other PlayerTick continuation/timer assertions remain P-only evidence.

## Preserved initial state and excluded attempts

The probe first assigns the world name `ABCDEFGHIJKLMNOPQRST`; `WorldCreate` assigns an empty Pascal short string, then the probe assigns `ORIGINAL`. Turbo Pascal retains the twelve-byte tail `IJKLMNOPQRST` in the fixed string field. The production test harness uses the shared Pascal-string assignment helper to reproduce this source-defined state. The route also uses `BoardCount=1` with an empty second board record.

Two earlier exploratory byte comparisons were excluded while aligning that setup. The first omitted the empty second board record and differed at byte 2 (`BoardCount`, Pascal file 835 bytes versus production 833). The second included the empty board but zeroed the Pascal short-string tail and first differed at byte 38. Both were non-equivalent harness states, not engine mismatches. The pinned direct output and accepted production save now match; unexplained mismatches in these focused runs: **0**.

A later exploratory extension temporarily captured the post-save accepted-end-play boundary. Its exit-request field matched, but Pascal `CurrentTick=11` differed from production `CurrentTick=3`. The comparison did not normalize the timing setup: Pascal used `TickSpeed=0` and its `GamePlayLoop` polling cadence; production used `tick_speed=1`, `tick_duration=1`, `current_tick=1`, and forced elapsed cycles. This is an excluded, non-equivalent harness comparison, not evidence of an engine mismatch. The temporary probe/harness edits were reverted; no gameplay source or pinned oracle output was changed, and this adds no passing or acceptance credit.

## Artifacts and reproduction

- `tools/pascal-compat/oracle-outputs/EDSTKEY.OUT`: 314 bytes; SHA-256 `52DA187DF229E0B1761B63BDB902255E03618B41B8A7879CFDA3204EB85CA74D`.
- `tools/pascal-compat/oracle-outputs/EDSTKEY.SAV`: 835 bytes; SHA-256 `B4194580F240C7ADADDD4E69FD045D385A90D5A5F007B0FB7C413C78D5233192`. Only the accepted-name route writes this file.
- Direct-Pascal evidence: four sessions total, including two repeated capture sessions and two pinned-output sessions. The focused capture and pinned-oracle runs each passed the runtime and serializer suites, 2/2 each.
- The evidence remains supplemental: no acceptance status, E2-10 fixture count, clean-suite status, or blocker closure changed.

Reproduce with the external Turbo Pascal 5.5 and DOSBox-X dependencies installed:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -EditorSaveChangedOnly -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable $dosbox
```

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; proprietary, not redistributed); DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; external, not redistributed); Node.js v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 for the WebAssembly runtime harness.

The untouched Pascal reference sources are `third_party/reconstruction-of-zzt/SRC/GAME.PAS` (SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`) and `third_party/reconstruction-of-zzt/SRC/INPUT.PAS` (SHA-256 `7B36FF4A6C3F607DB86BEF210A7ED8A924B25FAFA3ACB13C5553702CE933BCEA`). Relevant routines are `PromptString` at GAME.PAS:559, `WorldSave` at :763, `GameWorldSave` at :815, `GamePlayLoop` at :1416, `InputReadWaitKey` at INPUT.PAS:384, and `ElementPlayerTick` at ELEMENTS.PAS:1315 (S-key branch around :1435). Deterministic hooks are applied only to ignored verification staging copies.

Source checkpoint: local `51ebcce74005366f81a13a2f03d444573551a0d8`, tree `6413cebfa69de316860bda3787f9558104c30cbf`; published through the connected GitHub integration as [`1c4e545b01bd189f08a1e3d5c203b626641a8602`](https://github.com/kerryhigh/zzt-port/commit/1c4e545b01bd189f08a1e3d5c203b626641a8602), with the same tree. Local parent `9246f465b5d4e9c5f344471a64781a72cd976de9` maps to published parent `123f3329419dfa62e049ce4d65455f142c7e5fd3`. No acceptance status, E2-10 fixture count, clean-suite status, or blocker closure changed.
