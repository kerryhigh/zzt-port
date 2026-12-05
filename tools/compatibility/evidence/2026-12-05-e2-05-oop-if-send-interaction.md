# E2-05 conditional `#IF` / `#SEND` interaction

**Evidence:** direct compiled Pascal (**D**), direct Pascal/production differential (**DP**), and production regression (**P**). Supplemental to frozen acceptance case E2-05-AC002; no acceptance ID or denominator changed.

## Result

The existing OOP `#SEND` probe now includes two compound routes through the original `OopExecute` routine. When `READY` is set, `#IF READY #SEND VILLAIN:GO` redirects the recipient's `DataPos` to `:GO`; the recipient executes `#CYCLE 9`, and the sender continues to its following `#CYCLE 5`. When `READY` is absent, the nested send is skipped, the recipient remains at its initial cursor and cycle, and the sender still reaches `#CYCLE 5`.

The direct Pascal/production comparator passed **13 output rows and 119 state fields**, including the two new 20-field true/false routes. Both fresh Turbo Pascal sessions produced identical 315-byte DOS-CRLF output with SHA-256 `1BA96928AD533F4379730FF3114D0450F31C539565F35C2CE3A1D708D5D9CE8C`. Both focused runs also passed the shared runtime compatibility suite. The unexplained-difference count is zero.

The captured rows are `R` (flag present) and `F` (flag absent). The true route ends with sender `(Cycle=5, DataPos=-1)`, recipient label start `DataPos=8`, then recipient `(Cycle=9, DataPos=-1)`. The false route ends with sender `(Cycle=5, DataPos=-1)` and recipient `(Cycle=4, DataPos=0)`.

## Oracle and production paths

- Direct probe: `tools/pascal-compat/OOPSEND.PAS::RunIfSendCase` calls unmodified `OOP.PAS::OopExecute`, `WorldSetFlag`, and `WorldClearFlag`. Only deterministic world/board/stat setup, a no-op `VideoWriteText`, and output capture are used. The reference gameplay source was not instrumented or changed.
- Source routines: `OOP.PAS::OopExecute` conditional dispatch at line 641 and `#SEND` at lines 729–732; `OOP.PAS::OopSend` at lines 487–515. The reference `OOP.PAS` hash remains `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50` per `tools/compatibility/reference_source_hashes.sha256`.
- Production comparison: `tools/runtime-compat/oop_label.c::run_oop_send_capture_checks` invokes the real shared `zoo_oop_execute` path. `tools/pascal-compat/compare-oop-send.js` checks direct output against both captured production state and fixed values derived from the compiled-Pascal output.

Reproduce with Borland Turbo Pascal 5.5 and DOSBox-X:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -OopSendCursorOnly `
  -PascalToolchain '<Turbo Pascal 5.5 directory>' `
  -DosboxExecutable '<DOSBox-X executable>'
```

The focused command exited 0 twice. Toolchain versions and binary hashes: Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909` (proprietary and not redistributed); DOSBox-X 2022.09.0 SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node.js `v22.19.0`.

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| Direct Pascal output `OOPSEND.OUT` | 315 | `1BA96928AD533F4379730FF3114D0450F31C539565F35C2CE3A1D708D5D9CE8C` |
| `tools/pascal-compat/OOPSEND.PAS` | 8,785 | `591C1F6FF39E1D8E4B9C93492951D51AB75D2875F246B2CBD1F3B1840341067D` |
| `tools/pascal-compat/compare-oop-send.js` | 4,089 | `BC6357B5D42119E1F5B0E6A86AB62C86F87C4E9D456B5E9DF2DC3B6CDEDA1071` |
| `tools/runtime-compat/oop_label.c` | 122,584 | `046D9EF4D39653A5DC541DA31659FAD93840349C1D96A75D2EB16C6A72B9BACF` |
| Production `oop_label.wasm` | 82,175 | `58F98EFE636D02389F1B1A2FA6DA948BE74EC7F216C3E7809344870DB71F3DFE` |

## Scope limits

This verifies the true and false nested `#IF`/cross-object `#SEND` path and its cursor/control-flow effects. It does not complete the per-command state matrix or the broader parser, lock, recursion, termination, malformed-input, RNG, sound, and interaction requirements. It earns no integrated E2-10 fixture credit or clean-suite credit; E2-05-AC002 and E2-05 remain partial.
