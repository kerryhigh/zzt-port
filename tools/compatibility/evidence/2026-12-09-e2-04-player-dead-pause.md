# PlayerTick dead-player pause gate supplemental evidence

**Status:** supplemental E2-04 evidence only. E2-04-AC001 remains partial. This adds no acceptance ID, E2-10 fixture credit, clean-suite credit, or blocker closure.

## Verification

The focused verifier was run twice:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PlayerBranchesOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

Each run compiled and executed the unchanged reconstructed Pascal `ElementPlayerTick` routine, rebuilt and ran the shared production compatibility harness, and compared the probes directly. The existing PlayerTick message/bullet routes matched 11/11 cases and 902/902 fields. The death probe matched 3/3 cases and 57/57 fields. Both focused runtime suites exited 0. The two `PLAYERDE.OUT` captures repeat byte-for-byte: 445 bytes, SHA-256 `D9B0C8CE8CC8786A48D8B6847C18AE3A546436A7897D834AAAA683836F099453`.

## Health gate at `ELEMENTS.PAS:1438`

- `PLAYERKEY`'s existing `pause-key` route supplies the true path: with positive Health and key `P`, Pascal and production set `GamePaused`.
- The new `dead-pause-key` route sets Health to zero, sends lowercase `p` through the real PlayerTick entry point, and captures `GamePaused` as false in both implementations.
- `dead-space` and `dead-existing-stat` remain in the same direct probe, with their `paused` state now included in every row.

The branch input and the resulting pause flag are captured directly. The source mapping identifies the `Health > 0` predicate; the local predicate value itself is not separately instrumented (S). The only Pascal output intervention is the existing no-op `VideoWriteText` callback, and probe setup initializes the health/key/paused state. No reference or production gameplay semantics were changed.

## Captures and toolchain

- Reconstructed `ELEMENTS.PAS` SHA-256: `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`.
- Probe `PLAYERDE.PAS` SHA-256: `E8FCCAB95F6B9F514F6ACADEC26AF8338C7EA004C63B9D0EB12F07B3DC9971AA`.
- Dedicated comparator SHA-256: `1BC7052E6E1079CFD29BE6204C5EB2D95743773457A8C88396D244C6BBDBC6FD`.
- Combined PlayerTick comparator SHA-256: `46C51A377E16FC3B39BEC1EA7813FC45E707747E7CA414A98EB622FA841650D2`.
- Pascal verifier SHA-256: `6612F260065390D7CD01A3C535DB6C96B711A87167C0A09E185E7BCA21F9C3ED`.
- Runtime verifier SHA-256: `75C3A12BF0758256EB523465C9CBBDA4BDE0A74A7E1510F42F348A053511CCAF`.
- Runtime harness `oop_movement.c` SHA-256: `5AE26833BEEF954D3DDF988A9ED49E2A5CDCEE93202871778F22A8D8E6EBE987`.
- Shared `zoo_elements.c` SHA-256: `09D754012504974AB46CA6349B94454EE3A8220D31C4B45A838B95C7268711E8`.
- Production `build/runtime-compatibility/oop_movement.wasm`: 293,596 bytes, SHA-256 `462D91B2D644E5BAD31452F72D1409521A09730CB75C7CB987CADFF543B9E832` (generated, ignored artifact).
- Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`), DOSBox-X 2022.09.0, Node v22.19.0, Python 3.13.7, Android NDK 27.2.12479018 / Clang 18.0.3.
