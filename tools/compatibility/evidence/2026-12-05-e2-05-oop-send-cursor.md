# E2-05 AC002: OOP send and implicit-label dispatch

**Status:** supplemental evidence; AC002 remains partial.  
**Evidence classes:** direct compiled Pascal (D), direct differential (DP), production runtime regressions (P).

The existing `OOPSEND.PAS` probe compares eight behavior routes:

1. Positive self-send enters a locked object's own label.
2. Negative event-send respects that same lock.
3. Duplicate named targets skip a locked object and reach the later open object.
4. Parsed self `#SEND` redirects the actual by-reference `DataPos` cursor.
5. Parsed cross-object `#SEND` leaves the sender running and executes the recipient label.
6. An unknown `#HELLO` command implicitly sends to the same object's `:HELLO` label, then executes `#CYCLE 17` and `#END`.
7. An unknown `#VILLAIN:HELLO` token searches duplicate named objects, skips a locked target, assigns byte position 8 to the later unlocked target, suppresses the unknown-command error because the token contains `:`, and continues the sender through `#CYCLE 5` and `#END`; executing the target reaches cycle 9.
8. An unknown `#VILLAIN:HELLO` token scans duplicate named objects that have `:OTHER` and `:WORLD` but no `:HELLO`; the sender continues through `#CYCLE 7` and `#END`, and neither target cursor changes.

The compiled-Pascal output records 55 final-state values plus 24 initial-state values for the same-object and cross-object routes. Four independent focused invocations passed all eight routes and all 79 captured values, with zero differential mismatches. Each invocation also ran the shared runtime compatibility suite and exited 0. Three preserved direct-Pascal captures repeated byte-for-byte: 216 bytes, SHA-256 `44EF8B8FE143BD1F8BF23183023F106736E00F93BDDBCB88391D20A7DA759327`.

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
M 0 0 29 0 0 0 0 30 0 0 0 30
N 7 -1 29 0 0 0 0 30 0 0 0 30
```

The exact direct-Pascal bytes are preserved in [`2026-12-05-e2-05-oop-send-cursor.out`](2026-12-05-e2-05-oop-send-cursor.out). The `B`, `C`, and `M` rows capture initial state; `I`, `J`, and `N` capture final state. `M`/`N` show the missing `:HELLO` lookup traversing both duplicate `VILLAIN` objects without changing their cursors; the sender reaches cycle 7 and ends. The production capture calls the same `zoo_oop_execute` and `zoo_oop_send` entry points used by the shared engine.

The first draft used plain text `GO` instead of an unknown `#` command. Pascal treated that as text output, entered `TextWindowSelect` at `OOP.PAS:843`, and called `InputUpdate`; this fixture supplied no deterministic input tape. That run remains excluded, and its apparent state difference is not compatibility evidence. The corrected fixtures reach the intended implicit-label branches. All four counted Pascal/production runs passed on the exact probe, capture, comparator, and runner contents now committed below.

Reference gameplay source was not modified. `third_party/reconstruction-of-zzt/SRC/OOP.PAS` remains SHA-256 `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`. The production engine source was not modified. Harness artifact sizes and hashes below are for the Windows working-copy bytes used by the successful runs; Git may normalize line endings in committed blobs.

| File | Bytes | SHA-256 |
|---|---:|---|
| `tools/pascal-compat/OOPSEND.PAS` | 6,844 | `FCD80078D0CE2C9C2CC805120083B34F5F3C13C06585EFC3B4DB05009C09E195` |
| `tools/runtime-compat/oop_label.c` | 116,817 | `A97F0B376CD176A8C9596EED2F47D90DD6CE8D791DDC6698B0DBB9B411D2D83F` |
| `tools/pascal-compat/compare-oop-send.js` | 3,769 | `F1CF9C4EDDA776BD41FABC877842FB58471F75A363D193F5D922132E8190B1A1` |
| `tools/pascal-compat/verify.ps1` | 545,495 | `9FB0872C930FEB4F3CD972DDD9107B7F68661B030171C49075B1CE94234B8928` |
| `build/runtime-compatibility/oop_label.wasm` | 79,340 | `CF290378AD3A1773848EB084E9511BCFB76AFDBDEFACB36919B3F5C9CD51C9DE` |
| `tools/compatibility/evidence/2026-12-05-e2-05-oop-send-cursor.out` | 216 | `44EF8B8FE143BD1F8BF23183023F106736E00F93BDDBCB88391D20A7DA759327` |

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`, proprietary and not redistributed); DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node.js v22.19.0; Python 3.13.7.

Reproduce with:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopSendCursorOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

This supplements existing E2-05-AC002 evidence only. It adds no acceptance ID, closes no acceptance case or release blocker, earns no E2-10 fixture or clean-suite credit, and does not cover the full parser/state matrix, other cross-object implicit-label target layouts, or compound lock/recursion/termination interactions. E2-05 remains open.

### Published checkpoint provenance

The tested harness is committed locally as `b8336919735334548be75343c5048cd183665fb8` (tree `bad089c4b1dd30fe3b98f1c76d44cb9d65dff5ba`, parent `9cb9b764b10f9373924cf0f6c01715a811c37a1a`). The connected GitHub integration published the matching tree to [`kerryhigh/zzt-port`](https://github.com/kerryhigh/zzt-port) as [commit `30bc4df033a144b54b51488574e8fe1c81e4320a`](https://github.com/kerryhigh/zzt-port/commit/30bc4df033a144b54b51488574e8fe1c81e4320a), parented by `1f19283cfe613e22fc4c731993a78288d6883296`; both local and published parent trees are `60aae117faef290be1eda341236317b480328fde`. The branch update and exact tree were verified through the integration. The raw `.out` file is included with this evidence update and its Git blob is verified in the published evidence tree.
