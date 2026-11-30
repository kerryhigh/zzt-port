# E2-04 Monitor tick callback matrix

Date: 2026-11-30  
Result: **passed: all 28 compiled-Pascal callback cases and all 84 logged output fields are checked by the production callback harness**

## Direct Pascal evidence and production comparison

The untouched `MONPRB.PAS` probe invokes the original `ElementMonitorTick` callback for all 28 direct key/flag cases: each listed exit key in lower and upper case where applicable, non-exit keys including CP437 byte 200, and a preexisting exit request. It records the key, resulting `GamePlayExitRequested` flag, and retained `InputKeyPressed` byte. Its output is pinned by the clean Turbo Pascal 5.5 suite as 278 bytes with SHA-256 `b539a426411a706ad4b18f729eb8473fbeed83f8f275e7a674fabd542366ad51`.

The production runtime harness now carries the same 28 cases and per-case expected exit flag from `MONPRB.OUT`. It calls the actual shared `zoo_e_monitor_tick` callback and checks both the resulting exit flag and that the key remains unconsumed for every case. Thus the three logged output columns (input key, exit flag, retained key) match all 84 direct-Pascal fields. The broader runtime tests also exercise input buffering, lowercase UI key normalization, sticky exit state, and arrow mapping. The focused production runtime suite exited 0; the rebuilt monitor harness is 2,763 bytes with SHA-256 `37d7ed3a9e053c1fc3ecd5a9cbe298a6beb463b56f15f22930730e43d986337e`.

The Pascal output is reused from clean source revision `c785d2a46b359879cbfacc6fda45af4d128beb6d` (tree `721abc67c9a72ab61b63a7417ff33090bd38416f`). The `MONPRB.PAS` blob is `8610fde3097057d5c45a9e59f11bb029dbcbb53f` at that revision and in the current source tree. No Pascal gameplay code or probe semantics were changed. The direct production comparison uses the compiled-Pascal output pins as expected fields; it is not an integrated replay fixture.

## Scope and inventory mapping

The original routine is `ElementMonitorTick` at `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS:1497`; its single true/false membership branch is at line 1499. The shared production callback is `zoo_e_monitor_tick` at `third_party/libzoo/src/libzoo/zoo_elements.c:1667`. The element table assigns the callback to Monitor at `ELEMENTS.PAS:1558`.

This maps D+DP+P evidence to the existing routine, callback, and branch inventory rows. No acceptance IDs or denominators changed. The callback row's bounded cases pass, while E2-04 remains open because other callbacks, interactions, and integrated coverage remain required.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
```

The direct Pascal output was reused from the recorded clean suite; it was not recompiled for this focused production test. Toolchain record: Borland Turbo Pascal 5.5 and DOSBox-X 2026.10.01 for the pinned direct output; Node v22.19.0 and the configured Android NDK/Clang toolchain for the production runtime harness.
