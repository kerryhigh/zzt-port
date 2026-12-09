# E2-04 `ElementPlayerTick` Torch branch mapping

**Status:** supplemental evidence for two frozen E2-04 branch rows. E2-04 remains partial; this adds no acceptance ID, integrated fixture, clean-suite credit, or blocker closure.

## Current-source direct comparison

The focused Pascal probe invokes the original reconstructed `ElementPlayerTick` for nine existing `PLAYERBR` routes. The Turbo Pascal capture matched the shared production callback on **9/9 routes and 738/738 captured fields**. The focused command also ran the shared runtime compatibility suite, which exited 0. The 1,896-byte raw Pascal capture has SHA-256 `C7A94622EC84EBCA92914038B57B318DCDBCF6B8A37E1389814780D0C9DD5C66`; it matches the previously pinned `PLAYERBR.OUT` hash. This current-source run used one compiled-Pascal session, so it does not claim fresh-session repeatability.

The recorded route mapping uses the controlled setup and source nesting; `PLAYERBR` does not instrument local predicate results. It closes the inventory’s evidence gap for these paths:

- At `ELEMENTS.PAS:1410`, `torch-light-message` and `torch-light-hidden` enter with one Torch and take the `Torches > 0` route; `torch-empty-message` and `torch-empty-hidden` enter on a dark board with zero Torches and take its false route. The existing `DARKIN` integrated fixture supplies the available-Torch route on a dark board. `torch-already-active` skips the nested branch because `TorchTicks > 0`.
- At `ELEMENTS.PAS:1411`, the two lit-room routes take the false `IsDark` path; the existing integrated dark-room fixture supplies the true activation path. Zero-Torch and already-active routes do not reach this nested predicate.

The results are classified D/DP for the captured callback behavior and S for branch assignment. The existing integrated fixture remains separately classified I. No gameplay code or oracle semantics changed.

Command:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PlayerBranchesOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

| Artifact | Bytes | SHA-256 |
| --- | ---: | --- |
| `PLAYERBR.OUT` current capture | 1,896 | `C7A94622EC84EBCA92914038B57B318DCDBCF6B8A37E1389814780D0C9DD5C66` |
| production capture `oop_movement.wasm` | 292,013 | `A6E23682764AF58EFCE90142E9EA1652A871BD820D495A1332553042C21C8526` |
| `PLAYERBR.PAS` | 3,829 | `49FD4289BF963F696F33184D71741ACCF3B2D8B5895B297CAD079778E6F207F4` |
| `compare-player-branches.js` | 2,284 | `058C16F8AFAEE793F8212D9A457A5579776EAECD6340D1DFFB56383C35C6DE55` |
| `oop_movement.c` | — | `4AD3CAFC693996056DD02BDCBB6A9D48EB58517A2BB0DCBD127FF66BF1E9B430` |
| untouched `ELEMENTS.PAS` | 61,379 | `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71` |
| Turbo Pascal 5.5 `TPC.EXE` | — | `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909` |
| DOSBox-X 2022.09.0 executable | — | `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6` |

Toolchain also included Node v22.19.0 and Python 3.13.7. The production WebAssembly capture is generated and ignored; the evidence records its hash rather than distributing it.
