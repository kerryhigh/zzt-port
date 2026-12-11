# E2-08 modal label caller differential

**Classification:** supplemental D+DP evidence for E2-08-AC002. This is not an acceptance-case closure, an E2-10 fixture, or clean-suite evidence.

## Finding and implementation

The first deterministic replay ran the actual Pascal `TextWindowSelect` path beside LibZoo's actual classic text-window callback. It exposed a caller-level mismatch for an in-document `!label` row: production began closing and restoring the modal after OK, then reopened it for the jump, while Pascal resolves the label and redraws the still-open window. The diagnostic capture showed 10,742 production writes versus 5,748 Pascal writes for the mixed-case route and 42 production callback calls. Those pre-fix counts are retained here as a diagnostic only; they are not a passing result or a frozen expected output.

`zoo_window_classic_tick` now resolves a selected in-document label before entering close animation. If the label resolves, it redraws the text in the open window and remains in `WINDOW_STATE_TICK`. External-file rows (`!-...`) and hyperlink-as-select windows still follow their existing close/selection routes. No Pascal gameplay semantics or expected oracle output was changed.

## Routes and results

The compiled Pascal probe and production callback replay exercised four routes through the actual caller/state machine:

| Route | Input and expected caller behavior | Result |
| --- | --- | --- |
| Mixed-case target | `!mIxEd;Open section` resolves `:MiXeD;Target`; OK navigates while open, then Escape closes | Passed |
| Prefix target | `!prefix;Open section` resolves `:PrefixRoom;Prefix target`; Pascal prefix comparison and open-window redraw are preserved | Passed |
| Missing target | `!absent;Open section`; OK accepts and runs the modal close/restore path | Passed |
| Hyperlink-as-select | `!mIxEd;Open section`; OK stores `mIxEd` as the selected link and closes | Passed |

All 4/4 selector outcomes matched. The comparison matched 21,288/21,288 ordered cell writes (85,152/85,152 event fields) and all 16,000/16,000 final 80x25 character/attribute bytes. Each route restored its seeded display. The focused runner also completed the shared production runtime regression suite. It did not run the complete clean E2-11 gate.

## Oracle and production instrumentation

- The reference sources are the untouched reconstructed `TXTWIND.PAS` and `VIDEO.PAS`, identified by SHA-256 below. All hooks were applied only to ignored verification staging copies.
- In the staging copy, `VIDEO.PAS` uses a deterministic virtual 80x25 byte framebuffer and captures ordered `VideoWriteText` events. `TXTWIND.PAS` supplies the controlled Enter/Escape sequence after the original `InputUpdate`; label lookup, selector logic, drawing, and close logic remain the Pascal source's own code.
- The production harness calls `zoo_window_classic_tick`, `zoo_input_action_pressed`, the production classic label lookup/drawing/close routines, and the real store/restore routines. Its normalized action tape is deterministic, and the display starts from a seeded byte pattern. The link-only `zoo_io_result` stub is unreachable in these four routes: no I/O driver or external-file row is present.
- Only staging copies suppress wall-clock `Delay` calls so the animation completes deterministically. No reference gameplay branch or expected output was edited.

## Reproduction

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TextWindowModalOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

Exit code: **0**. This invocation compiled and ran the direct Turbo Pascal 5.5 probe, ran the shared runtime suite, and ran the D/DP comparator. Relevant toolchain versions: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node v22.19.0; PowerShell 7.6.9; Android NDK 27.2.12479018 / Clang 18.0.3.

## Preserved artifacts and source hashes

| Artifact | Bytes | SHA-256 |
| --- | ---: | --- |
| `2026-12-10-e2-08-modal-label-caller.out` | 78 | `4A7989197CD334F170AA004DB25B137AC61230F98CAA2B284491E65170DCC9E3` |
| `2026-12-10-e2-08-modal-label-caller-events.out` | 429,720 | `1A49E0414FFD5D273BDBCA6F5B8DC69DD443B6A590BACEFCD9756B895AC77CBE` |
| `2026-12-10-e2-08-modal-label-caller-screens.out` | 58,440 | `6A6121FC8274C9C7BC7DA689A199FC3AAAD843755DAA80DA0287EA1B324127D7` |
| `window_close.wasm` (generated, ignored) | 19,842 | `D88BBD13AFD81EBD4A1AC604539D88BB3829132DC5CE4B50A1D181B86FCF5B9B` |

| Source | SHA-256 |
| --- | --- |
| Clean reference `TXTWIND.PAS` | `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A` |
| Clean reference `VIDEO.PAS` | `79BECDF46717AF20002048C916A4F6274027F8FF6825DFEBB0F012E778E601CC` |
| Production `zoo_window_classic.c` | `24368CEA4CEF2D95A6E105208E054CE22C660CDC6469D579E43C23E846A2BA63` |
| Pascal probe `WNMODAL.PAS` | `9F2B2C4BC7B04F2DF45F6225A9E3567BCB8B4D7A8484531FEBBD29FDEAB4BAEE` |
| Comparator `compare-window-modal.js` | `50C2743F490337E530BA9515D8DBAE94280DFE3F39FDCAABDE8C6549B39486D1` |
| Production capture harness `window_close.c` | `B2D458BA4CA3E2C65F1FDFA6C563DF945EACF61D0E5C3FE2557B0D33E060945A` |
| Pascal runner `verify.ps1` | `D17FFB645A7BE723CAEE5C5840A22A25DD9F2B28578F60EAC8CD3F316B462825` |
| Runtime runner `verify.ps1` | `13034F038CE0E270B25FFDC733E594FDA7C6D9BAC75DA55D31963440B711D3F8` |

## Limits and credit

The selector, animation, and display restoration paths above are now exercised together for these four routes. Other modal caller policies, gameplay-wide engine cell output, and a complete normalized cell/event matrix remain open under E2-08-AC002. The acceptance inventory stays at revision `engine-2.0-initial-freeze-correction-24` with 58 cases; this replay adds no acceptance case, no E2-10 fixture, no clean-suite credit, and no blocker-closure credit. E2-08-AC002 remains partial.

The production fix is published in [`32bff7f920ad2ab19b40bb8f15c5b799df3cd822`](https://github.com/kerryhigh/zzt-port/commit/32bff7f920ad2ab19b40bb8f15c5b799df3cd822). The published tree (`4983016bece9295a4c3aa71b1606c561fa19ce74`) equals the local code-checkpoint tree. Its remote parent `4b3ce1c7b164df280b410fca51b00ad6c14366b7` corresponds to local parent `d7489671200f940a250c98e3eb6131376367c860`; the `main` branch readback was verified after publication.
