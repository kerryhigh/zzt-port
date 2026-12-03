# E2-09 editor stat settings: focused Pascal differential

## Result

The selected nested Editor settings route matched the shared LibZoo stat update behavior. This is supplemental `D+DP+P` evidence for **E2-09-AC002** and **E2-09-AC004**; both acceptance cases remain partial, no acceptance identifier or denominator changes, and the run earns no clean-suite, integrated-fixture, or blocker-closure credit.

The direct compiled-Pascal probe ran twice in separate fresh DOSBox-X sessions. Both sessions produced the same 28-byte capture:

```text
2 130 77 1 0 2 130 99 -1 0
```

The pinned output at [`EDPARM.OUT`](../../pascal-compat/oracle-outputs/EDPARM.OUT) has SHA-256 `614d0bd439997986f1f8a262de2a0981c01285b136520d1ff5bebb4318f30551`. `compare-editor-stat-settings.js` compared the selected production route against the direct Pascal capture: **10/10 stat and editor-setting fields matched**, with no unexplained differences. The return value was separately asserted by the production regression.

## Route and controlled setup

`EDPARM.PAS` invokes the original compiled `EditorLoop`, which enters `EditorEditStat` and then the nested `EditorEditStatSettings`. The original Editor routines and gameplay semantics remain compiled from the clean reconstructed Pascal source. Instrumentation is restricted to a deterministic `InputUpdate` tape, controlled board/stat setup, and output capture after the original nested routine returns. The setup places the player at `(29,12)` and a Tiger stat at the editor cursor `(30,12)` so `GetStatIdAt` selects the intended stat; the controlled tape is `Enter, Right, Right, Enter, Right, Right, Enter, Right, Enter`.

The first probe setup put the player stat at the cursor, causing the original `GetStatIdAt` to select stat zero while the capture read stat one. Moving the player one cell away corrected the fixture. This was a probe setup error, not a production compatibility mismatch.

The production differential calls the platform-independent `zoo_editor_update_stat` in `third_party/libzoo/src/libzoo/zoo_editor.c`. Its 10 captured fields cover P1/P2/P3 and direction on the Tiger stat plus the Tiger editor defaults. The route includes the original low-seven-bit P2 value and bullet high bit; the existing P3/direction defaults stay unchanged when that element’s settings are disabled.

The focused production regression also passed. It asserts the shared routine’s success result and all ten fields, including the P2 high-bit behavior and default-setting behavior. It compiles the shared production source; the frontend adapter does not supply alternate game semantics.

## Reproduction

From the repository root, with the external toolchain configured:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorStatSettingsOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Both commands exited `0`. The focused Pascal command was run twice; each fresh DOSBox-X session repeated the pinned output. The runtime regression compiled the production harness to `build/runtime-compatibility/editor_flood_fill.wasm` (SHA-256 `caf9695dbce414db52cf8bcf220d0ab4565445d2a32699049f93e7d85ad661d9`).

Toolchain used: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`), Node.js v22.19.0, Python 3.13.7, Android NDK 27.2.12479018 / Clang 18.0.3.

## Remaining scope

This evidence covers one Tiger settings route only. Other elements, character/text parameter paths, direction-setting branches, escape/cancel behavior, settings for other elements, editor append/mutation paths, and integrated gameplay behavior remain subject to the existing frozen E2-09 checklist. No implementation discrepancy was found in this selected route; this result does not resolve the remaining questions or close either acceptance case.
