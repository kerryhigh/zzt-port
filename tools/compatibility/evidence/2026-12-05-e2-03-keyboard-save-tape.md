# E2-03 — typed keyboard player-save route

**Result: supplemental D/DP/P evidence for the accepted save and selected save-return state only.** E2-03-AC001 and E2-03-AC004 remain partial. This route adds no acceptance case, does not close a blocker, and is not one of the ten E2-10 integrated fixtures or a clean-suite run.

## Route and comparison

The direct probe runs the reconstructed Turbo Pascal source through `GamePlayLoop(false)`, `ElementPlayerTick`, `GameWorldSave`, `WorldSave`, original `PromptString`, and `InputReadWaitKey`. Its gameplay/prompt tape is `S`, `P`, `L`, `Y`, Left, `S`, Enter; a trailing `Q` exits the direct Pascal loop after the save. The accepted save-prompt response is supplied at the existing `SidebarPromptYesNo` boundary. Staged `SidebarPromptString` mode 9 calls original `PromptString`; staged `InputUpdate` supplies the deterministic tape; video writes are suppressed. Instrumentation only captures output and supplies controlled inputs; the reconstructed Pascal gameplay source remains unchanged.

The pinned direct output contains:

```text
PLAYER-KEYBOARD PLS ORIGINAL 1 1 1 100 30 12 8 1
PLAYER-KEYBOARD-STATE 0 1 0 1 0 0 0 0 0 0
```

The first line records the final save name/world name, IsSave flag, one save request and WorldSave call, health and player position, plus the eight direct InputUpdate reads and accepted exit. The second captures ten additional defined state fields: current board, board count, paused state, player cycle, score, ammo, gems, torches, torch ticks, and energizer ticks. Four direct-Pascal sessions passed: two fresh capture sessions repeated identically, and two further sessions matched the pinned output and save.

The production replay sends the same key prefix through `zoo_tick`/PlayerTick, `zoo_ui_tick`, the shared prompt and keyboard-input path, and the production serializer. It matched the Pascal `.SAV` byte-for-byte (**835/835 bytes**) in both the capture and pinned-oracle focused runs. Those two runs also compared **16/16 selected numeric fields**: IsSave; save/open and WorldSave/close counts; health; player X/Y; current board; board count; paused state; player cycle; score; ammo; gems; torches; torch ticks; and energizer ticks. Both sides also assert the final save name `PLS` and world name `ORIGINAL`.

The production replay stops after the accepted Enter/save continuation. It does not send Pascal's trailing `Q`; the quit-only `GamePlayExitRequested` state and direct input polling count are therefore outside the differential. This is a final selected-state checkpoint, not a per-cycle or full post-quit comparison. Other PlayerTick continuation/timer assertions remain P-only evidence.

## Preserved initial state

The EDSAVE Pascal probe first assigns the world name `ABCDEFGHIJKLMNOPQRST`; `WorldCreate` then assigns an empty Pascal short string, and the probe assigns `ORIGINAL`. Turbo Pascal retains the twelve-byte tail `IJKLMNOPQRST` in the fixed string field, and those bytes appear in the saved file. The production test harness reproduces the sequence using the shared Pascal-string assignment helper. The route also uses `BoardCount=1` with an empty second board record, matching the direct probe.

Two earlier exploratory comparisons were excluded while aligning this setup. The first omitted the empty second board record and differed at byte 2 (`BoardCount`, Pascal file 835 bytes versus production 833). The second included that record but zeroed the Pascal short-string tail and first differed at byte 38. Both were harness-state mismatches; after modeling the source-defined initial state, the pinned direct output and production file match. Neither is an unexplained engine mismatch.

## Artifacts and reproduction

- `tools/pascal-compat/oracle-outputs/EDSTKEY.OUT`: 93 bytes; SHA-256 `517D6A0895A61BA52B09C20F497B866F9E5B06A40A1426827E184EEB3BA6EFC0`.
- `tools/pascal-compat/oracle-outputs/EDSTKEY.SAV`: 835 bytes; SHA-256 `B4194580F240C7ADADDD4E69FD045D385A90D5A5F007B0FB7C413C78D5233192`.
- The focused capture run and the subsequent pinned-oracle run each recompiled two fresh Pascal sessions. Both runs passed the runtime suite, including the 835-byte and 16-field same-tape differential, and the serializer suite: 2/2 focused runtime invocations and 2/2 serializer invocations passed. No clean-suite or E2-10 count changed.
- The two direct Pascal sessions in each verifier invocation matched one another; the standard invocation also checked the 93-byte output and 835-byte save against the pinned files.

Reproduce with the external Turbo Pascal 5.5 and DOSBox-X dependencies installed:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -EditorSaveChangedOnly -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable $dosbox
```

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; proprietary, not redistributed); DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; external, not redistributed); Node.js v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 for the WebAssembly runtime harness.

The untouched Pascal reference sources are `third_party/reconstruction-of-zzt/SRC/GAME.PAS` (SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`) and `third_party/reconstruction-of-zzt/SRC/INPUT.PAS` (SHA-256 `7B36FF4A6C3F607DB86BEF210A7ED8A924B25FAFA3ACB13C5553702CE933BCEA`). Relevant routines are `PromptString` at GAME.PAS:559, `WorldSave` at :763, `GameWorldSave` at :815, `GamePlayLoop` at :1416, `InputReadWaitKey` at INPUT.PAS:384, and `ElementPlayerTick` at ELEMENTS.PAS:1315 (S-key branch around :1435). Deterministic hooks are applied only to ignored verification staging copies.

Source checkpoint: local `c85627cb6793164dd2c4537a3f7e9bbb2cf39b6b`, published in [`1512e5b73091f350fe0fc1542c8c530611625d22`](https://github.com/kerryhigh/zzt-port/commit/1512e5b73091f350fe0fc1542c8c530611625d22); both use tree `0663d052e1f82471b8038066b149ad75ed1ae5d5`. The subsequent evidence/report checkpoint records the oracle hashes and result. No acceptance status, E2-10 fixture count, clean-suite status, or blocker closure changed.
