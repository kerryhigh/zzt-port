# E2-09: empty editor save filename reaches no `WorldSave`

**Result:** focused direct compiled-Pascal and shared-engine verification passed. The six controlled save-gate routes match 204/204 captured fields. The new empty-filename route calls the original `GameWorldSave` but does not enter the original `WorldSave`. E2-09-AC001, AC002, AC004, and AC005 remain partial; no acceptance case, integrated fixture, or release blocker is closed.

## Compared behavior

The existing `EDSAVE.PAS` program now covers the yes/no gate and both filename prompt outcomes. For the new route, the deterministic filename adapter returns an empty short string while leaving `InputKeyPressed` non-Escape. The compiled Pascal `GameWorldSave` body executes and its original `(InputKeyPressed <> KEY_ESCAPE) and (Length(newFilename) <> 0)` guard prevents entry to `WorldSave`.

| Route | Dirty | Yes/no response | Filename response | `GameWorldSave` calls | `WorldSave` calls |
|---|---:|---|---|---:|---:|
| 0 | no | not prompted | not prompted | 0 | 0 |
| 1 | yes | no | not prompted | 0 | 0 |
| 2 | yes | yes | `SAVED`, non-Escape | 1 | 1 |
| 3 | yes | Escape | not prompted | 0 | 0 |
| 4 | yes | yes | Escape | 1 | 0 |
| 5 | yes | yes | empty, non-Escape | 1 | 0 |

The raw DOS `EDSAVE.OUT` capture is 579 bytes, SHA-256 `A6FCB79B8E307AC85B7890CD441C08A5A0C037D8C9A4A11A174C234E813A3D0C`, and repeats byte-for-byte in two fresh DOSBox-X sessions. Git stores this textual pin as a 573-byte LF-normalized file; the focused verifier normalizes line endings only before comparing these numeric text rows. Binary `.ZZT` output remains byte-for-byte compared. Each row contains 34 fields: route, prompt count, `GameWorldSave` count, `WorldSave` count, Pascal short-string length and all 20 world-name bytes, plus the filename length and eight filename bytes. The empty-name route retains `LoadedGameFileName=ORIGINAL`; after the gate, `World.Info.Name` is assigned from that original name and retains the Pascal stale tail.

The named accepted route still writes `SAVED.ZZT` through the original `WorldSave`, `BoardClose`, and `BoardOpen` bodies. Its 835 bytes match shared `zoo_world_save` exactly; SHA-256 `2CB6B1BCB4D2B7A94D0221C6F76B5009F0D752A92ECC682C777A15D9098F7D8F`.

## Evidence and interventions

- **D — direct compiled Pascal:** Turbo Pascal 5.5 compiled the staging copy and ran it in two fresh DOSBox-X sessions. `EDITOR.PAS`, `GAME.PAS`, and `GAMEVARS.PAS` were not edited in the reconstructed source tree. The staging script adds only probe counters at entry to the original `GameWorldSave` and `WorldSave` bodies; neither body is replaced.
- **S — source-derived:** `GameWorldSave` writes only when the filename prompt did not return Escape and the resulting string length is nonzero. `EditorAskSaveChanged` assigns `World.Info.Name := LoadedGameFileName` after this routine returns.
- **DP — direct differential:** the six Pascal rows match shared `zoo_editor_should_save_changed` / `zoo_editor_set_world_name` results in 204/204 fields. The accepted named `.ZZT` output matches the shared LibZoo serializer in all 835 bytes.
- **P — production regression:** the focused runtime compatibility suite and complete serializer compatibility suite both exited 0. The serializer suite rechecked its existing `.ZZT`, `.SAV`, and `.BRD` cases.

The probe zero-defines its initial `World`/`Board` records, noncurrent zero-length board slot, and `World.Info.unk1`; it injects a dirty flag, the editor exit key, and deterministic prompt inputs. The filename adapter supplies `SAVED` for the named route, Escape for the existing cancellation route, and the empty string with a non-Escape key for the new route. The source-derived expectation was captured before comparison; no expected production output was used to construct the Pascal pin.

Reference source hashes: `EDITOR.PAS` `12907752E967BF49D64A3436ED8E6F9054AAA1C5C97A54D0D4B1D37F4D4C16D1`; `GAME.PAS` `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; `GAMEVARS.PAS` `95F0F75261840F15297465E23A40F7C7DF592292C810A53A4FAA144AC318E1E0`.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorSaveChangedOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Final focused exit code: 0. It audited the unchanged 54-case inventory, ran the direct Pascal capture twice, compared 204 fields across six routes, ran the runtime suite, and ran the complete serializer suite including the exact 835-byte save comparison.

Toolchain: Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; `TURBO.TPL` SHA-256 `98D24B53817139CB83B7F4ED2723DE103772AF93A43C9E1E9D8D6D01298B6949`; DOSBox-X 2022.09.0 SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node 22.19.0; Python 3.13.7; Android NDK 27.2.12479018.

## Limits

This verifies the empty-name guard route only. Disk-full/write-error handling, other filename entry outcomes, editor Save-key flow, and unrelated editor mutations remain open under E2-09. The route adds no acceptance-case, integrated-fixture, clean-suite, or blocker-closure credit.

Tested source commit: local `4e2acff416fe865a15f8741bdaacd8e0e060752f`, tree `3e378f640cb20a3b90f9da1bdc9380a56055c3ba`; published through the connected GitHub integration as [`4e57b49e92b2d016d452303be95129c11a6bd1f3`](https://github.com/kerryhigh/zzt-port/commit/4e57b49e92b2d016d452303be95129c11a6bd1f3), with the same tree and mapped parent.
