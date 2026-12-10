# Door touch sound producer comparison

> **Superseded message result:** this sound-only comparison deliberately omitted message bytes. Its three Black-door message-length differences were resolved by the later full D/DP capture in [`2026-11-29-e2-04-black-colorname-alias.md`](2026-11-29-e2-04-black-colorname-alias.md), which compares all 17 door routes and all 1,054 message fields, including the explicitly modeled 46-byte `ColorNames[0]` alias. The remaining caveat is whether that reconstructed-toolchain alias matches the authentic shipped `ZZT.EXE`; the older 388/391 result below is historical, not a current production mismatch.

**Date:** 2026-11-29  
**Evidence:** direct compiled-Pascal / production differential (**D+DP**)  
**Acceptance:** E2-08-AC003 supplemental producer coverage; no acceptance status or E2-10 fixture credit changes.

## Scope and cases

`DOORPRB.PAS` invokes the reconstructed `ElementDefs[E_DOOR].TouchProc` and captures state plus the logical sound queue. The production harness invokes `zoo_element_defs[ZOO_E_DOOR].touch_func`.

The 17 cases cover three Black-key/Gems-alias routes (locked with Gems=1, and open with Gems=257 and 513) and all seven colored door keys with a wrong-key locked branch and matching-key open branch. Each row captures the door index, resulting tile, Gems, matching-key state, message length, sound priority, queue length, and 14 queue bytes (zero-padded after the active queue). The comparison uses 23 fields per row.

The probes reset only logical sound state before each callback: sound disabled for hardware, queueing unblocked, priority -1, playback false, and an empty buffer. No reference gameplay unit or production gameplay callback was changed. Physical speaker output is excluded.

## Results

- All 17 locked/open cases match the sound queue exactly: **272/272** sound priority, length, and byte fields. Locked doors queue priority 3 with `[23,1,16,1]`; opened doors queue priority 3 with `[48,1,55,1,59,1,48,1,55,1,59,1,64,4]`.
- The broader context capture matches **388/391** fields. Three Black-door message-length fields differ: direct Pascal reports 58 for the locked and both open cases; production reports 25, 27, and 27. Message bytes are not included in this sound-only comparison.
- The mismatch is consistent with an out-of-range lookup: `GAME.PAS` declares `ColorNames` for indices 1..7 while `ElementDoorTouch` can compute key index 0. LibZoo's `zoo_color_names[0]` explicitly supplies `Black`, so it fixes that source edge. The exact 58-byte Pascal message contents and behavior in the original shipped ZZT executable have not been verified. Keep this discrepancy open under E2-04-AC003; this probe does not establish full door callback compatibility.
- The frozen inventory remains 54 cases. E2-08-AC003 remains partial, with no integrated replay credit.

## Verification

Command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -DoorSoundOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

- Engine-unit build: exit 0.
- One direct Turbo Pascal 5.5 probe compile/run session: exit 0.
- Full runtime compatibility suite: exit 0.
- Door sound comparator: exit 0; 17/17 cases, 272/272 sound fields, 388/391 contextual fields, with the three message-length differences explicitly recorded above.
- Final focused command exit: 0. This focused run is not a clean-suite rerun and adds no E2-10 credit.
- Direct output `DOORSND.OUT`: 1,099 bytes, SHA-256 `1BDC67BA8A1F73D28D82CB479205193AA4DD4BFAE179BB9AD745E311015A0B86` (ignored build output; hash retained here, file not committed).
- Production harness `oop_movement.wasm`: 189,012 bytes, SHA-256 `0F7E44818C8850BF0CCDBF13F4A74D84194263A0629430FF706847B9979C81F7`.
- Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0; Node v22.19.0; Python 3.13.7.

## Source revisions and hashes

The focused test ran on local commit `ae198b6be0fd5dc4d7e265e1576e2764be3cf4d9`, tree `d4f129e3a7e9c4dc3a25ce6e68096de44dc38545`. The GitHub integration published the checkpoint and then normalized one PowerShell blob to its local Git line endings; remote commit `323291da021ad2bd7febbb4600bbad204329d4bb` has the same tree as the tested local commit. No force push was used.

- Clean reconstructed `ELEMENTS.PAS`: `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`
- Clean reconstructed `GAME.PAS`: `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`
- Production `zoo_elements.c`: `02DB24F38E1EA76383CA0847AFC7D2AD86650FA792999E2691D651EADA030EEF`
- Production `zoo_game.c`: `E5FE39530BF1A080BDB079050CB2C36F0E56BBD4492DD90328D8DCC9A25CC472`
- Probe `DOORPRB.PAS`: `7EF38A9652CF4F114AD70CEE5A9B7041B44320D1847F15F2EF44B3445920CB15`
- Comparator `compare-door-sound.js`: `8D119DD6FF02C33F3900506E5A0FE84344326220F8ACCDE337856D05B8703597`
- Production capture `oop_movement.c`: `F36E72B6F36A977CA4C39428AAE3837DA3F212CDAD4209D23B3154FD8A575FE7`
- Pascal runner `verify.ps1`: `7781EC7B7CD0D6186689F6FAF54DE1CD7B8733E0DE215DB6B65F1CC0E61D0AF9`
- Runtime runner `verify.ps1`: `156BC0A06CF7A14A3AB0CE2E8CDBC9033A852EBDE8F9611DA2B279E416D1A5E7`
