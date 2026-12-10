# E2-04 `ElementPlayerTick` debug-prompt dispatch

**Result:** supplemental direct compiled-Pascal and production differential for the `?` case in `ElementPlayerTick`. The shared engine now suspends the player tick for a frontend prompt, applies the supplied command through the existing `GameDebugPrompt` semantics, consumes the key, and resumes the original timer continuation. E2-04-AC001 remains partial.

## Probe and comparison

`PLAYERQ.PAS` sets a controlled world/player state, sets `InputKeyPressed := '?'`, injects `HEALTH` at the `PromptString` boundary in a staged copy of `GAME.PAS`, and invokes `ElementDefs[E_PLAYER].TickProc(0)`. The Pascal capture records health, inventory, timer/time fields, debug/dark/save state, player coordinates, consumed input key, and the sound queue state.

The production harness calls the actual `zoo_element_defs[ZOO_E_PLAYER].tick_func`, requires the new `ZOO_GAME_ACTION_DEBUG_PROMPT` handoff and saved call-stack continuation, resolves `HEALTH` with `zoo_game_resolve_debug_prompt`, and calls `zoo_tick` to resume the original player-tick continuation. A deterministic eight-node allocator supplies the actual LibZoo call-stack implementation in the WASM test module; it changes no gameplay code.

- Direct Pascal sessions: **2/2 passed**, raw output repeated byte-identically.
- Raw DOS capture: **75 bytes**, SHA-256 `3BFF560C60FB95BD15317C69CE741265F037EBE695ED03E582096D9F22F35F4B`.
- Checked-in LF-normalized oracle: **74 bytes**, SHA-256 `5942CED8D72FF3EC696BF1C09916CD0D2DAED69D7A21A9F7578A9E340ACBB0CF`.
- Direct Pascal/production comparisons: **1/1 passed; 24/24 fields matched**.
- Production-only handoff checks: action raised; pending continuation retained; resolution clears the action and key; `zoo_tick` resumes and empties the continuation stack.
- Focused runtime compatibility suite: **1/1 passed**, exit code 0.

The result row is `question-health 150 11 9 2 1 3 123 45 0 0 0 0 0 30 12 0 10 0 0 1 2 1 39 4`. It reflects the original command effect (`HEALTH` adds 50), the timer decrements after the prompt returns, and the two-byte sound request.

## Toolchain and reproducibility

The verified command was `tools/pascal-compat/verify.ps1 -DebugPromptOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable <DOSBox-X executable>`. Tool versions: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2026.10.01 (executable SHA-256 `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`); Android NDK 27.2.12479018 / Clang 18.0.3 for the `wasm32-unknown-unknown` production harness; Node v22.19.0; Python 3.13.7; Windows PowerShell 5.1.

The shared engine also compiled in both existing frontends after this API change: `windows/build.ps1 -BuildDirectory build/windows-e2-04-playerq` passed the x64 Release build and **3/3 CTests**; `gradlew --offline assembleDebug` passed with Gradle 8.11.1. The Android APK was 1,124,510 bytes (SHA-256 `EC51A060AAD559AA07180EAAC5CF137C42AAD3A1EEF14ADAB7727DA2F1D33F3F`), and the Windows executable was 147,456 bytes (SHA-256 `AD9B029B7A2CCC4656C5BF97D52BD0F9D4B12DD9E70B5EB9C1DD006E8E938B7F`). No Android device/emulator smoke was run; these are build checks, not gameplay compatibility evidence.

The direct Pascal intervention is limited to deterministic `PromptString` input: the staged hook returns `HEALTH` once at the beginning of `PromptString`, leaving the reconstructed `GameDebugPrompt` body, command handling, `ElementPlayerTick` case, timer logic, and sound logic unchanged. The prompt editing/drawing path is intentionally not part of this state comparison.

The Pascal source hash is `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS` SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`. Production sources are recorded by the corresponding checked-in source revision and file hashes in the supplemental verification record.

## Harness correction and limits

The first production harness attempt left `zoo_call_push` unresolved, so the WASM test import returned null and the engine correctly reported continuation allocation failure before dispatch. This was a harness wiring failure, not a Pascal/production behavior mismatch. The final harness links `zoo_callstack.c` and a controlled allocator, then the full focused verifier passes.

This verifies `?` dispatch and post-prompt engine continuation only. It does not verify prompt characters, keyboard editing, Escape/backspace behavior, sidebar cell writes, physical sound output, `H/F` actions, or key-slot interactions. No acceptance case or E2-10 fixture was added; this evidence does not close E2-04-AC001 or grant clean-suite credit.
