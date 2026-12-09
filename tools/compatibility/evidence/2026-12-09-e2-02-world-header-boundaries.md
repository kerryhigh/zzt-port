# E2-02 supplemental TWorldInfo header-boundary evidence

**Result:** focused direct compiled-Pascal / production comparison passed. This is supplemental coverage for E2-02-AC002. E2-02 remains partial; this evidence does not close an acceptance case, integrated fixture, clean-suite gate, or blocker.

## Scope

`SYNTHFIX.PAS` now builds six two-board world records, selects valid current board 0 or 1, and calls the reconstructed `WorldSave` operation to write paired `.ZZT` and `.SAV` files. The resulting 12 files are 5,507 bytes each. The procedure uses the original `WorldCreate`, `BoardClose`, `BoardOpen`, and `WorldSave` routines. Its only output hook is `VideoWriteText := QuietWrite`; deterministic `WorldInfo` values are seeded directly, including raw short-string records and raw Boolean bytes. No oracle gameplay or file-writing semantics are patched.

Each variant rotates these ten signed `TWorldInfo` fields through all signed 16-bit boundaries: `Ammo`, `Gems`, `Health`, `Torches`, `TorchTicks`, `EnergizerTicks`, `unk1`, `Score`, `BoardTimeSec`, and `BoardTimeHsec`. `CurrentBoard` remains a valid index and covers 0 and 1; invalid indices are excluded because the original `WorldSave` reopens the selected board after writing.

All seven key bytes cover raw values `0`, `1`, `2`, and `255`. The 11 `string[20]` records (`Name` and `Flags[1..10]`) cover raw length bytes `0`, `1`, `19`, `20`, `127`, and `255` across the six variants. Each fixed 20-byte payload contains NUL and CP437 bytes `0x80`, `0x82`, and `0xFF`, including bytes beyond the declared length. The `.ZZT` `IsSave` field covers raw values `0`, `1`, `2`, and `255`; `.SAV` uses `1`. All 14 reserved bytes vary through `0`, `1`, `2`, and `255`.

The invalid string length bytes are tested as serialized raw record data. This fixture does not treat lengths 127 or 255 as valid runtime Pascal strings. It does verify that load/resave preserves those bytes. The `.ZZT`/`.SAV` pairs differ only at absolute file byte 264 when the `.ZZT` `IsSave` byte is not already `1`.

## Verification

Turbo Pascal 5.5 compiled the fixture and ran it in two fresh DOSBox-X sessions. Both sessions produced byte-identical results for all 24 existing and new synthetic fixture files. The production comparator then passed 33 full-file routes: 4 baseline, 4 tile-boundary, 7 `TBoardInfo`, and 18 world-header comparisons. All 528 decoded world-header field groups matched the expected matrix, and all 99,126 bytes across the 18 production comparisons matched. The 18 routes include `.ZZT` load/board-open/close/write, `.SAV` load/board-open/close/write, and game-save from each `.ZZT` to its paired `.SAV`.

The focused shared serializer suite passed with exit code 0. Its report includes 65,536 signed Pascal serialization patterns and the existing world/save and board-file regression cases. The suite run is regression evidence, not the clean E2-11 staging gate.

Commands:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify-synthetic-fixtures.ps1 -UpdateFixtures
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify-synthetic-fixtures.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/serializer-compat/verify.ps1
```

Toolchain and source identity:

- Turbo Pascal 5.5 `TPC.EXE`, SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`.
- DOSBox-X 2022.09.0, executable SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`.
- Node.js v22.19.0; Python 3.13.7.
- Reconstructed `GAME.PAS` SHA-256 `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`; `GAMEVARS.PAS` SHA-256 `95f0f75261840f15297465e23a40f7c7df592292c810a53a4faa144ac318e1e0`.
- Probe `SYNTHFIX.PAS` SHA-256 `adadff310bd4988141820bf0ef0a5b9604e4e28521e3d316acc96c6b41201a97`; comparator `compare-synthetic-fixtures.js` SHA-256 `6c1256bb1e32a094898385c9f67298c7730d0e4ce4f1a047ba95297d23c60cbe`.
- Production serializer WebAssembly harness SHA-256 `36f8010103ec2c98b6f0a8bf9d53cd2006fc414ed853239eabfa2a6f2388d5bc`.

## Fixture hashes

All six pairs are 5,507 bytes. SHA-256 values are recorded in [`serialization_fixture_manifest.json`](../serialization_fixture_manifest.json) and listed here for quick verification:

| Fixture | SHA-256 |
|---|---|
| `WHDR0.ZZT` | `da0d86e63755181bcc6f523add6cb6538cbf6f0ca020eeae16320d53edeea95d` |
| `WHDR0.SAV` | `ac8a15b078b122b89e48dddd4adb9974c1afefa6c4f040d78e8a48a1eb9f938c` |
| `WHDR1.ZZT` | `1949bee63890f21b4c76fc054e15c63aef38ba4c35b946a2993c0955dcab5012` |
| `WHDR1.SAV` | `1949bee63890f21b4c76fc054e15c63aef38ba4c35b946a2993c0955dcab5012` |
| `WHDR2.ZZT` | `f92c8ddf7a3fa901233e00df7465173c657c4dfad133a740437a24b78e60f738` |
| `WHDR2.SAV` | `8e77bf95705a23a1044fcffba8e9a8384dc85f4403ea510aa0b423dbb584e844` |
| `WHDR3.ZZT` | `00452beebab4c95ba967ec7e5282eb203ebf6787457cc31e690d61fcb8ed7fca` |
| `WHDR3.SAV` | `e9d0d1df4f4bcf1681c13e716d47a54b0f4f7c3d40ff1284006cb4f76d46c082` |
| `WHDR4.ZZT` | `60991f505906bab1b41d83e0ddc228c38ce794a55eb1d14bd9d778bba71b9569` |
| `WHDR4.SAV` | `a2ddc99e3777c190d84806e5c22942f36957c2d4f4f9cb565fa6f35c039bd3dc` |
| `WHDR5.ZZT` | `7c0b696fdaa839f4b8178aacd1bed6af3c1f30d8912f0006765df09c5d2302e4` |
| `WHDR5.SAV` | `7c0b696fdaa839f4b8178aacd1bed6af3c1f30d8912f0006765df09c5d2302e4` |

No Engine 2.0 acceptance ID or denominator changed. Remaining `.ZZT`/`.SAV` field boundaries, malformed/error-class operations, and the final clean suite remain open.
