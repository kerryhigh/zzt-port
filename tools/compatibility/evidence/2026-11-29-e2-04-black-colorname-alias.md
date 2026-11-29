# E2-04-AC003: Black key and door `ColorNames[0]` messages

## Status

The direct reconstructed-Pascal mismatch is resolved in the shared production engine. E2-04-AC003 remains release-blocking until the observed bytes are checked against an authentic shipped DOS `ZZT.EXE`; the complete E2-04 callback inventory also remains open. This evidence does not close E2-04, add a case to the frozen inventory, count toward a clean full-suite run, or add E2-10 replay credit.

## Evidence classes and source

- **D:** `DOORPRB.PAS` directly calls the compiled reconstructed Pascal `ElementDefs[E_DOOR].TouchProc` and `ElementDefs[E_KEY].TouchProc`. It captures `Board.Info.Message` length and all 58 message bytes for the actual key and door touch routines. The key probe covers indices 0..7 and both first-pickup and duplicate branches.
- **DP:** the same fixture states run through the shared production engine and are compared field-for-field, including each message byte, timer/callback context, the logical door sound queue, and resulting key/Gems/tile state.
- **S:** `GAME.PAS` declares `ColorNames` as `array[1..7] of string[8]`; `ELEMENTS.PAS` indexes it using the key number. This explains why key index zero reads before the declared array. It does not define the bytes yielded by that out-of-range read.
- **Unresolved:** no authentic shipped `ZZT.EXE` was available for this comparison. The captured alias may depend on compiler, link layout, and data-segment contents. The D result is direct evidence for the reconstructed source compiled with this toolchain, not a claim that every original executable has identical adjacent bytes.

The Pascal gameplay units were not modified. The probe adds deterministic fixture setup and output capture only. Its two executions ran in separate fresh DOSBox-X sessions using the same compiled probe binary. Both `DOORTXT.OUT` and `BLKKEY.OUT` were byte-identical across those sessions.

The expanded key capture `KEYTXT.OUT` also repeated byte-for-byte in both sessions. It checks all eight key color indices (black and colors 1..7) through both branches of `if World.Info.Keys[key]`: first pickup and already-owned duplicate. The direct Pascal and production captures match all 16 cases and 1,040 fields, including Gems, resulting tile, ownership state, message length, and all 58 message bytes. Black-key behavior remains separately pinned by the two-case `BLKKEY.OUT` capture.

## Measured results

| Behavior | Direct cases | Compared fields | Result |
| --- | ---: | ---: | --- |
| Door messages: Black locked/open variants and seven colored locked/open paths | 17/17 | 1,054/1,054 | Exact bytes; repeatable in two fresh sessions |
| Black key first pickup and duplicate pickup | 2/2 | 126/126 | Exact bytes; repeatable in two fresh sessions |
| Key first-pickup/duplicate branches, indices 0..7 | 16/16 | 1,040/1,040 | Exact state and message bytes; repeatable in two fresh sessions |
| Door sound priority, active length, and cue bytes | 17/17 | 272/272 | Exact match |
| Full door callback capture | 17/17 | 391/391 | Exact match, including the message length and sound fields |

In the two measured compiled-Pascal sessions, the byte preceding the adjacent `ColorNames` storage acts as a length of 46. The resulting alias payload is:

```text
2e 2d 05 2e 2e 2e 2e 5c 04 42 6c 75 65 00 00 00 00 05 47 72 65 65 6e 00 00 00 04 43 79 61 6e 00 00 00 00 03 52 65 64 00 00 00 00 00 06 50
```

The production engine models those 46 observed bytes explicitly instead of relying on an out-of-bounds C read. It applies each original Pascal prefix and suffix, truncates to the original 58-byte message capacity, stores an explicit logical length, and passes that length to message rendering so embedded NUL bytes are retained. The test locks down the whole messages, not only this extracted payload.

## Reproduction

Focused command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -DoorSoundOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

It compiles the reconstructed Pascal engine with Borland Turbo Pascal 5.5, executes the direct probe in two separate DOSBox-X sessions, runs the shared runtime compatibility suite, then compares the direct outputs to the production engine. The focused command exited 0. The subsequent standalone comparator rerun also exited 0. Tool versions and hashes:

- Borland Turbo Pascal 5.5 `TPC.EXE`, SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909` (proprietary, excluded from the repository).
- DOSBox-X 2022.09.0, executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Node v22.19.0; Python 3.13.7.
- Untouched reconstructed references: `ELEMENTS.PAS` SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; `GAME.PAS` SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`.
- Captures: `DOORSND.OUT` 1,099 bytes, SHA-256 `1BDC67BA8A1F73D28D82CB479205193AA4DD4BFAE179BB9AD745E311015A0B86`; `DOORTXT.OUT` 3,091 bytes, SHA-256 `D94116931428A1D11B1C1D04D6DC534CCDC4A6744CEED5FDC891EC65D3641D59`; `BLKKEY.OUT` 415 bytes, SHA-256 `AED5CF6403DC524122B86800A4A723471F79126FA4452B10968A9461CD8A2B20`. The repeated text outputs have these same hashes.
- Expanded capture: `KEYTXT.OUT` 3,033 bytes, SHA-256 `13B93D7A9EC297E22CA1C1F166D89C3693AF6F0513A4A4142CBCA91BFD771C9B`; the repeated capture has the same hash.
- Production WebAssembly harness after adding all-color key cases: 189,960 bytes, SHA-256 `83F4D3E92149953B4C9B30D5FF922EFD14A8E9DDA314E0ED1E4B6CA03F057AA3`.

The native Windows x64 build and CTest passed 3/3 tests after the shared API change. Android `assembleDebug --offline` also passed using `build/gradle-home`; the build reported a non-fatal inability to write the external Android metrics settings file. These builds check platform consumption of the shared API, not gameplay compatibility or a device run.

## Checkpoint and remaining work

- Local implementation commit: `eafe64c619953a6fafd4fd39b5bfd5ff694158f8`, tree `ed7e7272a4cac272e2c76286d13bf4fef3ef9149`.
- Public mirror in `kerryhigh/zzt-port`: `e95c8bc217ffaa06046b80eb0995d0c4f67fac54`, same tree; verified through the GitHub integration.
- All-color key probe implementation checkpoint: local `e7a0290db269260151e230efe65ef7ba436cdf98`, tree `a95e617acd52c1043b2d842a7193cc019ef3f36f`; documentation and inventory checkpoint is being recorded separately.
- Frozen acceptance inventory remains 54 cases; blocker closure remains 2/11. No full clean-suite totals or integrated fixture totals changed.
- Next required check: compare the same observable routes against the original shipped DOS executable. Preserve the direct Pascal result as compiler/layout-specific until that evidence exists.
