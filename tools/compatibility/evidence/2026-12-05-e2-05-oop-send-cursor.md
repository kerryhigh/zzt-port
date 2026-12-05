# E2-05 AC002: OOP send and implicit-label dispatch

**Status:** supplemental evidence; AC002 remains partial.  
**Evidence classes:** direct compiled Pascal (D), direct differential (DP), production runtime regressions (P).

The existing `OOPSEND.PAS` probe compares six behavior routes:

1. Positive self-send enters a locked object's own label.
2. Negative event-send respects that same lock.
3. Duplicate named targets skip a locked object and reach the later open object.
4. Parsed self `#SEND` redirects the actual by-reference `DataPos` cursor.
5. Parsed cross-object `#SEND` leaves the sender running and executes the recipient label.
6. An unknown `#HELLO` command implicitly sends to the same object's `:HELLO` label, then executes `#CYCLE 17` and `#END`.

The compiled-Pascal output records 32 final route-state values plus four pre-state values for the sixth route. Four independent focused invocations passed all six routes and all 36 captured values, with zero differential mismatches. Each invocation also ran the shared runtime compatibility suite and exited 0. Three preserved direct-Pascal captures repeated byte-for-byte: 106 bytes, SHA-256 `820F7127C0EABA671987D047AD488F68850C7055AEF1E5D1C3D47B9B7F5EEF7A`.

```text
S 1 7 17 1
E 0 0 17 1
X 0 0 1 8 0
D 17 -1 43 1
Q 5 -1 34 0 0 1 8 -1 9 30 0
B 0 0 29 0
I 17 -1 29 0
```

The exact direct-Pascal bytes are preserved in [`2026-12-05-e2-05-oop-send-cursor.out`](2026-12-05-e2-05-oop-send-cursor.out). The `B` row captures the initial implicit-dispatch state; `I` captures the state after the fallback label, cycle command, and end command. The production capture calls the same `zoo_oop_execute` and `zoo_oop_send` entry points used by the shared engine.

The first draft used plain text `GO` instead of an unknown `#` command. Pascal treated that as text output, entered `TextWindowSelect` at `OOP.PAS:843`, and called `InputUpdate`; this fixture supplied no deterministic input tape. That run is excluded, and its apparent state difference is not compatibility evidence. The corrected `#HELLO` fixture reached the intended fallback branch; all four counted Pascal/production runs passed.

Reference gameplay source was not modified. `third_party/reconstruction-of-zzt/SRC/OOP.PAS` remains SHA-256 `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`. The production engine source was not modified. Harness artifact sizes and hashes below are for the Windows working-copy bytes used by the successful runs; Git may normalize line endings in committed blobs.

| File | Bytes | SHA-256 |
|---|---:|---|
| `tools/pascal-compat/OOPSEND.PAS` | 4,131 | `5E5B98CCDDF93BB2A65147EA63D5BCB0BF23ED91F87FD007CBABE8CA74AFD1BF` |
| `tools/runtime-compat/oop_label.c` | 111,275 | `DEEFBA6456E4D5B373D3652D7FA29C94327DAD91098478766F336D8951153CE5` |
| `tools/pascal-compat/compare-oop-send.js` | 3,192 | `42587A429AF7D02FAF59416319659E4D2AE2F40F58FC235AC5C3D658A61E41C6` |
| `tools/pascal-compat/verify.ps1` | 554,853 | `E14672A6F4DA3D7D30019EBED436906EA0C8FC0CAB9C8640175CFD0837327B37` |
| `build/runtime-compatibility/oop_label.wasm` | 77,494 | `073FAE3DCAF7EB117E68679D290C96976D35C0D08F0172B94233E5BBFBD1996A` |

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`, proprietary and not redistributed); DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node.js v22.19.0; Python 3.13.7.

Reproduce with:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopSendCursorOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

This supplements existing E2-05-AC002 evidence only. It adds no acceptance ID, closes no acceptance case or release blocker, earns no E2-10 fixture or clean-suite credit, and does not cover the full parser/state matrix, cross-object implicit-label layouts, or compound lock/recursion/termination interactions. E2-05 remains open.

### Published checkpoint provenance

The tested files and evidence are committed locally as `4342a35b1bb95c035ae0a7971a9cab4e120560c8` (tree `c0c3298eb5cff9d8c29aed74b7b01d1dbe3dd14a`, parent `6b684751f922d6550a0be3c3fb9412491f5f1b33`). The connected GitHub integration published the matching tree to [`kerryhigh/zzt-port`](https://github.com/kerryhigh/zzt-port) as [commit `4da18758b185d37b6947b0a675c232b08c02db0f`](https://github.com/kerryhigh/zzt-port/commit/4da18758b185d37b6947b0a675c232b08c02db0f), parented by `adde137c517ea68fcb282e614865ce943a6c4d93` (the published mapping of the local parent tree). The branch update and exact tree were verified through the integration. The raw `.out` file was fetched back through the integration with Git blob SHA-1 `5cf9763d4fb1afd238a560b0e9366b318971201f`.
