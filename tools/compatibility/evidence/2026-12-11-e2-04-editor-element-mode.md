# E2-04 — editor element-mode and Invisible drawing

Date: 2026-12-11  
Evidence class: D+DP+P+S. This is focused source-routine evidence only; E2-04-AC001 remains partial.

## Pascal behavior and production mapping

`EDITOR.PAS:625` enters editor mode through `InitElementsEditor`. `ELEMENTS.PAS:1952-1958` calls `InitElementDefs`, changes `ElementDefs[28].Character` from space (32) to CP437 176, keeps its `COLOR_CHOICE_ON_BLACK` sentinel (255), and sets `ForceDarknessOff`. `InitElementsGame` at `ELEMENTS.PAS:1960-1964` restores the base table and clears that flag.

The shared implementation exposes `zoo_editor_set_active` in `zoo_editor.c`; it keeps the darkness override and editor Invisible-glyph state as separate fields. `zoo_world_create` resets both fields. `zoo_board_draw_tile` uses the editor state for the Invisible glyph while preserving the stored tile color. Android's editor entry, reset/new-world, and exit paths call the shared API; the JNI renderer no longer applies its own Invisible special case.

## Direct Pascal probe

`ELMODE.PAS` compiles and calls the original `WorldCreate`, `InitElementsEditor`, `InitElementsGame`, and `BoardDrawTile` routines from untouched `GAME.PAS` and `ELEMENTS.PAS`. It controls the board darkness, player position, torch time, and two tile records. Its only hook redirects `VideoWriteText` to capture the exact one-cell output; it does not modify Pascal gameplay or rendering semantics. The source unit hashes are unchanged: `GAME.PAS` SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; `ELEMENTS.PAS` SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`.

The six captured definition states cover game/editor/game on a dark board, then game/editor/game on a lit board. Nine ordered tile draws include Invisible with non-default stored color `$4D`, plus Solid during the dark/editor/game sequence. The probe therefore distinguishes the editor glyph from the darkness glyph and verifies that editor mode leaves the tile's stored color intact. Direct Pascal output is pinned at 260 DOS CRLF bytes, SHA-256 `6610C8294A63F9452EF0DE71BA64A9A1141009AB09BE9B84138573D75F23398A`; Git stores the 15 line endings normalized as LF (245-byte blob `c6e851a6becd9094537b788402ec86d2f444d769`).

## Results

- Three direct TP 5.5 sessions passed: one standalone capture and a two-session fresh-run pair. The pair was byte-identical and matched the pinned output.
- Two direct Pascal/production comparisons passed, each matching all 55 normalized fields (six definition/mode states, the draw count, and nine ordered writes): 110/110 aggregate fields.
- The production runtime suite passed twice, once for the standalone comparison and once in `-EditorElementsOnly`.
- The related `-BoardTileOnly` direct-Pascal regression passed 94,841 cases in each of two fresh sessions. It confirms that the existing darkness-only behavior remains separate from editor glyph mode.
- Windows Release x64 rebuilt and CTest passed 3/3. Android `:app:assembleDebug` passed for arm64-v8a and x86_64; `tools/android-compat/verify.ps1` passed all 256 CP437 values, DOS attributes/blink phases, monochrome mapping, and key mappings. No Android device/emulator smoke was run.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node v22.19.0; Python 3.13.7; MSBuild 17.14.19; Windows SDK 10.0.26100.0; Gradle 8.11.1 / Temurin JDK 17.0.20.1.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe' -EditorElementsOnly
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe' -BoardTileOnly
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
node tools/pascal-compat/compare-editor-mode.js build/pascal-compat-editor-elements/ELMODE1.OUT build/runtime-compatibility/world_reload.wasm
powershell -NoProfile -ExecutionPolicy Bypass -File windows/build.ps1
$zztGradleHome = Join-Path (Get-Location) 'build\gradle-home'; $env:GRADLE_USER_HOME = $zztGradleHome; .\gradlew.bat :app:assembleDebug
powershell -NoProfile -ExecutionPolicy Bypass -File tools/android-compat/verify.ps1
```

The code/probe checkpoint is local commit `94454c6fc8b9ba68c39450c5932f64d8c586be95` (tree `0d60d410294b3a2b7df294b02d8707862be55971`), published through the connected GitHub integration as `78a0b2b5285c3c58a1dfe07ee9172bd807afe397` with parent `c2ef74b696c02b407743abea3bbc6dc58fb6eb2f` and the identical tree.

This maps the controlled editor activation, return, darkness, and Invisible draw routes. It does not verify the complete editor-entry workflow, every element-definition side effect, all editor mutations, or an E2-10 integrated replay. No acceptance case, clean-suite credit, integrated-fixture credit, or blocker closure is claimed.
