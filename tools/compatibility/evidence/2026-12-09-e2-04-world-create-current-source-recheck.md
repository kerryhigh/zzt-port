# E2-03 / E2-04 WorldCreate current-source recheck

**Result:** all four selected `WorldCreate` captures and production comparisons passed on the current source tree. E2-03-AC001 and E2-04-AC001 remain partial.  
**Evidence:** D+DP+P+S.  
**Tested source:** local `15f69e53912431d4b8a6739e12ffeaa4d2b53a3d` (tree `8a04ad98824a84b5115ed55ee064912fb9d4d125`), matching published source checkpoint [`60a4701a0f52ce435afc1684168a98b400091c69`](https://github.com/kerryhigh/zzt-port/commit/60a4701a0f52ce435afc1684168a98b400091c69) (parent [`8f2f10e5a6a5f316714bbfd49ba013381b3bfdaa`](https://github.com/kerryhigh/zzt-port/commit/8f2f10e5a6a5f316714bbfd49ba013381b3bfdaa)).

## Probes and comparisons

The focused runner compiled four direct probes against the unchanged reconstructed Pascal source and ran each in two fresh DOSBox-X sessions. All eight capture sessions passed, and each pair repeated byte-for-byte. The production comparisons passed all four outputs:

| Probe | Captured result | Matched |
| --- | --- | ---: |
| `WCDIR.PAS` | Remembered aim reset and 54 editor-stat slots | 272/272 fields |
| `WCFORCE.PAS` | `ForceDarknessOff` true sentinel resets to false | 1/1 field |
| `WCMFLAGS.PAS` | Eleven false message flags reset to true | 11/11 fields |
| `WCSSTR.PAS` | World name and ten flag lengths clear while seeded string tails remain | 231/231 bytes/lengths |

Raw output details are recorded in the adjacent machine evidence JSON. The checked-in normalized Pascal outputs remain the oracle pins; the fresh captures matched those pins. There were 4/4 successful direct comparator invocations, 515/515 comparable values, and zero unexplained mismatches.

The focused command rebuilt the production runtime harness and ran the production runtime compatibility suite (exit 0). Its WorldCreate assertions exercise the real `zoo_world_create` path and cover stale player aim, editor defaults, `ForceDarknessOff`, all message flags, and Pascal string lengths/tails.

## Scope and limits

Source review maps Pascal `WorldCreate` through `InitEditorStatSettings`, `InitElementsGame`, `ResetMessageNotShownFlags`, and the short-string clear path to the shared LibZoo implementation. This verifies only these selected reset effects. Other `WorldCreate` state, lifecycle transitions, editor return paths, element callbacks, and integrated gameplay remain open. No new unique acceptance route or ID was added; the inventory remains frozen at 58 cases. This earns no E2-10 fixture credit, E2-11 clean-suite credit, or blocker closure.

The probes initialize `IoTmpBuf`, set `RandSeed=0`, generate the transition table, suppress only video output through `VideoWriteText`, and seed the fields each test is measuring before calling the original Pascal routine. No oracle gameplay semantics or expected output were edited. The result does not claim complete E2-03 or E2-04 compatibility.

## Reproduction record

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -WorldCreateEditorDefaultsOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:/DOSBox-X/dosbox-x.exe` — exit 0.
- Direct Pascal: Turbo Pascal 5.5, four probe compilations and eight fresh DOSBox-X capture runs; DOSBox-X 2022.09.0. Tool hashes: `TPC.EXE` `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; `dosbox-x.exe` `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Runtime compatibility suite: invoked by the focused runner, 1/1 pass, exit 0. Tools: Node v22.19.0, Python 3.13.7, PowerShell 7.6.9.
- Production capture: ignored build artifact `build/runtime-compatibility/world_reload.wasm`, 16,191 bytes, SHA-256 `7F96B038DCFF0F929B722FAC9A1055DD0E3C9831C9D582F28930AA15DF5C2101`.
- The run reused the existing verification staging directory. It is not the E2-11 clean-staging final gate and did not rerun the complete Pascal or integrated replay suite.
