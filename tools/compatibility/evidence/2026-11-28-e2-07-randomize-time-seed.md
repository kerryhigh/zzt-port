# E2-07-AC003: Turbo Pascal Randomize DOS-time seed

**Result: passed.** AC003 is complete; the 54-case acceptance inventory is unchanged. E2-07 remains open because AC004 and AC005 still require timer-path and aggregate input/RNG verification.

## Direct compiled-Pascal probe

`RANDTIM.PAS` calls the original Turbo Pascal 5.5 `Randomize` routine after setting ten DOS guest clock inputs with the `Dos.SetTime` service. It captures `GetTime` immediately before and after each call, then records both 16-bit words of `RandSeed`. It does not modify the reconstructed Pascal source, replace `Randomize`, or alter a gameplay routine. The only deterministic intervention is the DOS guest time input; it does not change the host clock.

The ten requested times cover zero, midnight, distinct hours/minutes/seconds, adjacent hundredths, and the day/second boundary. DOSBox-X quantized two pairs of requested hundredths to the same observed guest time, producing 8 distinct resulting seeds from the 10 cases. The comparator does not assume every requested 10 ms step is representable. Instead, for each case it checks that the compiled Pascal seed equals the production time-to-seed conversion for a DOS time observed between the pre-call and post-call captures. The observed before/after interval was at most 10 hundredths; each captured time was within 50 hundredths of its requested control value.

All **10/10** compiled-Pascal `RandSeed` values matched the shared production conversion; all **20/20** seed words matched and there were zero differences. The generated `RNDMTIME.OUT` is 433 bytes, SHA-256 `9AC44C8D5901C80306B88913FD6DFCEC02E80E5005FF97F8EE1368D6886FFF93`. It is ignored build output and is not committed.

## Production comparison and scope

The comparator calls `rng_vector_seed_from_dos_time`, a test export that directly invokes the shared `zoo_random_seed_from_dos_time` helper used by `zoo.c::zoo_randomize_seed`. It compares the compiled Pascal `RandSeed` with that production helper for each time value in the measured before/after interval. The production `Randomize` call remains the original compiler routine.

Evidence class: **D+DP+S**. D is the compiled Turbo Pascal `Randomize` call. DP compares its resulting seed with the production time-to-seed helper. S records the startup call at `third_party/reconstruction-of-zzt/SRC/ZZT.PAS:146` and the production local-clock adapter. The contract does not require an identical instant from independently sampled DOSBox and host clocks; it requires the same seed mapping for the time fields supplied to the engine. DOSBox-X hundredth quantization is therefore recorded as environment behavior, not a seed mismatch.

The new probe and comparator are registered under the existing E2-07-AC003 case. No new mandatory acceptance case was added.

## Clean verification

The clean Turbo Pascal 5.5 / DOSBox-X 2026.10.01 run exited 0 with **158 direct Pascal sessions** (61 standard, 97 standalone), **83/83 configured direct Pascal-to-production comparisons**, and F01–F10 at **238 checkpoints, 824,821 state fields, and 169 logical cycles**. There were zero unexplained comparable mismatches. Node.js was v22.19.0. DOSBox-X executable SHA-256: `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'
```

Tested local source commit: `841c7aea4759789c5c7e9972574a4870450537c6`, tree `18fe9e1aa0541fa6418badc2bcc616a1fbba01db`. The untouched `GAME.PAS` reference hash remains `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`. Turbo Pascal binaries remain external and are not redistributed.
