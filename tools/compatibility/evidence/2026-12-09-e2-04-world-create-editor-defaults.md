# E2-03 / E2-04 WorldCreate editor defaults

**Result:** passed for the captured route; E2-03-AC001 and E2-04-AC001 remain partial.  
**Evidence:** D+DP+P+S.  
**Source revision:** local `991410298eae27ae309b51c555ef6193712cb635` (tree `c5860858e4567ee4dbb49fc9c76aba841e23b989`); published mirror [`ab47493179c3672ab986e0c87f8dbff3b5b5948f`](https://github.com/kerryhigh/zzt-port/commit/ab47493179c3672ab986e0c87f8dbff3b5b5948f).

## Probe and result

`tools/pascal-compat/WCDIR.PAS` calls the reconstructed Pascal `WorldCreate` directly. It seeds `PlayerDirX/Y` and every editor stat setting with non-default sentinels first. The original call resets both remembered direction fields to zero and initializes all 54 element slots. Across the 270 settings, the resulting defaults are `P1=4` except Object (`1`) and Bear (`8`), `P2=4`, `P3=0`, `StepX=0`, and `StepY=-1`.

Two fresh Turbo Pascal 5.5/DOSBox-X sessions produced byte-identical 599-byte output (SHA-256 `D08BF5C8618D3DFB8B235EB6DDF85825960DD37BC5272F0D60CEF0418F91AC13`). The checked-in text pin is `tools/pascal-compat/oracle-outputs/WCDIR.OUT`; the verifier normalizes CRLF/LF only, since DOS text output and Git checkout settings differ. One direct differential compared the pinned Pascal values with the production capture: **272/272 values matched**, with no unexplained mismatch.

The shared runtime suite passed with the same check enabled (exit 0). Its production-only self-check seeds stale aim, calls `zoo_world_create`, initializes the shared editor context, and validates the reset plus all settings. This independently protects the regression without adding a second Pascal differential count.

## Compatibility change and limits

The source review found that Pascal `WorldCreate` clears `PlayerDirX/Y` through `InitEditorStatSettings`, while the prior LibZoo `zoo_world_create` left stale aim intact. `zoo_world_create` now clears both fields at the corresponding world-creation point. LibZoo stores editor defaults in a separate shared context, so the production probe follows `zoo_world_create` with `zoo_editor_context_init`; it compares the final observable state and does not assert that both APIs execute at the same internal point in the call sequence.

The probe allocates `IoTmpBuf`, sets `RandSeed` to zero, builds the transition table, suppresses only video output through `VideoWriteText`, seeds sentinels, then calls the untouched Pascal routine. No gameplay implementation or expected output was patched. Source-derived review confirms the routine call and loop bounds; the compiled Pascal output is the behavioral oracle.

This covers the `InitEditorStatSettings` routine writes and the `for i := 0 to MAX_ELEMENT` inventory row through the `WorldCreate` call path. It covers only selected `WorldCreate` state effects: other world fields, lifecycle transitions, callback behavior, and integrated replay remain open. There is no E2-10 fixture credit, clean-suite credit, or acceptance-case closure. The acceptance inventory remains at 58 stable IDs.

## Reproduction record

- Focused command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -WorldCreateEditorDefaultsOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'` (exit 0).
- Direct Pascal sessions: 2/2 passed and repeated identically; `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0 SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Differential: 1/1 comparator invocation passed; `build/runtime-compatibility/world_reload.wasm`, 14,311 bytes, SHA-256 `2276E838524A828F2036BE02F581EFDC01CE38B79AF78A4D1A9AEF44D63618E7`.
- Runtime suite: 1/1 passed (exit 0). Toolchain: Android NDK 27.2.12479018 / Clang 18.0.3, Node v22.19.0, Python 3.13.7, PowerShell 7.6.9.
- Platform regression only, outside Engine 2.0 acceptance: offline Gradle 8.11.1 `:app:assembleDebug` succeeded for `arm64-v8a` and `x86_64`; APK 845,534 bytes, SHA-256 `02E69057217C18977D32797B17F0063E998A06B7DB9CF271F6AF0C9B0F6B1509`. No device execution is claimed.
