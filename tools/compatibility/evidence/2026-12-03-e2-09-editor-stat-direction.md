# E2-09 editor Duplicator direction settings

## Result and scope

The original editor's Duplicator settings route was compared against the platform-independent LibZoo updater. Across two focused runner invocations, four fresh compiled-Pascal DOSBox-X sessions reproduced the same output; both Pascal-to-production comparisons matched all **10/10 unique captured fields**. The focused shared-production regression also passed.

This adds `S+D+DP+P` evidence to E2-09-AC002 and E2-09-AC004. It does not add an acceptance ID or change the frozen denominator. Both cases remain partial; this does not earn clean-suite, integrated-fixture, or blocker-closure credit.

The pinned 26-byte output is [`EDDIR.OUT`](../../pascal-compat/oracle-outputs/EDDIR.OUT), SHA-256 `49befe23b8980fa23f6c3b4e1399f848ae0510eab6c9a14d122ea6cac6ecb157`:

```text
45 6 77 -1 0 6 6 99 -1 0
```

The fields are stat P1/P2/P3/StepX/StepY, then Duplicator editor defaults P1/P2/P3/StepX/StepY. Each of two comparator runs matched this same ten-field row.

## Evidence classes and route

- **S — source-derived metadata:** reconstructed `ELEMENTS.PAS` defines the Duplicator parameters at lines 1720–1721 as `Duplication rate?;SF` and `Source direction?`. The production regression fixture supplies those two metadata values to the shared updater; this selected test does not independently verify the compiled library's full element-definition table.
- **D — direct compiled Pascal:** `EDDIR.PAS` enters the original `EditorLoop`, opens the original stat editor, sets P2 from 5 to 6, and changes the Duplicator direction from right to left. The original editor routines remain compiled from a clean staged reference copy. Instrumentation only supplies controlled board/stat setup, a deterministic `InputUpdate` tape (`Enter, Right, Enter, Left, Enter`), and output capture after `EditorEditStat` returns.
- **DP — direct Pascal/production comparison:** `compare-editor-stat-direction.js` compares the Pascal capture against `zoo_editor_update_stat` in shared `third_party/libzoo/src/libzoo/zoo_editor.c`. Two comparison invocations passed, each matching the same ten defined fields.
- **P — production regression:** `run_editor_update_stat_direction_checks` asserts the shared function's success result and every captured stat/default field, including preservation of unrelated P1/P3 defaults and the direction cache.

The first production harness attempt omitted the new test function from the explicit WebAssembly export list and failed before comparison. The export list was corrected; the standalone runtime suite and both subsequent focused runner invocations then passed. This was a harness wiring error, not a Pascal/production mismatch.

## Reproduction

From the repository root, with the external toolchain configured:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorStatDirectionOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The standalone runtime suite and both focused runner invocations exited `0`. Each focused invocation compiled the probe and ran it in two fresh DOSBox-X sessions; the second invocation also checked the pinned oracle hash.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`), Node.js v22.19.0, Python 3.13.7, Android NDK 27.2.12479018 / Clang 18.0.3.

## Remaining scope

This covers one Duplicator path only. Other element settings, `Param1Name` and text-edit routes, bullet-choice settings, `ParamBoardName` board selection/append, cancel/escape behavior, and integrated editor/gameplay behavior remain open under the existing checklist. No compatibility discrepancy was found on this route.
