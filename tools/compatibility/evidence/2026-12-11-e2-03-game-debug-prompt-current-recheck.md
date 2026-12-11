# E2-03 current-source recheck: `GameDebugPrompt`

**Date:** 2026-12-11  
**Evidence class:** D + DP + P + S  
**Acceptance status:** `E2-03-AC001` remains partial; no acceptance case or blocker was closed.

## Result

The focused `DebugPromptOnly` verifier passed on the current engine tree. The original compiled-Pascal `GameDebugPrompt` command route matched **16/16** controlled commands and **4,000/4,000** captured state fields. Two fresh Turbo Pascal 5.5/DOSBox-X sessions produced byte-identical raw captures (8,487 bytes, SHA-256 `4831fddcc7806725133726ae5188091e49bc14594bf4badd1f395bf22da12f9a`). After CRLF-to-LF normalization, the output matches the pinned `DEBUGPR.OUT` (8,471 bytes, SHA-256 `e0b199f39bd303ed05f9037b68e0414cd108e7f75a437c8cd468dd79013c00e3`).

The focused invocation also ran three collateral comparators: the ZAP cell route matched 8/8 ordered writes (32/32 cell fields), `PopupPromptString` restoration matched 306/306 writes (1,224/1,224 fields), and the player `?` debug-action route matched 24/24 state fields. Across all four probe programs, the invocation used eight fresh Pascal sessions and four direct Pascal/production comparator runs; the additional routes are kept separate from the routine-specific 16/4,000 denominator. The shared runtime compatibility suite passed once (exit 0). These focused checks earn no E2-10 integrated fixture or E2-11 clean-suite credit.

Command:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -DebugPromptOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

## Source map

The frozen `GAME.PAS::GameDebugPrompt` routine at lines 1354 onward maps its command-state work to the shared `zoo_game_debug_command`, `zoo_flag_set`/`zoo_flag_clear`, and `zoo_sound_queue` functions. The current `zoo_game_debug_command` function-body SHA-256 is `edbcfcb3a0f67ccc4853e2e093fbfce8c298c1678ad01875c87cc28faffb8842`, unchanged from the already tested production function body. This establishes source-to-engine mapping for the captured command paths, not the entire front-end interaction.

Reconstructed `GAME.PAS` SHA-256: `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`. Current `zoo_game.c` SHA-256: `5aca5421c6c3c703403aa8a2b37da5bfe5bd96493335d5a2168998859775b848`. The tested production source revision was `41244d7c0866f525361835bc7b4ba18b7d0a0159`, tree `4e2f7a7bc267262c99b0f656fe88f6a9901e41b8`.

## Oracle interventions and remaining routes

The clean reconstructed Pascal source was not edited. In the verifier staging copy, the probe supplies one prepared `TString50` through a deterministic `PromptString` hook before the normal keyboard read. It still executes the original `GameDebugPrompt` body and command helpers. `VideoWriteText` is made a no-op to suppress screen output; visible cells are not captured by this test. The production harness uses the actual shared command/flag/sound functions and a test-only compatibility `memmove` shim.

Still unverified here: `PromptString` editing, cancellation and backspace behavior; keyboard `?` dispatch; visible sidebar writes; physical sound; and the broader E2-03 world/game lifecycle acceptance matrix. The machine-readable record and frozen routine row link the exact probes, oracle outputs, hashes, counts, and limitations.
## Published checkpoint

This evidence, inventory, and generated progress report were published to [`kerryhigh/zzt-port`](https://github.com/kerryhigh/zzt-port) on `main` in commit [`172f9dbc7b9a9f46d0c8b952a6a394ea60662c9a`](https://github.com/kerryhigh/zzt-port/commit/172f9dbc7b9a9f46d0c8b952a6a394ea60662c9a) (tree `3c21cf489f4846df41533422597eaed578dce15e`). The connected GitHub integration confirmed the branch ref, commit parent `192ed9d9f95bc2bdc84c24bbed43c61141e4b055`, and remote file blob hashes.
