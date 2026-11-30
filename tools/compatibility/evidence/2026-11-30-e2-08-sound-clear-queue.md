# E2-08 AC003: SoundClearQueue state differential

**Result:** focused direct compiled-Pascal and production comparison passed. Four `SoundClearQueue` cases matched all **32/32** captured state fields with zero differences. The adjacent 12-case `SoundQueue` matrix also reran and matched **634/634** fields and **538/538** active buffer bytes. E2-08-AC003 remains partial; this does not add E2-10 fixture credit or close a blocker.

## Cases and observed state

The direct probe invokes the original reconstructed `SOUNDS.PAS::SoundClearQueue` after setting controlled queue state. The production harness calls the actual shared `zoo_sound_clear_queue`. Both capture sound enabled/block flags, priority, playing flag, cursor, duration multiplier/counter, buffer length, and active buffer bytes. The comparator normalizes only the Pascal one-based cursor against LibZoo's zero-based cursor.

| Case | Initial queue state | Fields compared |
|---|---|---:|
| `clear_active` | Enabled, active, priority 6, cursor 3, multiplier 7, counter 19, `ABCDE` | 8 |
| `clear_disabled_blocked` | Disabled and blocked, active, priority -1, cursor 5, multiplier 255, counter 0, `XYZ` | 8 |
| `clear_empty_stale` | Enabled, idle, priority -7, cursor 254, multiplier 255, counter 200, empty buffer | 8 |
| `clear_stale_cursor` | Enabled and blocked, idle, priority 10, cursor 32767, multiplier 33, counter 128, `ABC` | 8 |

All four cases leave `SoundEnabled`, `SoundBlockQueueing`, `SoundCurrentPriority`, `SoundBufferPos`, `SoundDurationMultiplier`, and `SoundDurationCounter` unchanged; they set `SoundIsPlaying` false and the active buffer length to zero. No active bytes remain to compare after the call.

## Instrumentation and scope

`SNDQUEUE.PAS` contains the test setup and calls the original `SoundClearQueue` body unchanged. It calls `SoundUninstall` once before setting cases to restore the DOS timer vector that the `Sounds` unit installed during initialization; this prevents asynchronous ISR mutation while the fixture observes queue fields. `NoSound` is still invoked by the original Pascal routine. The production harness attaches a capture callback, calls the shared clear routine, and captures logical state; it does not compare device output or audible behavior.

The tested production source `zoo_sound.c` is unchanged at LibZoo overlay commit `e5d2fe7301828a360e467e20ffd88b6c759db5f5` (SHA-256 `95f8ad506c91cc0ccd115949f05c6bde6ab9efc2840efad5e85d141c710cd3d3`). The new cases cover preservation from the selected prior states only; gameplay-wide clear callers and sound-device output remain outside this focused differential.

## Reproduction and tool identities

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -SoundQueueOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Exit code: **0**. The command compiled and ran the direct Pascal fixture, rebuilt and passed `tools/runtime-compat/verify.ps1`, then ran `compare-sound-queue.js` against the production WASM harness.

| Item | Identity |
|---|---|
| Turbo Pascal 5.5 `TPC.EXE` | SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909` |
| DOSBox-X | 2022.09.0; SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6` |
| Node.js | `v22.19.0` |
| `SNDQUEUE.PAS` | SHA-256 `03C2692DB5FBEDCE170450A0236C0042050448E374394F27578A639E7D52057B` |
| `compare-sound-queue.js` | SHA-256 `CE0B87EF4D10997E7734D62BA6B17E0E8CCD4D8B7729DD4A93314801EDA05C5C` |
| `sound_tick.c` | SHA-256 `7A579C23200DC3828492BA234F6C9291AE63DF685F0DC52627BCB25EB28E6BDB` |
| `sound_tick.wasm` | 8,983 bytes; SHA-256 `E554BB008FE9955CFBD5D0A03039739867DB852BC125692852ECC2612088D8BB` |
| `SNDQUE.OUT` | 2,462 bytes; SHA-256 `7ED2FCC0D23DFA91DF07614A12B1135EC8690452C2FEF729209A396021B75414` |

The compiled output and WASM stay in ignored `build/` staging. No frozen acceptance identifier changed; no full clean Pascal suite or integrated fixture was credited by this focused run.
