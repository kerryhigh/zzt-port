# E2-03 WorldCreate short-string tail verification

**Result:** `WorldCreate` clears the Pascal length bytes for the world name and all ten flags while preserving each of the 220 seeded tail bytes. Two fresh compiled-Pascal captures repeat byte-for-byte; the direct Pascal/production comparison matches **231/231** values, and the production runtime suite passes. **E2-03-AC001 remains partial.** This supplemental route adds no acceptance ID, integrated fixture credit, clean-suite credit, or blocker closure.

**Evidence:** D+DP+P+S.  
**Code checkpoint:** local `1058e49d4a3172d5feb4f9e3cc5479586552c3d6` (tree `4ba6e71bd00dea08801a6196ca6ed70a7bfb920f`); published via the connected GitHub integration as [`8f314595e44df82dd4db2ef3ac6b021562fe17a8`](https://github.com/kerryhigh/zzt-port/commit/8f314595e44df82dd4db2ef3ac6b021562fe17a8), parent [`2e58d4024ffa690e26c8281053ebbe490ab6209b`](https://github.com/kerryhigh/zzt-port/commit/2e58d4024ffa690e26c8281053ebbe490ab6209b).

## Probe and comparison

`tools/pascal-compat/WCSSTR.PAS` seeds `World.Info.Name` and `World.Info.Flags[1..10]` with Pascal length 20 and distinct deterministic tail sentinels, calls the untouched reconstructed `WorldCreate`, and writes the resulting 11 length bytes plus 220 tail bytes. The direct result is 231 values. It captures only this reset effect; it does not claim that other `WorldCreate` fields or transitions have been verified.

The Pascal probe allocates `IoTmpBuf`, sets `RandSeed=0`, generates the transition table, and replaces only `VideoWriteText` with a no-op. It seeds the short strings with `Move` before entering original gameplay code. No gameplay routine was modified. The two fresh DOSBox-X execution sessions produced identical 684-byte raw files (SHA-256 `B2D87C7CF44BBCE5F8E12100822F27E8B4404F7514064FD5838E973924C5D882`). The checked-in text vector is LF-normalized and omits the DOS text line's trailing space; the verifier compares parsed values after trimming line-ending whitespace, while the two raw sessions are compared byte-for-byte.

The production harness calls the real `zoo_world_create` path. It compiles the extracted production bodies of `zoo_io_world_info_clear_pascal_strings` and its short-string assignment helper from `zoo_game_io.c`, avoiding duplicate definitions from linking the complete I/O module. It seeds the shared raw Pascal-compatible buffers, then compares lengths and all tail bytes against the compiled Pascal vector. The independent runtime assertions also verify the world name and each flag length is zero and that every seeded tail byte remains unchanged.

## Verification record

- Focused command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -WorldCreateEditorDefaultsOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'` — exit 0. The focused path compiled the direct Pascal probe, ran two fresh DOSBox-X capture sessions, rebuilt the runtime harness, ran the runtime compatibility suite, and compared 231/231 values.
- Runtime suite command invoked by the focused runner: `tools/runtime-compat/verify.ps1` — exit 0.
- Oracle: [`WCSSTR.OUT`](../../pascal-compat/oracle-outputs/WCSSTR.OUT), Git blob `6e2043aa66a0227c05601a4556e1b2bdf141cbf4`; 682 committed normalized bytes, SHA-256 `B9C988149EF02A84C38E8B4CD939045A8DAD288D35FCD6ACACEE8BBABA7E4C7F`.
- Production harness: `build/runtime-compatibility/world_reload.wasm`, 16,191 bytes, SHA-256 `7F96B038DCFF0F929B722FAC9A1055DD0E3C9831C9D582F28930AA15DF5C2101` (ignored generated artifact).
- Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node v22.19.0; Python 3.13.7; PowerShell 7.6.9.
- Reference and production source hashes: `GAME.PAS` `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; `GAMEVARS.PAS` `95F0F75261840F15297465E23A40F7C7DF592292C810A53A4FAA144AC318E1E0`; `zoo_game.c` `7B72235BA2F1E87C793FC5A307827EC29D85AD48F4A89939A7BD46C781798CF9`; `zoo_game_io.c` `78D059E98A03AB98EB56509537D871A1AA8E534723603500FBAEB9F0E9680644`.
- Acceptance inventory remains at **58** frozen IDs and revision `engine-2.0-initial-freeze-correction-11`; E2-03-AC001 remains partial. There are no unexplained mismatches. This does not add E2-10 integrated replay or E2-11 clean-suite credit.
