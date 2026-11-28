# E2-07 input source-path scope map

**Status:** 11/11 frozen source input paths classified. This is source-derived scope evidence (**S**) and reuses the existing direct input/action evidence (**D+DP**); it adds no acceptance case and no probe count.

## Source-to-engine boundary

The reconstructed DOS `InputUpdate` combines two responsibilities: it consumes the buffered key and produces normalized deltas/shift state, while also reading BIOS keyboard, joystick-port, and DOS mouse-driver events. The queue consumer and normalized engine actions are in scope. Physical event acquisition, device detection, configuration, calibration, BIOS modifier polling, and blocking waits are platform input adapters and are excluded from Engine 2.0 device-level equality.

| Frozen source path | Classification | Engine boundary / evidence |
|---|---|---|
| `InputUpdate` (`INPUT.PAS:193`) | Mixed shared-input boundary and adapter | Buffered key consumption maps to `zoo_input_update` / `zoo_input_key_press`; normalized front-end key bytes enter through `zoo_ui_input_key`. Direct `INPUTBUF.PAS` comparison covers 256 queue lengths, 512 transitions, 3,584 fields, and exact residual queue values. AC002 separately compares resulting player and prompt actions. BIOS, joystick, and mouse acquisition remains adapter input. |
| `KeysUpdateModifiers` (`KEYS.PAS:41`) | BIOS keyboard adapter | Reads modifier bits through DOS `Intr($16)`. The gameplay-facing shift action is covered through normalized input/player-action D/DP cases; BIOS scan-state equality is excluded. |
| `InputReadWaitKey` (`INPUT.PAS:384`) | Blocking input adapter | Repeats `InputUpdate` until a physical key is available. The wait/event schedule is adapter behavior; logical prompt and menu decisions use controlled inputs in AC002 and integrated replay. |
| `InputConfigure` (`INPUT.PAS:345`) | DOS console/device configuration adapter | Prompts for keyboard, joystick, or mouse and invokes joystick calibration. Physical selection prompts are excluded; their normalized engine actions are tested separately. |
| `InputInitDevices` (`INPUT.PAS:339`) | Device initialization adapter | Selects DOS joystick/mouse detection paths; no shared gameplay state transition. |
| `InputInitJoystick` (`INPUT.PAS:135`) | Joystick hardware adapter | Captures a physical joystick baseline from port timing. Device presence and readings are environment-dependent. |
| `InputInitMouse` (`INPUT.PAS:329`) | DOS mouse-driver adapter | Calls the DOS mouse interrupt. Its driver response is platform-specific. |
| `InputIsJoystickButtonPressed` (`INPUT.PAS:84`) | Joystick hardware adapter | Reads port `$0201` button bits; physical readings are not portable engine state. |
| `InputJoystickGetCoords` (`INPUT.PAS:89`) | Joystick hardware/PIT adapter | Reads port `$0201` until settled or `(TimerTicks - startTicks) > 3`; retain that source timeout contract, without requiring host-device output or physical latency equality. |
| `InputCalibrateJoystickPosition` (`INPUT.PAS:108`) | Interactive calibration adapter | Polls joystick and keyboard Escape and uses DOS delays; no shared engine state. |
| `InputCalibrateJoystick` (`INPUT.PAS:149`) | Interactive calibration adapter | Coordinates three joystick calibration positions and mutates adapter calibration thresholds/enable state. |

## Direct evidence reused

- `E2-07-AC001`: [`input queue matrix`](2026-11-28-e2-07-input-buffer-matrix.md) directly compares the original `InputUpdate` queue behavior with production: **256/256 lengths, 512/512 transitions, 3,584/3,584 fields**, zero differences.
- `E2-07-AC002`: [`player control actions`](2026-11-28-e2-07-player-control-actions.md) matches **350/350** direct Pascal/production fields across player controls and prompt/lifecycle decisions; integrated F07 pause/resume support is counted only under E2-10.
- `E2-07-AC003`: all **29/29** frozen RNG call sites and the seeded PRNG are direct D/DP covered.
- `E2-07-AC004`: [`timer evidence`](2026-11-28-e2-07-sound-timer-state.md) uses injected BIOS time and logical ticks; the DOS joystick timer is kept as a device-adapter timeout contract rather than a gameplay clock source.

The shared tests use controlled key/action tapes and logical time. They do not use host event delivery or key-repeat timing as a substitute for gameplay ticks. The source inventory now classifies all 11 input paths; the existing parent checklist still keeps simultaneous-action ordering beyond AC002 and the broader multi-cycle normalized-event/player-state matrix open under E2-07/E2-10. AC005 therefore remains partial until that already-listed coverage is accounted for.
