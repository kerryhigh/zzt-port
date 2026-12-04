# E2-09: EditorEditBoardInfo integer-width wrap

**Result:** Direct compiled Pascal confirms that numeric board-info values wrap to their declared field widths. The shared engine now matches all six routes and all 18 compared state fields, including the maximum eight-digit `PROMPT_NUMERIC` value. This is supplemental D/DP/P/S evidence for E2-09-AC002; the frozen inventory remains 54 cases, AC002 remains partial, and no acceptance case or blocker closes.

## Direct Pascal routes

The probe enters the original nested `EditorEditBoardInfo` routine through `EditorLoop` and supplies each numeric string at the existing `SidebarPromptString` boundary:

| Field and input | Pascal result | Dirty flag |
|---|---:|---:|
| `MaxShots = 256` | `0` (low byte) | true |
| `MaxShots = -1` | `255` (low byte) | true |
| `TimeLimitSec = 32768` | `-32768` (signed low word) | false |
| `TimeLimitSec = -32769` | `32767` (signed low word) | false |
| `MaxShots = 99999999` | `255` (low byte) | true |
| `TimeLimitSec = 99999999`, starting with `MaxShots=37` | `-7937` (signed low word); `MaxShots` remains `37` | false |

The row-2 routes each require the correct prompt title and two input steps. The row-9 routes preserve the source's false dirty flag. All six title/step assertions passed (12/12 title and step checks). The direct compiled-Pascal probe injects values at the `SidebarPromptString` boundary and leaves `EditorEditBoardInfo` and `Val` compiled from the reconstructed source. In normal input, `GAME.PAS::SidebarPromptString` calls `PromptString` with width 8, and `PROMPT_NUMERIC` accepts digits only (`GAME.PAS:583-584,639`). Thus `99999999` is the longest reachable numeric input; the negative strings `-1` and `-32769` are injected test values and are not reachable through that ordinary keyboard route. The maximum-width positive routes are reachable. Two fresh Turbo Pascal 5.5 / DOSBox-X sessions produced byte-identical output.

Pinned `EDBOOR.OUT` is 85 raw DOS CRLF bytes, SHA-256 `65C43DCE0C1F5101D8140899836FA22B47B001306AB2CAAAA02263F94BF66EE1`. The original four routes end with `WriteLn`; the two added routes follow on the second line. The leading space on that second line is preserved from the compiled-Pascal `Write` output:

```text
0 0 1 2 0 255 0 1 2 0 255 -32768 0 2 0 255 32767 0 2 0
 255 0 1 2 0 37 -7937 0 2 0
```

## Production behavior and verification

`zoo_editor_update_board_info` now uses defined low-byte and signed-low-word conversions. The conversion avoids implementation-defined signed narrowing and does not rely on C undefined behavior. The focused Pascal/shared-engine comparator matched 18/18 fields across six routes; all 12 prompt-title/step checks passed; the post-pin runtime compatibility suite passed. The full Pascal/DOSBox-X runner exited 0 with 178 direct Pascal sessions, 89/89 configured direct differentials, all ten existing E2-10 fixtures (238 checkpoints, 824,821 state fields, 169 logical cycles), and zero unexplained comparable mismatches. The integrated fixture corpus was reused without expansion.

The verifier used deterministic menu and numeric-prompt input at existing staging boundaries and omitted only TextWindow open/close animation delays. The reconstructed Pascal mutation and operation order were not changed. `EDITOR.PAS` SHA-256 is `12907752E967BF49D64A3436ED8E6F9054AAA1C5C97A54D0D4B1D37F4D4C16D1`; `GAMEVARS.PAS` SHA-256 is `95F0F75261840F15297465E23A40F7C7DF592292C810A53A4FAA144AC318E1E0`; probe `EDBINFO.PAS` SHA-256 is `FEB07747A8D037A39B2461A28DF0A72F9B07F25B16547B1F0318FC6FC6134E57`.

The full run reused existing build and staging directories, so it is not E2-11 clean fresh-staging credit. Malformed strings and `Val` error-code behavior remain unverified; ordinary numeric keyboard entry only supplies digits, while the staged hook can inject other strings directly at `SidebarPromptString`. Other editor mutations, save/reload effects, and integrated editor/gameplay behavior remain open. This evidence adds no clean-suite or integrated-fixture credit and does not close AC002.
