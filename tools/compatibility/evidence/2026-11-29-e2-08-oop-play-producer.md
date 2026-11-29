# E2-08-AC003: ZZT-OOP PLAY sound producer

**Result:** direct compiled-Pascal and production D/DP comparison passed. **AC003 remains partial.** This focused probe adds no new acceptance ID and no E2-10 fixture credit.

## Scope and cases

The direct Turbo Pascal 5.5 fixture invokes the original `OopExecute` command dispatcher with deterministic `#PLAY` scripts. The production harness invokes LibZoo's actual `zoo_oop_execute`, which reaches `TOK_INS_PLAY`, `zoo_sound_parse`, and `zoo_sound_queue`. It compares the resulting object position/cycle, priority, playing state, normalized buffer cursor, duration counter, queue length, queue flags, and each active queue byte.

| Case | Initial state and source path |
|---|---|
| `single_tune` | `#PLAY CDE`, followed by `#CYCLE 7` and `#END`. |
| `empty_tune` | Empty `#PLAY` followed by `#CYCLE 7` and `#END`; the queue remains idle. |
| `sequential_tunes` | `#PLAY CDE` then `#PLAY GHI`, followed by `#CYCLE 9`; the second request appends. |
| `active_queue_trim` | Existing priority-4 playing queue has cursor 3 and duration 6; `#PLAY GHI` trims consumed bytes before appending. |
| `blocked_queue` | `SoundBlockQueueing` is set before `#PLAY CDE`; the queue remains unchanged. |

All five cases matched. The comparator matched **72/72 state and active-queue fields**, including **22/22 active queue bytes**, with zero unexplained differences. Pascal's one-based cursor is normalized to LibZoo's zero-based field and back for comparison; no other state is normalized.

## Reproduction and result

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -SoundPlayOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Direct Pascal invocation in the runner's DOSBox-X session:

```text
TPC.EXE /B /EBIN /ISRC /USRC OOPPLAY.PAS > OOPPLAY.LOG
BIN\OOPPLAY.EXE
```

Direct compilation/execution, the full runtime compatibility suite, and the D/DP comparator each exited 0. This focused command does not run the complete clean Pascal suite. The output `OOPPLAY.OUT` is 169 bytes with SHA-256 `E4FC8E0821E4C20566A088349EAC2022B0083D9FDDF955C1284C711AA8C22F79`.

## Oracle controls and harness correction

The runner builds and executes the untouched reconstructed `OOP.PAS::OopExecute` and `SOUNDS.PAS::SoundQueue` from an ignored staging copy. It does not instrument or alter reference gameplay semantics. The fixture sets the initial sound queue fields and feeds fixed script bytes; it does not run timer ticks or a sound device. The shared production OOP and sound routines remain unmodified.

The first focused attempt exposed that the WASM OOP harness resolved `memmove` as a no-op import. That made the active-queue trim case invalid. The harness now contains an overlap-safe `memmove` implementation, matching the already-defined helper used in the sound-tick harness. After rebuilding, the direct comparison passed. This was a test-harness correction, not a LibZoo behavior change.

The result directly verifies the OOP `#PLAY` producer's queue-state behavior for these five paths. It does not cover every gameplay sound producer, logical frequency/timer progression, stop boundaries, normal stat-order aggregation, or physical sound output. Those AC003 requirements remain open.

## Source, output, and tool identities

| Item | SHA-256 / identity |
|---|---|
| Clean reconstructed `OOP.PAS` | `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50` |
| Clean reconstructed `SOUNDS.PAS` | `9A24453F13EA86CF832719F204BEF135B41A0FD6FED4C1D80657551516406378` |
| Production `zoo_oop.c` | `AC9635F6EE226D8E685E0FB581F474189C08A6761C3306878015585BBF8AFA1C` |
| Production `zoo_sound.c` | `95F8AD506C91CC0CCD115949F05C6BDE6AB9EFC2840EFAD5E85D141C710CD3D3` |
| `OOPPLAY.PAS` | `41A20D85AC1A85AD7479A00ECE3FB2D7B9B79216D014659664DD4D7F15C756F3` |
| `compare-oop-play.js` | `DD30A36E6D679A000A368AC2FFC156F02D44D0C854A33BF14C53A6549BE99E77` |
| OOP WASM harness `oop_label.c` | `D4AB3C6E1846140F686A9BC3B35B4E4FE9B90E02E066FD6C908C9E700D770CF4` |
| `OOPPLAY.OUT` | 169 bytes; `E4FC8E0821E4C20566A088349EAC2022B0083D9FDDF955C1284C711AA8C22F79` |
| `oop_label.wasm` | 61,555 bytes; `C3D220295A14E18028E276CE1BD71772C9344574F474F2990767BAD5CF7F4F26` |
| Turbo Pascal | Borland Turbo Pascal 5.5; `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909` |
| DOSBox-X | File version `2022.09.0`; SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6` |
| Node.js / Pascal WASM compiler | Node.js `v22.19.0`; Android NDK `27.2.12479018` Clang `18.0.3` |

Tested local code commit: `5a6db5192119397a4c860c99204de53a672ce109` (tree `58da8607345381dea314f0bc175d30f79c5f227a`). Published mirror: [`383af6e6101ebf81ad95f136e07af5454f662da2`](https://github.com/kerryhigh/zzt-port/commit/383af6e6101ebf81ad95f136e07af5454f662da2), same tree. The initial frozen inventory remains 54 cases; AC003 remains partial.
