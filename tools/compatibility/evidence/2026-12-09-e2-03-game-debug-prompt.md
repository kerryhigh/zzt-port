# E2-03 `GameDebugPrompt` command-state differential

**Result:** the selected command-state paths pass direct compiled-Pascal/production comparison. `E2-03-AC001` remains partial.

## Verification

- Turbo Pascal 5.5 compiled the probe against the reconstructed source. Two fresh DOSBox-X sessions produced byte-identical 8,487-byte captures (raw SHA-256 `4831FDDCC7806725133726AE5188091E49BC14594BF4BADD1F395BF22DA12F9A`).
- The repository pin [`DEBUGPR.OUT`](../../pascal-compat/oracle-outputs/DEBUGPR.OUT) stores the same rows with LF endings: 8,471 bytes, SHA-256 `E0B199F39BD303ED05F9037B68E0414CD108E7F75A437C8CD468DD79013C00E3`. The focused verifier requires this file and checks both its fixed hash and the normalized fresh capture.
- The direct differential compared 16 controlled commands and 4,000 state fields. Every case and field matched the compiled Pascal output. The production WASM capture was 21,813 bytes (SHA-256 `F26BF2FD7169FA2B0D89998F914389F8A471AB53E5E1EA5C3A3540A56EDA51DE`).
- The runtime compatibility suite passed with exit code 0. This earns no E2-10 integrated replay or clean-suite credit.

Command:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -DebugPromptOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3 for the production WASM capture; Node v22.19.0; Python 3.13.7. The Pascal verifier was invoked with Windows PowerShell 5.1.

The comparison exercises `GameDebugPrompt` against the shared `zoo_game_debug_command`, flag mutation helpers, and sound queue. Captures include health, ammo, gems, torches and timers, seven keys, ten Pascal flag strings including their lengths and bytes, debug/dark state, player stat coordinates, four adjacent tile element/color pairs, and sound queue state.

## Frozen branch rows mapped

All IDs below already exist in the frozen source inventory. No acceptance IDs were added.

| Existing source row | Direct route coverage |
| --- | --- |
| `E2-03-BR-GAME-1365` | All 16 inputs traverse byte upcasing; lowercase `health` follows the `HEALTH` route. |
| `E2-03-BR-GAME-1369` | Prefix present and absent, including both signs and unprefixed commands. |
| `E2-03-BR-GAME-1370` | Negative-prefix and positive-prefix routes. |
| `E2-03-BR-GAME-1374` | `WorldSetFlag` and `WorldClearFlag`; flag list includes duplicate and middle-entry cases. |
| `E2-03-BR-GAME-1382` | `HEALTH`, lowercase `health`, and `+HEALTH` after original normalization. |
| `E2-03-BR-GAME-1384` | `AMMO`. |
| `E2-03-BR-GAME-1386` / `E2-03-BR-GAME-1387` | `KEYS`; all seven key values are captured. |
| `E2-03-BR-GAME-1388` | `TORCHES`. |
| `E2-03-BR-GAME-1390` | `TIME`. |
| `E2-03-BR-GAME-1392` | `GEMS`. |
| `E2-03-BR-GAME-1394` | `DARK` and `-DARK`, comparing both resulting toggle states. |
| `E2-03-BR-GAME-1397` / `E2-03-BR-GAME-1398` | `ZAP`; all four neighbor positions and resulting tile values are captured. |
| Remaining command-chain false paths | Unknown command, flag-only prefixes, and the other command cases preserve their observed state while queuing the same completion sound. |

## Instrumentation and limits

The clean reconstructed Pascal source remains untouched. In the staged copy only, `verify.ps1` adds a setter and a single-use hook that returns one prepared `TString50` from `PromptString` before its ordinary keyboard read. The probe still calls the original `GameDebugPrompt` body and its command, flag, ZAP, sound-queue, and sidebar-update logic. `VideoWriteText` is set to a no-op to suppress screen output; visual cells are not captured by this test. The production WASM harness supplies test-only libc shims to link the real shared game/flag/sound code; its `memmove` shim compares `uintptr_t` address representations and handles overlap without relational pointer comparisons.

This does not verify `PromptString` editing/cancel behavior, keyboard `?` dispatch into the routine, sidebar cell output, or physical sound. Those routes remain open. The 14 rows are mapped as focused D/DP source evidence, while the entire E2-03 world/game lifecycle acceptance case remains partial. No blocker, acceptance case, integrated fixture, or clean-suite gate was closed.

Source revision `3abcc6d45e143d13570cdc956e290ef48d7e74aa` (tree `499be63b70f739ca89ef9030c68ac374c95ba446`); reconstructed `GAME.PAS` SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; production `zoo_game.c` SHA-256 `7B72235BA2F1E87C793FC5A307827EC29D85AD48F4A89939A7BD46C781798CF9`. The machine-readable run record is [`supplemental_verification_records.json`](../supplemental_verification_records.json), and branch mappings are attached to their existing rows in [`acceptance_inventory.json`](../acceptance_inventory.json).
