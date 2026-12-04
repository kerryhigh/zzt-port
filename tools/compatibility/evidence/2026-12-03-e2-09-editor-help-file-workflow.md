# E2-09 supplemental: external `.HLP` edit/save workflow

## Result

One successful external-file route through the original compiled-Pascal `EditorEditHelpFile` now has direct evidence. Four fresh Turbo Pascal/DOSBox-X sessions across two focused verifier runs repeated the same five-byte saved-file output. In each run, the shared LibZoo path matched **5/5 saved bytes** (`10/10` byte observations across both comparisons). The production harness also confirmed one read and one write of `TEST.HLP`, with the expected path and modes. The focused runtime suite passed in both runs; a separate runtime-suite run after fixing the harness link support passed as well.

The exact saved bytes are `58 41 5A 0D 0A` (`XAZ\r\n`), SHA-256 `01C9191B91257CC84C2E95E122849E534675E865FA35B17E964353D68B0FB248`. The pinned output is [EDHLP.OUT](../../pascal-compat/oracle-outputs/EDHLP.OUT), stored as raw bytes so DOS CRLF is preserved.

This is one successful edit route. E2-09-AC001, AC002, AC004, and AC005 remain partial; the frozen inventory stays at 54 cases. No integrated fixture, clean-suite credit, acceptance closure, or blocker closure is added.

## Source-derived mapping (S)

- `EDITOR.PAS::EditorEditHelpFile` prompts for an alphanumeric base name, loads `'*' + filename + '.HLP'`, sets the title, enters `EditorOpenEditTextWindow`, saves `filename + '.HLP'`, then frees and closes the text window.
- `TXTWIND.PAS::TextWindowOpenFile` treats the leading `*` as an external-file request. `TextWindowSaveFile` rewrites the named text file and writes each line with Pascal `WriteLn`.
- The shared engine path is `zoo_window_open_file`, `zoo_window_edit_begin`, `zoo_window_edit_key`, and `zoo_window_save_file` in `third_party/libzoo/src/libzoo/zoo_window.c`. The prompt and visual window dispatch remain frontend concerns; the file loading, edit state, and saved bytes are shared engine behavior.
- Untouched reconstructed source SHA-256 values: `EDITOR.PAS` `12907752E967BF49D64A3436ED8E6F9054AAA1C5C97A54D0D1B4D1D37F4D4C16D1`; `TXTWIND.PAS` `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`.

## Direct compiled-Pascal probe (D)

`tools/pascal-compat/EDTBRCH.PAS::CaptureEditorHelpFileWorkflow` creates `TEST.HLP` containing `AZ` plus a line ending, sets `ResourceDataHeader.EntryCount := -1` to select the external-file branch, supplies `TEST`, Enter, `X`, Escape at existing input boundaries, and calls the original `EditorEditHelpFile`. It reopens the resulting file in binary mode and captures its bytes in `EDHLP.OUT`.

The staged verifier only injects deterministic input and quiets screen output. It does not replace or patch `EditorEditHelpFile`, `TextWindowOpenFile`, `TextWindowEdit`, or `TextWindowSaveFile` semantics. The two focused runs each used two fresh DOSBox-X sessions and repeated the pinned output.

## Direct differential and production regression (DP/P)

`compare-editor-help-file.js` compares the direct output with the production WASM route. The production route opens `*TEST.HLP`, starts the shared edit state at the source-equivalent initial cursor position, inserts `X`, exits with Escape, and saves through the shared I/O driver. Both comparisons matched all five bytes. The production smoke also asserts one read open, one write open, the `TEST.HLP` path, and the expected modes. No allocator address or host pointer value is compared.

Commands:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorStatTextBranchesOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The focused Pascal command was run twice; both invocations exited 0 and ran the runtime suite. The separate runtime command also exited 0. Toolchain: Borland Turbo Pascal 5.5 (TPC SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`), Node v22.19.0, Python 3.13.7, and Android NDK 27.2.12479018 / Clang 18.0.3 for the WASM production harness. Proprietary compiler and emulator binaries remain external and are not included in the repository.

## Remaining limits

This evidence does not cover an empty/cancelled name, missing or unreadable `.HLP`, failed save or write, packaged-resource help, multiple-line edits, all editor key paths, DOS filename edge cases, or the complete `EditorLoop` dispatch. These remain under the existing finite E2-09 acceptance cases. This focused route is not an integrated gameplay fixture or clean release verification.

## Checkpoint provenance

- Local probe/oracle commit: `46012e3d4aa5ceb6a3f53488dccd33c38bda27d8`; tree `e560ee2794e2d4d34ab00a1973e54e22417b89cc`; parent `66286e683fb317fb989fc5ce0cc06994a798d975`.
- Connected GitHub integration mapping: [`513f3b35a3bdf8f12a27be0e454ff7f7c11f0f7c`](https://github.com/kerryhigh/zzt-port/commit/513f3b35a3bdf8f12a27be0e454ff7f7c11f0f7c) has the same tree and remote parent `3078838f5b143639d0305c86013aa2c0d7f61aea`.
- Raw-CRLF metadata follow-up: local `f2329fe3d581c10b50ca1e978bfb172b419e2b99`, tree `c8a013196d11b5b271a60f9f3cfbe9925aa39828`; published as [`76dc88363d4eb41d6c9a018bc3568916885b72ce`](https://github.com/kerryhigh/zzt-port/commit/76dc88363d4eb41d6c9a018bc3568916885b72ce). The integration-verified `main` head was this follow-up commit.
