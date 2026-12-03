# E2-09 Scroll program-text replacement

## Result

The original Pascal editor path serialized a Scroll program as `X`, carriage return, `Y`, carriage return. Its output repeated identically in **2/2 fresh DOSBox-X sessions**. The shared LibZoo update matched all **5/5 text-length and byte fields** in the direct differential. The focused production compatibility suite exited 0.

This is one program-text replacement route. E2-09-AC002 and E2-09-AC004 remain partial. It adds no acceptance case, clean-suite credit, E2-10 integrated-fixture credit, or release-blocker closure.

## Direct compiled-Pascal probe (D)

- Untouched reference sources: `third_party/reconstruction-of-zzt/SRC/EDITOR.PAS` (SHA-256 `12907752e967bf49d64a3436ed8e6f9054aaa1c5c97a54d0d4b1d37f4d4c16d1`), `TXTWIND.PAS` (`f389f2e73cc764933ac16f7a247841b955af4b7519025d96586fb0a04a9c509a`), `INPUT.PAS` (`7b36ff4a6c3f607db86bef210a7ed8a924b25fafa3acb13c5553702ce933bcea`), and `ELEMENTS.PAS` (`9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`).
- Probe: `tools/pascal-compat/EDTEXT.PAS`, SHA-256 `59261b01693d384c288741a21dcba7b5f4f445488d5036ea1e6f5f3d37931fdd`.
- Pinned capture: `tools/pascal-compat/oracle-outputs/EDTEXT.OUT`, 15 bytes, SHA-256 `84ef23c40b8d3dacda23ca3ac6d842794ea9908fd4df34cb095b9b239715a439`.
- Capture contents:

```text
4 88 13 89 13
```

The staged verification copy invokes the original nested path `EditorLoop -> EditorEditStat -> EditorEditStatText -> EditorOpenEditTextWindow -> TextWindowEdit`. `TextWindowInit(5, 3, 50, 18)` reproduces the normal ZZT startup text-window setup. The controlled board has one Scroll stat at `(30,12)` with the original bytes `OLD` plus carriage return. A deterministic input tape sends Enter, Ctrl-Y, `X`, Enter, `Y`, Escape. The resulting four bytes are `X`, CR, `Y`, CR; the reported length is 4. The staging hook supplies input and captures output after the original editor routine returns. It does not patch Pascal gameplay or editor mutation semantics.

Focused command (paths may be adjusted for another local Turbo Pascal 5.5 and DOSBox-X installation):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorStatTextOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; proprietary and not redistributed); DOSBox-X 2022.09.0 (SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Node v22.19.0; Python 3.13.7.

## Source-derived mapping (S)

The original editor opens the Scroll program through `EditorEditStatText` and the text-window editor; the text is written back to the existing stat buffer after the edit route completes. `TextWindowEdit` exits on Escape, and `EditorEditStatText` serializes the returned lines after that call without a cancel check. The probe's Escape follows the replacement, so it exercises that exit-after-edit route; it does not separately capture immediate Escape with unchanged text. Cursor navigation, deletion variants, longer text and boundary behavior, and other stat types remain outside this probe.

## Production differential (DP)

- Shared implementation: `third_party/libzoo/src/libzoo/zoo_editor.c::zoo_editor_update_stat_text`.
- Comparator: `tools/pascal-compat/compare-editor-stat-text.js`, SHA-256 `14ab22c6bedf414a762b965da4485872209d2a19f3705adf6f3e319dbb61d398`.
- One direct Pascal/production comparison matched length plus all four text bytes (**5/5 fields**); exit code 0 and zero unexplained differences.
- The comparator separately checks the production return value and capture fixture structure. Those are production assertions, not additional Pascal differential fields.

## Production-only regression (P)

`tools/runtime-compat/editor_flood_fill.c::run_editor_update_stat_text_checks` exercises the same shared production API. `tools/runtime-compat/editor-flood-fill-smoke.js` validates the captured return, length, and bytes, and the focused `tools/runtime-compat/verify.ps1` suite exited 0. This run is a focused runtime-suite result, not the clean engine suite and not an integrated game-loop replay.

## Scope and limits

No production engine source or reconstructed Pascal gameplay source changed for this route. The focused command used the same probe, comparator, production regression, and runner contents committed as local source checkpoint `69c79673b782b7d3f081eb2f6c05961a0dbd9e25` (tree `d503698553b63b54bc7725059d0fa80cdd028b77`, parent `9dcc34724fdf75c2366176928bda4475c66ba513`). The connected GitHub integration published the same tree with the mapped remote parent as [`29ee70946aa30b494ea9a46186c648fdf3429c1c`](https://github.com/kerryhigh/zzt-port/commit/29ee70946aa30b494ea9a46186c648fdf3429c1c). The evidence and progress text were added after the focused test and do not change its inputs. The run did not cover other text-edit and cursor routes, immediate Escape with unchanged text, limits, malformed states, all editor mutations, serialization round trips, or integrated gameplay. It does not alter the frozen acceptance inventory denominator or any full-suite totals.
