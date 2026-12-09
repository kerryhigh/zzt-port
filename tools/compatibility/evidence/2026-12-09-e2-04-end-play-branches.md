# E2-04 `GamePromptEndPlay` branch routes

**Status:** the existing frozen branch rows `E2-04-BR-ELEMENTS-1304` and `E2-04-BR-ELEMENTS-1309` now map to a current direct-Pascal/production decision comparison. E2-04-AC001 remains partial.

## Result

The focused `GamePromptEndPlayOnly` run compiled the reconstructed Pascal engine with Turbo Pascal 5.5 and executed `ABORTIN.PAS`. The production runtime suite exited 0, and `compare-player-abort.js` compared the direct Pascal rows with the current shared engine's `run_integrated_end_play_checks` capture. All **7/7 cases** and **35/35 captured fields** matched with no unexplained differences.

| Frozen branch row | Source-derived outcome mapping | Evidence |
|---|---|---|
| `E2-04-BR-ELEMENTS-1304`, `Health <= 0` | False in cases 1–6 (health 37); true in case 7 (health 0), which takes the no-prompt exit route. | D/DP values from the seven-row capture; S maps the controlled health values to the original source condition. |
| `E2-04-BR-ELEMENTS-1309`, `InputKeyPressed = #27` | Escape input in cases 3 and 6; Y/N input in cases 1, 2, 4, and 5. | D/DP captures the complete decision result; S maps the fixed input tape through the unmodified Pascal prompt flow. The output records `InputKeyPressed` after `GamePromptEndPlay` consumes it, so it does not independently record the pre-condition byte. No predicate instrumentation was added. |

The probe uses the existing `InputProbeSetReadKeys` hook at the input boundary and sets health/pause setup values for each case. Original `GamePromptEndPlay` and `SidebarPromptYesNo` semantics are unchanged. No reference gameplay source was patched. This decision probe does not verify prompt rendering or audio. It adds no acceptance ID, clean-suite credit, or integrated replay fixture.

## Reproduction

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -GamePromptEndPlayOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable <configured-DOSBox-X-executable>
```

The focused mode recompiles the Pascal engine, runs the original `ABORTIN.PAS`, rebuilds the production runtime suite, and calls `compare-player-abort.js` with `integrated_gameplay.wasm`. Toolchain: Turbo Pascal 5.5; DOSBox-X file version 2022.09.0; Node v22.19.0. Proprietary compiler/emulator binaries remain external.

## Pinned artifacts

- Direct Pascal output: [`ABORT.OUT`](../../pascal-compat/oracle-outputs/ABORT.OUT), 83 bytes, SHA-256 `b81bbc6d066e636bf3eec8a236376cf2f7bf51c8af94314716899b37a00e9511`; Git blob `8ae2771c0da7ddc1c561e86320a82288ea132471`. Its seven DOS CRLF rows are retained byte-for-byte.
- Reconstructed `ELEMENTS.PAS` SHA-256: `9850c7c2f3b8bfa16b2d4842bb85b1fe5100630c3c7d3c73c5007ebc095c4f71`.
- Probe `ABORTIN.PAS` SHA-256: `7f6f8f59e880eca61589736947a2307042df30617c02387c866c312705f42ddd`.
- Production `zoo_game.c` SHA-256: `7b72235ba2f1e87c793fc5a307827ec29d85ad48f4a89939a7bd46c781798cf9`.
- Comparator `compare-player-abort.js` SHA-256: `4097200aaddbe848f24743b01d51ab9f39ee74e54e7317ad29bdca01b1fc66ba`.
- Production capture `integrated_gameplay.wasm`: 173,903 bytes, SHA-256 `89390b0046dbca25d65a880595784f7bc288199af1521fe601861a342c3c7f6e`.
- Tested engine source revision: `ab73351a03438040f6ccc7ce1bd1230d95afb057`, tree `23b6c43d9e080837556d3d078c2bda6f919e97dc`.

These are two source-branch mappings within the existing 58-case inventory. E2-04-AC001 and Engine 2.0 remain open.
