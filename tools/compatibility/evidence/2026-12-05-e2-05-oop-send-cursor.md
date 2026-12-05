# E2-05 AC002: OOP send and implicit-label dispatch

**Status:** supplemental evidence; AC002 remains partial.  
**Evidence classes:** direct compiled Pascal (D), direct differential (DP), production runtime regressions (P).

The existing `OOPSEND.PAS` probe compares seven behavior routes:

1. Positive self-send enters a locked object's own label.
2. Negative event-send respects that same lock.
3. Duplicate named targets skip a locked object and reach the later open object.
4. Parsed self `#SEND` redirects the actual by-reference `DataPos` cursor.
5. Parsed cross-object `#SEND` leaves the sender running and executes the recipient label.
6. An unknown `#HELLO` command implicitly sends to the same object's `:HELLO` label, then executes `#CYCLE 17` and `#END`.
7. An unknown `#VILLAIN:HELLO` token searches duplicate named objects, skips a locked target, assigns byte position 8 to the later unlocked target, suppresses the unknown-command error because the token contains `:`, and continues the sender through `#CYCLE 5` and `#END`; executing the target reaches cycle 9.

The compiled-Pascal output records 43 final-state values plus 12 initial-state values for the same-object and cross-object routes. Four independent focused invocations passed all seven routes and all 55 captured values, with zero differential mismatches. Each invocation also ran the shared runtime compatibility suite and exited 0. The four direct-Pascal captures repeated byte-for-byte: 155 bytes, SHA-256 `6ECAA80A7BC2CBD4135E9AB67A297F1B00B3B6E63CB3015A5C5A0E075ED95910`.

```text
S 1 7 17 1
E 0 0 17 1
X 0 0 1 8 0
D 17 -1 43 1
Q 5 -1 34 0 0 1 8 -1 9 30 0
B 0 0 29 0
I 17 -1 29 0
C 0 0 29 0 0 1 0 0
J 5 -1 29 0 0 1 8 -1 9 30 0
```

The exact direct-Pascal bytes are preserved in [`2026-12-05-e2-05-oop-send-cursor.out`](2026-12-05-e2-05-oop-send-cursor.out). The `B` and `C` rows capture initial state for the same-object and cross-object routes; `I` and `J` capture final state after fallback dispatch and target execution. The production capture calls the same `zoo_oop_execute` and `zoo_oop_send` entry points used by the shared engine.

The first draft used plain text `GO` instead of an unknown `#` command. Pascal treated that as text output, entered `TextWindowSelect` at `OOP.PAS:843`, and called `InputUpdate`; this fixture supplied no deterministic input tape. That run remains excluded, and its apparent state difference is not compatibility evidence. The corrected `#HELLO` and `#VILLAIN:HELLO` fixtures reached the intended implicit-label branches; all four counted Pascal/production runs passed on the exact source tree later committed below.

Reference gameplay source was not modified. `third_party/reconstruction-of-zzt/SRC/OOP.PAS` remains SHA-256 `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`. The production engine source was not modified. Harness artifact sizes and hashes below are for the Windows working-copy bytes used by the successful runs; Git may normalize line endings in committed blobs.

| File | Bytes | SHA-256 |
|---|---:|---|
| `tools/pascal-compat/OOPSEND.PAS` | 5,509 | `54EAB1505D7D51647DB5E09105A92D4D46F19898950F4A8D185C5F0E020FC6A0` |
| `tools/runtime-compat/oop_label.c` | 113,936 | `BFABEB1AFAE782CDAB8A5D93AFB4F4F54D8138600A296F5BA45CEFF00EEFEE07` |
| `tools/pascal-compat/compare-oop-send.js` | 3,464 | `40057FD0E04FA0F6F09F270B6BBF69A5B0870A076EF21432BFCE86C7D06D93AB` |
| `tools/pascal-compat/verify.ps1` | 545,479 | `D08331AD4B4657F3667715DD4C42D06B05E17D52D24092C87D266B7BB0BAB3F3` |
| `build/runtime-compatibility/oop_label.wasm` | 78,367 | `4A6D9CD29687CFA29357742F67B1231DFC45AA14C4C9AD8A6C263D78C265CEA1` |
| `tools/compatibility/evidence/2026-12-05-e2-05-oop-send-cursor.out` | 155 | `6ECAA80A7BC2CBD4135E9AB67A297F1B00B3B6E63CB3015A5C5A0E075ED95910` |

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`, proprietary and not redistributed); DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node.js v22.19.0; Python 3.13.7.

Reproduce with:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopSendCursorOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

This supplements existing E2-05-AC002 evidence only. It adds no acceptance ID, closes no acceptance case or release blocker, earns no E2-10 fixture or clean-suite credit, and does not cover the full parser/state matrix, other cross-object implicit-label target layouts, or compound lock/recursion/termination interactions. E2-05 remains open.

### Published checkpoint provenance

The tested code is committed locally as `19756490166a294bb3ca9329c8a9434688709a91` (tree `3ffede444ab6cb67fc8912f3d036f550034f33cf`, parent `19474b07adf1d968526ec740f4abaa4c043358d0`). The connected GitHub integration published the matching tree to [`kerryhigh/zzt-port`](https://github.com/kerryhigh/zzt-port) as [commit `22a7efb0dd3f498a0741ae0972b2defb75b6a341`](https://github.com/kerryhigh/zzt-port/commit/22a7efb0dd3f498a0741ae0972b2defb75b6a341), parented by `25dbe79b3c9ba35ddda6784a89a7b24dcdb97c1e` (the published mapping of the local parent tree). The branch update and exact tree were verified through the integration. The raw `.out` file is stored as GitHub blob `0469a199a0656e277dd98f9ff1309c8b42ce294e`.
