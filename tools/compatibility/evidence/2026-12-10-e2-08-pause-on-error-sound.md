# E2-08 `PauseOnError` sound producer

## Result

The sole editor-only `SoundQueue` callsite is now verified as a sound producer through the shared sound APIs. The full editor refusal flow is not implemented in LibZoo and is not claimed by this evidence.

- Direct compiled-Pascal source: `GAME.PAS::PauseOnError` queues `SoundQueue(1, SoundParse('s004x114x9'))` before its original `Delay(2000)`.
- Probe: `tools/pascal-compat/PAUSERR.PAS` calls the unchanged `PauseOnError` routine. Before the call, it invokes `SoundUninstall`, which restores the pre-probe DOS timer vector so periodic sound interrupts cannot advance the queue during the real two-second delay. The call and delay remain unchanged.
- Direct output: `tools/pascal-compat/oracle-outputs/PAUSERR.OUT`; 73 LF-normalized bytes, SHA-256 `d66af1b414c540b436cf4e6407a72be8d7a7399c4d403b103a4b6d8000cf753b`. Two fresh DOSBox-X runs emitted byte-identical raw output (74 bytes; SHA-256 `3330119732ce7d874d130d93920d005986d25dfb2617cd80eed1ae7a118d10c0`).
- Production differential: `compare-pause-on-error.js` invokes the shared production `zoo_sound_parse_n` and `zoo_sound_queue` APIs on the exact source literal and priority. It matches all eight logical queue-state fields and all 18 parsed sound bytes: 26/26 values.
- The comparison excludes the editor refusal screen/control flow, elapsed wall time, timer cadence, and physical sound output. Those are not represented by this shared engine sound-producer comparison.

## Reproduction

With Turbo Pascal 5.5 configured at `build/pascal-compat-run/Z` and DOSBox-X 2022.09.0 available at `C:\DOSBox-X\dosbox-x.exe`:

```powershell
& '.\tools\pascal-compat\verify.ps1' `
  -PauseOnErrorOnly `
  -PascalToolchain 'build\pascal-compat-run\Z' `
  -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The probe compiles the reference caller, runs it in two fresh DOSBox-X processes, compares those captures, runs `tools/runtime-compat/verify.ps1`, and compares the queue state and bytes against the shared LibZoo sound APIs.

## Compatibility boundary

`PauseOnError` is reached by the original editor’s refusal path. LibZoo has no matching editor refusal caller; only the shared parsed sound event is compared here. The source callsite inventory therefore records D+DP evidence for the sound-producer effect while leaving UI and delay-flow parity outside that evidence claim.
