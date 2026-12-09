# E2-04 `InitElementDefs` loop differential

**Status:** the existing frozen source-branch row `E2-04-BR-ELEMENTS-1522` now has direct compiled-Pascal and direct production-table evidence. E2-04-AC001 remains partial.

## Result

The focused `ElementDefinitionsOnly` run compiled the reconstructed Pascal engine with Turbo Pascal 5.5, then executed `ELDEFPRB.PAS`. The probe calls `WorldCreate`, which invokes the original `InitElementDefs`, and emits every initialized element row. The production comparator matched IDs 0 through 53 in order, covering all 54 inclusive loop iterations and the loop exit. It compared **1,134/1,134** scalar and string fields across the rows.

The comparator deliberately waives one known platform-adapter difference: element 4 (Player) has a draw callback in LibZoo, while Pascal changes `ElementDefs[4].Character` in place. No other differences were found. This direct metadata-table comparison does not exercise gameplay callback behavior, close E2-04-AC001, earn clean-suite credit, or add an integrated replay fixture.

## Reproduction

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -ElementDefinitionsOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable <configured-DOSBox-X-executable>
```

The focused mode invokes the unmodified `TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS`, compiles `ELDEFPRB.PAS` with `/B /EBIN /UBIN /ISRC /USRC`, runs `BIN\ELDEFPRB.EXE`, then invokes `compare-element-defs.js` against `zoo_element_defs.inc`. The only Pascal intervention is assigning `VideoWriteText` to the probe's no-op capture routine; the original `WorldCreate` and element initialization semantics are unchanged. `New(IoTmpBuf)` is ordinary probe setup. The probe does not require an RNG, clock, or hardware sound substitution.

Toolchain: Turbo Pascal 5.5; DOSBox-X file version 2022.09.0; Node v22.19.0. Compiler and emulator binaries remain external and are not redistributed.

## Pinned artifacts

- Direct Pascal output: [`ELDEFPRB.OUT`](../../pascal-compat/oracle-outputs/ELDEFPRB.OUT), 3,947 bytes, SHA-256 `f3fecd8e2c746c4df5360f54c5d5adf7abd927716fbf834bdea35be98d5f5f4`; Git blob `5cbdc7c249ddd977bf214d0a611a522169a7ee87`. The output retains its 54 DOS CRLF line endings.
- Reconstructed `ELEMENTS.PAS` SHA-256: `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Probe `ELDEFPRB.PAS` SHA-256: `739a33fe4c03ae59f60b4ba029317303949885dcde3648f32fb4a3187f1726e7`.
- Production `zoo_element_defs.inc` SHA-256: `d953f9fcb5a335a87cc83cdec0e096da2624b33447019372be6e7de568e88acc`.
- Tested engine source revision: `8253fc6a4d78d0a62374176731054e9df6775dc5`, tree `4aca2d364df13027f149cb28ab6c05776ec56bbd`.

The frozen inventory remains at 58 top-level acceptance cases. This evidence classifies one existing source-branch row; it adds no acceptance requirement or blocker-closure credit.
