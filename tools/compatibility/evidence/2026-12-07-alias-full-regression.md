# Full compatibility regression after the nil-alias fix

The complete reused-stage Pascal/production regression passed at local source checkpoint `7ad930f906f48bb5ea95d69b95c626ae91ef87d1`, tree `24d1e00ad2837651a26b740b6be88f748192e801`, published through the connected GitHub integration as [`7b5271d51b4f6e0e6c89a133537f71226d91985d`](https://github.com/kerryhigh/zzt-port/commit/7b5271d51b4f6e0e6c89a133537f71226d91985d). The runner exited **0**, reporting **183 direct Pascal sessions** (73 standard plus 110 standalone/fixture sessions). It completed the previously configured 89 direct comparison paths plus the newly added nil-alias comparison, and the runtime and serializer suites passed.

All ten existing integrated gameplay fixtures passed: **238 checkpoints, 824,821 comparable state fields, and 169 logical-cycle checkpoints**. This includes the existing classification of the F05/F08 identical-value redraw difference and the documented exclusions for uninitialized or process-pointer bytes. The new nil-alias comparator matched **16/16 state fields**. No new integrated fixture or acceptance case was added.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The generated local log SHA-256 is `098b5afe264136f0e21f0a724e9a170828e01d13f3b793311c818fd05c4cf1c2`; it is a build artifact and is not distributed. The run used Turbo Pascal 5.5, DOSBox-X 2022.09.0, Node v22.19.0, Python 3.13.7, and Android NDK 27.2.12479018 / Clang 18.0.3. The reference source hash manifest remains [`reference_source_hashes.sha256`](../reference_source_hashes.sha256).

This reused-stage run is evidence for the tested paths, not the E2-11 fresh-staging release gate. After it completed, a separate non-nil zero-length pointer probe exposed another real mismatch; see [non-nil alias investigation](2026-12-07-e2-02-negative-nonnull-alias.md). That new probe was not part of this full run, so the full run's success does not resolve the later-discovered mismatch.
