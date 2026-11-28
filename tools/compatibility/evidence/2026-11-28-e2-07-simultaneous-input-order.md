# E2-07-AC005: simultaneous keyboard input ordering

**Date:** 2026-11-28  
**Acceptance case:** E2-07-AC005; no acceptance IDs were added and the frozen inventory remains at 54 cases.  
**Evidence:** direct compiled Turbo Pascal (**D**), direct differential (**DP**), and input-path/source accounting (**S**).  
**Tested source:** local commit `05d15023eed608a0c4598fcb65456294ce821203`, tree `6d09ea2b408394d2ac273018a59aa2e7b2544bce`; published mirror `a0748d28fe9965b768a0b14fbc5c275112b75c5d`.  
**Reference source:** `INPUT.PAS` remains unmodified; its recorded SHA-256 is `7b36ff4a6c3f607db86bef210a7ed8a924b25fafa3acb13c5553702ce933bcea` in [`reference_source_hashes.sha256`](../reference_source_hashes.sha256).

## Reproduced mismatch and fix

The UI keyboard adapter queues every key byte and also updates movement action latches. Before the fix, `zoo_input_update` preferred the most recently held action over the first queued keyboard byte. A controlled pre-fix differential reproduced the first mismatch in `order-tap-down-up`, first update, `delta_y`: Pascal returned `1` (Down), while production returned `-1` (Up).

The shared engine now gives a queued keyboard byte priority over UI action latches. A queued non-direction byte therefore produces zero keyboard movement for that update, as Pascal does. When no key byte is queued, non-keyboard frontends continue to use the existing ordered action path. The original Pascal routine and its `Copy(InputKeyBuffer, Length(InputKeyBuffer) - 1, 1)` behavior were not changed.

## Direct Pascal/production matrix

`INPUTBUF.PAS` calls the original `InputUpdate` for five sequences, each over two consecutive updates:

| Case | Normalized events | Pascal result checked |
|---|---|---|
| Tap Down, then Up | Two key down/up pairs before the update | The first queued Down byte moves Down; Pascal retains its first byte for the next update |
| Tap Up, then Down | Two key down/up pairs | Up remains the first queued key across both updates |
| Hold Up, then Down | Both keydowns before the update | Up wins because it is the first queued key, despite Down being the latest held action |
| Hold Down, then Up | Both keydowns before the update | Down wins because it is the first queued key |
| Tap `P`, then hold Right | A non-direction byte followed by Right | `P` leaves movement at zero even while the Right action latch is set |

The production matrix injects those events through `zoo_ui_input_key`, not by writing internal queue state directly. Each of ten rows compares consumed key, residual queue count and byte, and X/Y movement: **50/50 fields matched**, with zero differences. The Pascal output also records `InputLastDeltaX/Y`; these values are not included in the 50-field differential because this input matrix is scoped to the engine's per-update normalized movement result. Source review found no Pascal gameplay consumer beyond the write/reset in `InputUpdate`.

## Clean verification

The fresh Pascal verifier run passed **161 direct compiled-Pascal sessions** (61 standard programs and 100 standalone sessions), **85/85** configured Pascal/production comparison invocations, and integrated fixtures **F01–F10** (238 checkpoints, 824,821 compared state fields, and 169 logical cycles). The input-buffer differential passed the existing 256 queue lengths and 512 transitions plus all five new two-update order cases. Unexplained comparable mismatches: **0**. Turbo Pascal 5.5 ran under DOSBox-X 2026.10.01; the reference files and physical timing hooks remained unchanged. Runtime compatibility passed, and the Android debug build succeeded for the configured native ABIs. No Android device test was performed.

Commands and outcomes:

- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'` — exit 0.
- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1` with `ANDROID_SDK_ROOT` set to the installed SDK — exit 0.
- `gradlew.bat --gradle-user-home build/gradle-home --no-daemon --offline :app:assembleDebug` — `BUILD SUCCESSFUL`; native arm64-v8a and x86_64 components built.

The direct Pascal outputs are regenerated under the ignored `build/pascal-compat-verification` directory and are not committed. Turbo Pascal and DOSBox-X are external verification dependencies and are not redistributed.
