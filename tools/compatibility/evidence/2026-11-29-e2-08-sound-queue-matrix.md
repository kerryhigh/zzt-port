# E2-08-AC003: SoundQueue state and byte matrix

**Result:** focused direct compiled-Pascal and production D/DP comparison passed. **AC003 remains partial.** No new acceptance case or E2-10 fixture credit is claimed.

## Scope and cases

The staged Turbo Pascal 5.5 program calls the original `SOUNDS.PAS::SoundQueue` after setting its global queue state to deterministic values. The production harness calls the actual `zoo_sound_queue` implementation in `third_party/libzoo/src/libzoo/zoo_sound.c`. The comparator checks each resulting queue-state field and every active buffer byte. It maps only the Pascal one-based `SoundBufferPos` to LibZoo's zero-based cursor before the production call and back to the Pascal-visible one-based value for comparison.

The 12 direct cases are:

| Case | Source behavior selected |
|---|---|
| `blocked_idle` | `SoundBlockQueueing` rejects an otherwise idle queue request without changing state. |
| `idle_minus1` | An idle queue accepts priority -1 as a new queue and resets the cursor/counter. |
| `equal_preempt` | Equal nonnegative priority replaces the active pattern. |
| `higher_preempt` | Higher priority replaces the active pattern. |
| `lower_reject` | Lower priority leaves the active pattern and counters unchanged. |
| `append_trim` | Priority -1 trims already-consumed bytes, appends incoming bytes, resets the cursor, and preserves the duration counter. |
| `append_254` | A 253-byte remaining pattern plus one incoming byte is accepted because the result is below 255 bytes. |
| `append_255_block` | A 254-byte remaining pattern plus one incoming byte is rejected by the strict `< 255` test after the consumed prefix is trimmed. |
| `negative_append` | Priority -2 follows the append branch when it compares above the current -5 priority; the current priority remains -5. |
| `minus1_overrides_priority` | Priority -1 appends through its special acceptance rule even when current priority is 10. |
| `idle_minus2` | An idle queue accepts another negative priority as a new pattern. |
| `disabled_empty_append` | With sound disabled, queueing still runs; an empty priority -1 append trims the consumed prefix and leaves the remaining pattern. |

The matrix compared enabled/block flags, current priority, playing state, one-based cursor, duration multiplier/counter, buffer length, and active buffer bytes. It matched **12/12 cases**, **634/634 fields**, and **538/538 active buffer bytes**, with zero unexplained differences.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -SoundQueueOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Direct Pascal invocation in the runner's DOSBox-X session:

```text
TPC.EXE /B /EBIN /ISRC /USRC SNDQUEUE.PAS > SNDQUEUE.LOG
BIN\SNDQUEUE.EXE
```

The focused runner executed the direct Pascal compile/run, the runtime compatibility suite, and the D/DP comparator; each exited 0. The full Pascal compatibility suite is not part of this focused command.

## Instrumentation and limits

The runner copies the reconstructed Pascal units into ignored `build/pascal-compat-sound-queue` staging. `SNDQUEUE.PAS` changes only the test fixture's initial global state and then invokes the original `SoundQueue` implementation unchanged. The production harness initializes a deterministic `zoo_sound_state`, assigns equivalent fields, and calls actual `zoo_sound_queue`; its byte capture includes active buffer contents only. No frontend sound device or output timing is involved.

This proves the queue routine's tested acceptance, replacement, trimming, and append-limit paths. It does not establish logical frequency/timer events for every gameplay producer, producer ordering under normal stat iteration, or sound-device output. Existing direct note-frequency and timer probes remain separate evidence; AC003 stays partial until every in-scope source producer has the required logical-event comparison.

## Source, output, and tool identities

| Item | SHA-256 / identity |
|---|---|
| Clean reconstructed `SOUNDS.PAS` | `9A24453F13EA86CF832719F204BEF135B41A0FD6FED4C1D80657551516406378` |
| Clean production `zoo_sound.c` | `95F8AD506C91CC0CCD115949F05C6BDE6AB9EFC2840EFAD5E85D141C710CD3D3` |
| `SNDQUEUE.PAS` | `655ECEDA6D46F2B3D09A289976D62720DCD6BA16B10B493DAC54DFF2387A2921` |
| `compare-sound-queue.js` | `33FDA367DA2E54F314C5969A62BC70A023E59D6C4E995B54537013FA4A12CFEA` |
| `sound_tick.c` | `E140B0904CC8F323F5A42A0D02F43F2476FA1E7DB14E7622E4A60E049187EEC5` |
| Pascal runner | `0432C8549C294D8739B794154B92B05377B96822F4C687153A37F1203A583A5F` |
| Runtime runner | `4EBA2A10E234984E1F2F94149D4DD6FE6ACA788DBD52E7D21DF43A0990CF6578` |
| `SNDQUE.OUT` | 2,302 bytes; `ECBDF640C1D49E16771EF6844AA50917CFB08743DBCC51143E3F7698136FB919` |
| `sound_tick.wasm` | 8,017 bytes; `3B8316A6BF7BCF659AB405CAE83203309B145FE6B3EC54FD2E58820EBCA45755` |
| Turbo Pascal | Borland Turbo Pascal 5.5; `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909` |
| DOSBox-X | File version `2022.09.0`; SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6` |
| Node.js / Pascal WASM compiler | Node.js `v22.19.0`; Android NDK `27.2.12479018` Clang `18.0.3` |

Tested local source commit: `b497d1901d005b0a19ce76c2ee933537bdbcc352` (tree `5febea2df4747dcc53eae16f5e8ca769473372a3`). Published mirror: [`02a211f2447b08002d07a403c9dc186427982d5a`](https://github.com/kerryhigh/zzt-port/commit/02a211f2447b08002d07a403c9dc186427982d5a), same tree. The frozen 54-case inventory is unchanged and E2-08-AC003 remains partial.
