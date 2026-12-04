# E2-09: Editor save gate through the original WorldSave path

**Result:** focused direct-Pascal and shared-engine verification passed. E2-09-AC001, AC002, AC004, and AC005 remain partial; this supplemental check closes no acceptance case, integrated fixture, or release blocker. The frozen acceptance inventory remains at 54 cases.

## Compared behavior

The compiled reconstructed Pascal `EditorLoop` exercised the original `EditorAskSaveChanged` body for five controlled gate outcomes. In the save-accepted route, the original `GameWorldSave`, `WorldSave`, `BoardClose`, and `BoardOpen` routines ran, producing `SAVED.ZZT`. The test compares the gate/name state against shared `zoo_editor_should_save_changed` and `zoo_editor_set_world_name`, then compares the complete file against shared `zoo_world_save`.

| Evidence | Result |
|---|---|
| D — direct compiled Pascal | Two fresh DOSBox-X sessions produced byte-identical gate output and `.ZZT` save output. |
| S — source-derived | `EDITOR.PAS` calls `GameWorldSave` only for a dirty world, accepted yes/no response, and non-Escape key; `GAME.PAS` assigns the prompted filename to both `LoadedGameFileName` and `World.Info.Name`, then calls `WorldSave`. |
| DP — direct differential | The five gate routes matched 165/165 captured fields. The accepted save matched 835/835 complete `.ZZT` bytes against shared LibZoo. |
| P — production regression | The focused runtime compatibility suite and full serializer compatibility suite both exited 0. The serializer suite also rechecked the existing `.ZZT`, `.SAV`, and `.BRD` cases. |

Pinned `EDSAVESAV.ZZT` is 835 bytes, SHA-256 `2CB6B1BCB4D2B7A94D0221C6F76B5009F0D752A92ECC682C777A15D9098F7D8F`. The pre-existing `EDSAVE.OUT` gate capture remains unchanged, SHA-256 `446196A98A97CC53479AC59098F90D5E8B098F8DA4720F945B266D0853AB3C63`.

## Test setup and interventions

The reconstructed Pascal files under `third_party/reconstruction-of-zzt/SRC` were not edited. The verifier copies them into an ignored `build` staging directory and changes only deterministic test setup and input delivery:

- `EDSAVE.PAS` zero-initializes the probe's `World` and `Board` before the original `WorldCreate`/`BoardCreate` routines, sets the non-current board-1 record to a defined zero length and nil pointer, and defines `World.Info.unk1` as zero. These seed values prevent DOSBox memory residue or an uninitialized record from becoming an expected file byte.
- In the staged `EditorLoop`, a controlled dirty flag and `Q` key reach the actual save gate. `SidebarPromptYesNo` supplies the five established result/key pairs. The staged `SidebarPromptString` supplies `SAVED` for the accepted route and Escape for the filename-cancel route.
- `GameWorldSave` is not replaced. The only insertion in its staged body increments the probe's call counter; its original filename assignment and call into `WorldSave` remain intact. The original `WorldSave`, `BoardClose`, and `BoardOpen` bodies also remain intact.
- The output and file are repeated in two fresh DOSBox-X sessions. The pinned Pascal output is checked before the production comparator runs; expected bytes were not edited to match production.

The two early exploratory differentials exposed invalid probe setup, not a confirmed production mismatch: a manually enlarged board count had left board 1's length unspecified, and the production fixture had not first assigned the same 20-byte world name whose stale tail Pascal preserved after assigning `SAVED`. The final fixture explicitly defines the empty board record and both sides perform the same long-name-to-short-name assignment. No production gameplay or serializer code changed for this comparison.

## Reproduction

Focused command, final exit code 0:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorSaveChangedOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The focused runner audited the 54-case OOP inventory, compiled and ran the direct Pascal probe twice, compared the 165 gate/name fields, ran the production runtime suite, rebuilt the serializer harness, compared the 835-byte direct Pascal save to shared LibZoo, and ran the complete serializer compatibility checks. Its exit code was 0.

The serializer comparison can also be run independently:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/serializer-compat/verify.ps1 -PascalEditorSaveGateOutput 'build\pascal-compat-verification\EDSAVESAV.ZZT'
```

It exited 0 and reported an exact 835-byte match.

Toolchain: Borland Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; `TURBO.TPL` SHA-256 `98D24B53817139CB83B7F4ED2723DE103772AF93A43C9E1E9D8D6D01298B6949`; DOSBox-X 2022.09.0, executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node 22.19.0; Python 3.13.7; Android NDK 27.2.12479018 / Clang from the configured SDK.

Untouched source hashes used for this probe: `EDITOR.PAS` `12907752E967BF49D64A3436ED8E6F9054AAA1C5C97A54D0D4B1D37F4D4C16D1`; `GAME.PAS` `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; `GAMEVARS.PAS` `95F0F75261840F15297465E23A40F7C7DF592292C810A53A4FAA144AC318E1E0`.

## Limits

This is one controlled accepted-save route, not the complete editor save matrix. Disk-full and write-error handling, alternate filename inputs, editor save-key behavior, other dirty mutations, and save-state interactions remain open under E2-09. The result adds no Engine 2.0 blocker closure and does not replace the last complete clean-suite run.

Code/test checkpoint: local `406f2570a24c1e22ac02d8f8d2f4bd26e13d3962`; its published GitHub-integration commit is [`40626a2407cd214e56ba3216fdfc6d62fad7c38c`](https://github.com/kerryhigh/zzt-port/commit/40626a2407cd214e56ba3216fdfc6d62fad7c38c), with the same tree and mapped parent.
