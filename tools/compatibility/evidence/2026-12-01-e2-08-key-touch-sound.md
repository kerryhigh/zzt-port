# E2-08 `ElementKeyTouch` sound producer differential

## Result

The focused run passed. The existing 16 direct Pascal key-touch routes now compare **1,408/1,408 fields** against the production callback with zero differences. The routes cover first pickup and duplicate pickup for all key indices 0 through 7, including the black-key/Gems alias.

Each route captures sound priority, playing state, queue length, and 20 buffer positions in addition to the prior 65 state/message fields. Eight first-pickup routes produce the 20-byte melody; eight duplicate-key routes produce the four-byte cue. All **192 active queue bytes** matched. The raw direct Pascal `KEYTXT.OUT` is preserved in [`2026-12-01-e2-08-key-touch-sound.out`](2026-12-01-e2-08-key-touch-sound.out), with DOS CRLF bytes retained in Git.

The probe sets `SoundEnabled=false` to suppress device output. The direct Pascal and production captures both show that the logical queue is still created and `SoundIsPlaying` becomes 1. This records the source's queue state; no hardware sound is compared. The queue contents and state match in all 16 branches.

This is supplemental D/DP evidence for E2-08-AC003 and expands the existing E2-04 `ElementKeyTouch` state/message capture. It adds no acceptance ID and no clean-suite, integrated-fixture, or blocker-closure credit. AC003 remains partial: gameplay-wide producer order, integrated key-pickup play, and remaining sound timer/stop interactions are still open.

## Reproduction and provenance

Command (the local DOSBox-X executable path is intentionally redacted):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -DoorSoundOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'
```

Exit code: **0**. The focused run compiled the reconstructed Pascal units and `DOORPRB.PAS`, ran that probe twice in fresh DOSBox-X sessions, ran the production runtime compatibility suite (exit 0), and passed all four door/key comparators. The key-touch comparison passed 16/16 routes and 1,408/1,408 fields; the direct output repeated exactly, with SHA-256 `C220B3C62AD176721C15A0D609BC7A41C1B4728BFDC794A1F1DFF7C288434228` in each session.

The staged probe establishes the key index and owned/unowned state, resets sound fields and disables output, calls the original compiled `ElementKeyTouch`, and captures its existing message plus logical sound queue. The production harness calls the real LibZoo `zoo_e_key_touch` through `zoo_element_defs`; it uses the same normalized fields and sentinel values. No Pascal gameplay routine or production gameplay callback was modified.

The tested baseline before probe-only changes was local root commit `af7158ec709e4b140e3cbeac3bf1771ae1e91a7e` (tree `27be6f5c51f87cb2015d45e94c51f13be52e00fc`). Reference source identity is recorded in [`reference_source_hashes.sha256`](../reference_source_hashes.sha256).

| Component | Version / identity |
| --- | --- |
| Turbo Pascal | Borland Turbo Pascal 5.5; `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909` |
| DOSBox-X | 2026.10.01; executable SHA-256 `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262AC94C7D11971D3` |
| Node.js | v22.19.0 |
| Python | 3.13.7 |
| Android NDK Clang | NDK 27.2.12479018 / Clang 18.0.3 |
| Direct Pascal probe | `DOORPRB.PAS`; SHA-256 `D9325EB8ABA17BB35EE7650377521605BE9578B2BD5B0A48B11D11C8FAD424CF` |
| Production comparator | `compare-key-touch-message.js`; SHA-256 `CBF5983498FA80DA2A55730A0B99A7EE4E392EACB070F02FEBFE6BCECFD3DFF6` |
| Production capture source | `oop_movement.c`; SHA-256 `D8CE51DD7BBD97DF68A4654930FD490D41341EEF7350C19871B08DE94611417F` |
| Production capture WASM | `oop_movement.wasm`; 227,154 bytes; SHA-256 `9CE81455A422211F78586399C082EEEA5321BCD3ACB99DF83D30CBDA7F118F8F` |
| Direct Pascal output | 4,001 bytes, 16 DOS CRLF rows; SHA-256 `C220B3C62AD176721C15A0D609BC7A41C1B4728BFDC794A1F1DFF7C288434228` |
| Reconstructed Pascal sound source | `ELEMENTS.PAS` SHA-256 `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; `SOUNDS.PAS` SHA-256 `9A24453F13EA86CF832719F204BEF135B41A0FD6FED4C1D80657551516406378` |

Toolchain executables remain external and are not part of the repository.
