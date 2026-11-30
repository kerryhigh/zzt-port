# E2-01 source mapping: SOUNDS.PAS routines

**Result:** all 11 frozen `SOUNDS.PAS` routine records now have a shared-engine mapping or an explicit adapter exclusion. This is an inventory/source-mapping checkpoint, not closure of E2-01 or E2-08. No acceptance IDs changed and no emulator or test suite was run for this initial mapping record; the direct evidence below was reused from earlier verification. The later direct `SoundClearQueue` differential is recorded separately in [`2026-11-30-e2-08-sound-clear-queue.md`](2026-11-30-e2-08-sound-clear-queue.md).

## Mapping inventory

| Pascal routine | Shared implementation or exclusion | Evidence and limit |
|---|---|---|
| `AdvanceInput` | `zoo_sound_parse` input-position loop | DP through the `#PLAY` paths in `OOPPLAY.PAS`; only ordinary note tokens/default duration are directly exercised here. |
| `SoundCheckTimeIntr` | `zoo_has_hsecs_elapsed`; DOS hundredth/TimerTicks source selection is normalized into the shared logical clock | D/DP through the controlled `SOUNDCNT` handoff probe. Pascal selector fields are captured, but production comparison is limited to elapsed result and counter. |
| `SoundClearQueue` | `zoo_sound_clear_queue` | At initial mapping time this was S-only. A later D/DP comparison covers four prior states and 32/32 fields, including selected stale-field preservation; see [the follow-up differential](2026-11-30-e2-08-sound-clear-queue.md). |
| `SoundHasTimeElapsed` | `zoo_has_hsecs_elapsed` | D/DP for seven elapsed-clock boundary cases and six controlled handoff cases; host BIOS sampling latency is not compared. |
| `SoundInitDrumTable` | Static logical drum table in `zoo_sound.c`, consumed by `zoo_default_play_note` | D/DP: all 50 RNG range/value steps and final seed words match; 56 played frequencies match across the four random drums. Startup seed is inferred from compiled output because sampling it before Pascal unit initialization would change the path. |
| `SoundInitFreqTable` | Static note-frequency table and `zoo_default_play_note` in `zoo_sound.c` | D/DP: all 72 playable octave/note frequencies match exactly. The unplayable higher table slots are not part of this differential. |
| `SoundParse` | `zoo_sound_parse` | DP through five `OopExecute #PLAY` cases; supplemental direct Pascal/production parser matrix matches 27/27 cases and 409/409 output-length/byte fields, covering the parser grammar and safe 254-byte boundary. The 128-note overflow case and arbitrary bytes after embedded NUL remain untested. The separate 5,004-input parser regression still uses a JS model and is not direct Pascal evidence. See [SoundParse differential](2026-11-30-e2-08-sound-parse.md). |
| `SoundPlayDrum` | Excluded legacy sound-device/`Delay` adapter. Logical drum selection and frequency vectors are represented by `zoo_sound_tick`/`zoo_default_play_note`; device timing and audible output are outside the shared engine. | S exclusion. The table vector differential is not a claim that the original blocking `SoundPlayDrum` routine or physical output was directly executed and compared. |
| `SoundQueue` | `zoo_sound_queue` | DP: the direct 12-case Pascal matrix matches 634 state/active-buffer fields, including priority replacement/rejection, negative-priority append, trimming, disabled sound, and the strict 254/255-byte boundary. Other producer ordering remains open. |
| `SoundTimerHandler` | `zoo_sound_tick` | DP: eight checkpoints and 24 queue/timer fields match, including the zero-duration byte wrap. DOS interrupt installation and device output are excluded. |
| `SoundUninstall` | Excluded DOS interrupt-vector adapter (`SetIntVec($1C, ...)`) | S exclusion. It contains no shared gameplay or logical sound-state operation. |

## Reused evidence and source identity

- [`2026-11-28-e2-07-sound-timer-state.md`](2026-11-28-e2-07-sound-timer-state.md): direct Pascal sound timer, clock handoff, and elapsed-time comparisons.
- [`2026-11-28-e2-07-sound-drum-rng.md`](2026-11-28-e2-07-sound-drum-rng.md): direct Pascal drum initialization/RNG comparison.
- [`2026-11-29-e2-08-sound-queue-matrix.md`](2026-11-29-e2-08-sound-queue-matrix.md): direct Pascal queue state and byte matrix.
- [`2026-11-29-e2-08-oop-play-producer.md`](2026-11-29-e2-08-oop-play-producer.md): direct Pascal `#PLAY` parser/producer paths.
- [`2026-11-30-e2-08-sound-parse.md`](2026-11-30-e2-08-sound-parse.md): direct Pascal `SoundParse` grammar and safe output-boundary matrix.
- [`2026-11-29-clean-suite-c785d2a.md`](2026-11-29-clean-suite-c785d2a.md): frequency-table comparison and clean-suite context.
- The parser's four production-only checks live in `tools/runtime-compat/sound_parse.c`; they are not counted as compiled-Pascal probes or Pascal/production differentials.

The untouched reference source remains `third_party/reconstruction-of-zzt/SRC/SOUNDS.PAS` (SHA-256 `9a24453f13ea86cf832719f204bef135b41a0fd6fed4c1d80657551516406378`). Production mapping targets `third_party/libzoo/src/libzoo/zoo_sound.c`; its current hash is recorded in `tools/compatibility/latest_verification.json` with this inventory update.

The source inventory enumerator was rerun after updating the mappings:

```text
python tools/compatibility/audit_pascal_routine_inventory.py
exit 0; 11 units, 223 routine records, 326/326 declaration sites matched, no missing or stale locations
```

The current inventory now has 171 routine rows still requiring mapping or explicit exclusion. This count describes source-routine mapping work only; it is separate from the 54 frozen release acceptance cases.

## Remaining compatibility work

- Extend `SoundClearQueue` verification beyond its four selected prior states if other in-scope call contexts expose materially different state behavior.
- Treat the new 27-case `SoundParse` matrix as focused parser evidence; add further parser cases only if a material discrepancy or uncovered frozen requirement is identified. The 128-note overflow and embedded-NUL cases remain unverified.
- Continue producer-wide logical event ordering, duration, and stop-boundary comparisons under E2-08. This mapping does not add sound producer coverage beyond the cited evidence.
- Preserve source-defined logical events while treating physical BIOS clock samples, interrupt timing, sound-device output, and audible waveform equality as environment/device-dependent.
