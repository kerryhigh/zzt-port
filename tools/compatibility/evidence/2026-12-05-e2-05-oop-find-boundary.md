# OOP label identifier-continuation boundary

**Evidence:** direct compiled Pascal (**D**), Pascal/production differential (**DP**), and production regression (**P**). This adds evidence to the frozen `E2-05-BR-OOP-0202` source branch and E2-05-AC002; it adds no acceptance ID and closes no acceptance case or blocker.

## Result

Two focused runs passed. Each compiled and ran four direct calls through the unchanged Pascal `OopSend` path, then compared its return value and `DataPos` with the shared production `zoo_oop_send` implementation. Both runs matched **4/4 routes and 12/12 fields**; both runtime compatibility suites exited 0. The output was byte-identical across runs.

| Route | Pascal result | Meaning |
|---|---:|---|
| `:FOOBAR`, searching for `FOO` | `1 0 0` | Uppercase letter continuation rejects the prefix. |
| `:FOObar`, searching for `FOO` | `2 0 0` | `UpCase` makes lowercase continuation reject the prefix too. |
| `:FOO_BAR`, searching for `FOO` | `3 0 0` | Underscore continuation rejects the prefix. |
| `:FOO`, searching for `FOO` | `4 1 5` | CR terminates the exact label; the found cursor is the CR at byte 5. |

The first three calls do not dispatch a partial label and leave the initial cursor at zero. The exact-label control dispatches and sets `DataPos` to 5. These observations exercise the condition at `OOP.PAS:202` through `OopFindString` inside `OopFindLabel` and `OopSend`.

Raw DOS-CRLF oracle output: [`2026-12-05-e2-05-oop-find-boundary.out`](2026-12-05-e2-05-oop-find-boundary.out), **28 bytes**, SHA-256 `83E6B0A61E911E4D0441FCECD23B3B6F603A36BD3276A869305F6796E69205C0`.

## Reproduction and interventions

- Focused command, run twice: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopFindStringBoundaryOnly -PascalToolchain 'build/pascal-compat-verification' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'`.
- The harness compiles the unchanged reconstructed engine, then `OOPFND.PAS`; its four fixed scripts are `#IDLE` followed by one of the label lines above. It initializes one object and resets `DataPos` before each public `OopSend(1, 'FOO', false)` call.
- The only Pascal intervention is a no-op `VideoWriteText` callback to suppress display output. No reference gameplay source or expected oracle bytes were modified.
- Production calls the real shared `zoo_oop_send` routine with equivalent script bytes, object state, and label input. The comparator checks the direct Pascal routes against the explicit four expected rows and then checks all 12 production fields.
- Each focused run invoked `tools/runtime-compat/verify.ps1`; both exited 0. No RNG, clock, allocator-history, hardware, or sound-output dependency is involved in these fixed search cases.

## Source and tool fingerprints

Reference `OOP.PAS` SHA-256: `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`.

| File | Size | SHA-256 |
|---|---:|---|
| `tools/pascal-compat/OOPFND.PAS` | 931 bytes | `578F79A56469A3DD2F83D7396DFAFC90CC06203DBD762BA83419CA756625BF6B` |
| `tools/pascal-compat/compare-oop-find-boundary.js` | 2,320 bytes | `F157C5F39F840F1BF78C98AD7668986200F797E7827F5514E541DBDF7B3B6EA8` |
| `tools/runtime-compat/oop_label.c` | 126,121 bytes | `CF8228BD0273A88B70CB8B74658A7F825A07835B48462B5BBEB444E43B8AC1F6` |
| `tools/runtime-compat/verify.ps1` | 61,634 bytes | `D0BC61F3CF047A02037BEBE73EF633FA00F70622C4DA384E402BB864272659D2` |
| `tools/pascal-compat/verify.ps1` | 578,719 bytes | `16E30234251FF4516990770F7D613B81AC60255A21748A62B63EFD07D3ECF25C` |
| Focused production Wasm | 84,004 bytes | `A8B12B7271D3BA0BE8BC6CC9BC079968B0FB1FE2B2343113E41E3C0A78F98BB1` |

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node.js v22.19.0; Python 3.13.7. Turbo Pascal is proprietary and is not included in the repository.

## Scope limit

This directly verifies the identifier-continuation and delimiter routes for `OopFindString`. E2-05-AC002 remains partial: the broader per-command cursor/state matrix and parser/lock/recursion/termination interactions are still outstanding. No E2-10 fixture or clean-suite credit is claimed.
