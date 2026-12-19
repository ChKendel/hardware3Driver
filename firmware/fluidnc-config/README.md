# firmware/fluidnc-config: configuration per use

*Deutsche Fassung: [README.de.md](README.de.md)*

The files describe the three boards of the MakerArm 7M, as read from the
boards. How a file gets onto the board: `../../doc/04_FluidNC_Configuration.md`.
The configuration of the Scara (one board, axes X and Z) is in its own
repository: `firmware/scara_xz.yaml` in
<https://github.com/ChKendel/hardwareScara>.

| File | Use | Axes | Notes |
|---|---|---|---|
| `3axis_base_v5.yaml` | arm, board `base` on the carriage | x NEMA 17 (carriage), y NEMA 23 shoulder, z NEMA 23 elbow | y and z go as step/dir to external MKS SERVO57 drivers; `shared_stepper_disable_pin` gpio.13; `probe` and `PWM` left over from the FluidNC example |
| `3axis_ellbow_v5.yaml` | arm, board `elbow` in the elbow | x NEMA 14 (forearm rotation a); y, z unused | separate `disable_pin` per motor |
| `3axis_hand_v7.yaml` | arm, board `hand` in the forearm | x bend b, y hand rotation c, z gripper e (NEMA 14) | like elbow, other step counts and currents |
| `3axis_hand_v8.yaml` | like v7, on the board `hand` since 2026-11-27 | like v7 | v7 + section `i2c0:` (gpio.21/22, 100 kHz) for the accelerometer; useful only with the fork firmware `v4.0.0-i2c-1` or later (M260/M261), harmless otherwise |

## What all three have in common (pin assignment of the board)

Read from the files; they describe the same PCB. The GPIOs that are identical
in all three files are hard-wired. What appears in one file only may be left
over from the FluidNC example "ESP32 Dev Controller V4"; the schematic
decides (`../../doc/01_Board.md`).

| Function | GPIO | In all three files |
|---|---|---|
| TMC2209 UART, TX (ESP32 → driver) | gpio.10 | yes (`uart1.txd_pin`) |
| TMC2209 UART, RX | gpio.9 | yes (`uart1.rxd_pin`) |
| TMC2209 addresses | 0, 1, 2 for x, y, z | yes (`addr`) |
| Motor x: step / dir | gpio.12 / gpio.14 | yes |
| Motor y: step / dir | gpio.26 / gpio.15 | yes |
| Motor z: step / dir | gpio.27 / gpio.33 | yes |
| Driver enable, shared | gpio.13 (low) | base: `shared_stepper_disable_pin`; elbow/hand: as `disable_pin` of motor y. Per KiCad gpio.13 is only the enable of TMC2209 y (net "EnnY") |
| Driver enable, separate | x gpio.25, z gpio.2 | elbow/hand only; KiCad: "EnnX", "EnnZ" |
| Limit switch inputs | elbow/hand: gpio.18, 19, 32 (`high:pu`); base: gpio.4, 16 (`low:pu`) | no, different. KiCad: gpio.18/19/32 are the DIAG outputs of the TMC2209 x/y/z (sensorless homing, on hand y with `stallguard: 9`); gpio.16 is a test point, gpio.4 not brought out |
| `probe` | gpio.32 | base only |
| `PWM` spindle output / enable | gpio.2 / gpio.22 | base only (left over from the example; on hand gpio.2 is the enable of z) |
| `r_sense_ohms` | 0.10 | yes |
| `stepping.engine` | RMT | yes |

Notes:

- gpio.9 and gpio.10 are the flash lines SD2/SD3 of the ESP32-WROOM-32. They
  are free only when the flash runs in DIO mode, not QIO. The flash scripts
  write with `--flash_mode dio`. KiCad confirms: both pins go to the UART of
  the TMC2209.
- The files contain no Wi-Fi credentials; those are in the board's flash
  (`$Sta/SSID`, `$Sta/Password`).
- `homing` and `limit_all_pin` stay set, even without limit switches.

## Own use

For a board outside the arm: copy `3axis_ellbow_v5.yaml` (the simplest of
the three), adapt `steps_per_mm`, `max_rate_mm_per_min`,
`acceleration_mm_per_sec2` and `run_amps` per axis, upload the file under
your own name and set `Config/Filename`. `run_amps` never above the motor's
rated current; the TMC2209 on this board are set to 1.4 A at most (highest
value in the three files; the thermal limit of the board has not been
characterised, `../../doc/01_Board.md`).
