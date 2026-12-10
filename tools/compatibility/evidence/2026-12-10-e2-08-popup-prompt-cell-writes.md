# E2-08 `PopupPromptString` cell restore differential

**Result:** the frozen `GAME.PAS:1070` `BoardDrawTile` callsite now has direct compiled-Pascal and production evidence for the controlled `PopupPromptString` route. With this last partial row verified, the finite E2-08-AC005 producer inventory is complete. E2-08-AC002 remains partial because its broader 80×25 cell-coordinate, attribute, draw, and text-window requirements are still open.

## Captured behavior

`POPCEL.PAS` invokes the original `PopupPromptString('New title for board:', Board.Name)` routine after creating a deterministic six-row region of empty, normal, red-text, and white-text tiles. The route captures the prompt/window writes as well as the routine's underlying-board restore. The complete trace contains 620 events; the last 306 events are the six-by-51 restored board cells produced by the frozen callsite at `GAME.PAS:1070`.

Two fresh Turbo Pascal 5.5/DOSBox-X sessions emitted byte-identical 7,696-byte raw captures (SHA-256 `B1D5BA59A37AFDF1C5FE17141DDA15E225999665E45C652AAF9D3FC241176E96`). The LF-normalized 7,695-byte output is pinned at [`POPCEL.OUT`](../../pascal-compat/oracle-outputs/POPCEL.OUT), SHA-256 `F85824447F94BE97C58969BE3CFB13F2625226CC0F09F603B4EBD5593FC22ED3`. The focused verifier now requires both raw-session repeatability and byte equality with this pinned normalized output.

Production initialized the same tile pattern and ran the actual `zoo_board_draw_tile` path from `run_popup_prompt_cell_capture_checks`. `compare-popup-prompt-cells.js` compares the 306 restoration events in source order and matched **306/306 events and 1,224/1,224 coordinate, attribute, and CP437 fields**. It compares the restored-cell segment only; this result does not claim full prompt-window coverage under AC002.

Together, the updated frozen inventory contains 264 cell-output source locations: 80 directly verified D/DP rows, 184 S-classified presentation-only rows, zero partial rows, and zero pending rows. The sound inventory contains 42/42 directly compared producer rows. This closes AC005's finite source-accounting requirement; it does not close E2-08 or award a new integrated-replay fixture or clean E2-11 suite credit.

## Reproduction

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -DebugPromptOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

The focused command compiles `POPCEL.PAS` against the untouched reconstructed Pascal units in a staging copy. The staging hook provides a one-shot deterministic prompt input and an output-only capture callback; it does not change `PopupPromptString` or `BoardDrawTile` semantics. The shared runtime compatibility suite then runs, and the production comparator calls the real `zoo_board_draw_tile` routine.

An initial standalone harness attempt timed out because its capture state and `IoTmpBuf` were not initialized. `TextWindowInit(5,3,50,18)` was already present; initialization of those missing harness values fixed the setup. The final two fresh Pascal runs, pinned oracle comparison, production differential, and runtime suite all passed. This was a probe-harness setup issue, not a Pascal/production mismatch.

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); NDK 27.2.12479018 / Clang 18.0.3 for the production WASM harness; Node v22.19.0; Python 3.13.7; PowerShell 7.6.9. Hardware sound and rendered UI pixels are not compared.
