# E2-03 — typed keyboard player-save route

**Result: supplemental D/DP evidence for serialized save bytes only.** E2-03-AC001 and E2-03-AC004 remain partial. This route adds no acceptance case, does not close a blocker, and is not one of the ten E2-10 integrated fixtures.

## Route and comparison

The direct probe uses the reconstructed Turbo Pascal source through the original `GamePlayLoop(false)`, `ElementPlayerTick`, `GameWorldSave`, `WorldSave`, `PromptString`, and `InputReadWaitKey` routines. Its controlled input tape is `S`, `P`, `L`, `Y`, Left, `S`, Enter; the final `Q` exits the Pascal loop after the save. The accepted save-prompt response is supplied only at the existing `SidebarPromptYesNo` boundary. In staged `SidebarPromptString`, mode 9 calls the original `PromptString`. Staged `InputUpdate` supplies the deterministic bytes, and video writes are suppressed. The reconstructed reference source itself remains unchanged.

The direct Pascal output is `PLAYER-KEYBOARD PLS ORIGINAL 1 1 1 100 30 12 8 1`. It records one save-prompt input path, one `GameWorldSave`, one `WorldSave`, the expected 100 health and player position `(30,12)`, and the accepted quit outcome. Two fresh DOSBox-X sessions produced the same 50-byte text output and identical 835-byte `PLS.SAV` files.

The production replay sends the same key prefix through the shared `zoo_tick`/PlayerTick, `zoo_ui_tick`, prompt callback, and production serializer. The captured production save is byte-for-byte equal to the compiled-Pascal `PLS.SAV`: **835/835 bytes**, zero differences. The production comparison stops at the accepted save continuation; it does not send the trailing Pascal-only `Q` or compare the final quit-confirmation state. The production continuation/timer assertions remain separate P evidence.

## Preserved initial state

The EDSAVE Pascal probe intentionally reaches this route after assigning the world name `ABCDEFGHIJKLMNOPQRST`; `WorldCreate` assigns an empty Pascal short string, then the probe assigns `ORIGINAL`. Turbo Pascal retains the twelve-byte tail `IJKLMNOPQRST` in the fixed string field, and those bytes are present in the saved file. The production test harness reproduces this sequence using the shared Pascal-string assignment helper. The route also uses `BoardCount=1` with an empty second board record, matching the direct probe.

Two exploratory comparisons were excluded while aligning this test state. The first omitted the empty board record and differed at byte 2 (`BoardCount`, 835-byte Pascal file versus 833-byte production file). The second included that record but used a zeroed string tail and first differed at byte 38. Both differences were fully explained by the unequal harness setup; after modeling the source-defined initial state, the pinned direct output and production file match. Neither is an unexplained engine mismatch.

## Artifacts and reproduction

- `tools/pascal-compat/oracle-outputs/EDSTKEY.OUT`: 50 bytes; SHA-256 `F1CF73DAD97501D61AE8BB6ECBA4969A2DB1450930CF5B23546D9302E3D4AE87`.
- `tools/pascal-compat/oracle-outputs/EDSTKEY.SAV`: 835 bytes; SHA-256 `B4194580F240C7ADADDD4E69FD045D385A90D5A5F007B0FB7C413C78D5233192`.
- The output and save file repeated identically in two fresh direct Pascal sessions. A subsequent non-capture run recompiled both sessions and checked the pinned files. The focused Pascal verifier, three final aligned runtime-suite invocations, and a final direct replay of the built runtime harness exited 0. The runtime suite includes the exact Pascal/production save-byte comparison; the focused serializer suite also exited 0.
- The final aligned `tools/runtime-compat/run.js` comparison printed `835/835 bytes` for `S → PLY → Left → S → Enter`. No full gameplay-state comparison is claimed for the suffix after save.

Reproduce with the external Turbo Pascal 5.5 and DOSBox-X dependencies installed:

```powershell
$dosbox = $env:DOSBOX_X_EXE
if (-not $dosbox) { $dosbox = (Get-Command dosbox-x.exe).Source }
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -EditorSaveChangedOnly -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable $dosbox
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
```

Toolchain for this focused run: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`, not redistributed); DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`, not redistributed); Node.js v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 for the WebAssembly runtime harness.

The untouched reconstructed `GAME.PAS` and `INPUT.PAS` reference files have SHA-256 values `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596` and `7B36FF4A6C3F607DB86BEF210A7ED8A924B25FAFA3ACB13C5553702CE933BCEA`, respectively. The compatibility runner applies the deterministic input hooks only to its ignored verification staging copy.

Source checkpoint: local `2be96823a4f4cbda8e6c62d14e06b777e17b1c6c`, published in [`9bada6cd97334ca04d4ada0df89f88235f222b14`](https://github.com/kerryhigh/zzt-port/commit/9bada6cd97334ca04d4ada0df89f88235f222b14); both use tree `9732154dc2a5138c1b8fa6ad47233ae5ed6c31fd`. No Engine 2.0 acceptance status, integrated fixture count, or clean-suite result changed.
