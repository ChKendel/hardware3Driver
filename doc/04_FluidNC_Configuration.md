# 4 Setting up FluidNC: web UI, configuration, Wi-Fi

*Deutsche Fassung: [04_FluidNC_Configuration.de.md](04_FluidNC_Configuration.de.md)*

## 4.1 Upload the web UI and the configuration

🔩 board · power supply (12–24 V) · `index.html.gz` · configuration file
from `firmware/fluidnc-config/`
🔧 computer with browser

Each board gets its own configuration. It defines which axis is on which
connector, how many steps make a millimetre or a degree, and how much
current the motors get. FluidNC calls it `config.yaml` in general; here each
file has its own name, and the setting `Config/Filename` tells the board
which one applies.

| Use | File | `Hostname` |
|---|---|---|
| MakerArm 7M, `base` | `3axis_base_v5.yaml` | `FluidNCBase` |
| MakerArm 7M, `elbow` | `3axis_ellbow_v5.yaml` | `FluidNCEllbow` |
| MakerArm 7M, `hand` | `3axis_hand_v8.yaml` (v7 + `i2c0:` for the accelerometer) | `FluidNCHand` |
| Scara | `firmware/scara_xz.yaml` in <https://github.com/ChKendel/hardwareScara>, uploaded as `config.yaml` | see there |
| own use | copy of `3axis_ellbow_v5.yaml`, adapted (`firmware/fluidnc-config/README.md`) | free |

ℹ️ **Accelerometer:** `3axis_hand_v8.yaml` is `3axis_hand_v7.yaml` plus the
section `i2c0:` (before `start:`, not indented). Usable only with the fork
firmware `v4.0.0-i2c-1` or later (M260/M261, `01_Board.md` §1.6); with unmodified
FluidNC the section is harmless but unused.
```yaml
i2c0:
  sda_pin: gpio.21
  scl_pin: gpio.22
  frequency: 100000
```
There is no file with `i2c0:` for `base` and `elbow` yet. On `base`,
`PWM: enable_pin` uses gpio.22 (SCL); remove the `PWM` section there first.

1. **Get the files onto the computer:** the board's file and
   `index.html.gz`, which `download_fluidnc.sh` put into the folder `flash`.
2. **Connect the board to the power supply** and join its Wi-Fi. The 3.3 V
   of the clip are enough for flashing only; for Wi-Fi the board needs the
   power supply. Remove the clip first. Freshly flashed FluidNC opens its
   own Wi-Fi named "FluidNC"; in the browser it is then reachable at
   `http://192.168.0.1` (FluidNC default).
3. **Upload the web UI:** right after flashing the board shows only a plain
   upload page. Upload `index.html.gz` there and reload the page: the UI
   "ESP3D for FluidNC" appears.
4. **Upload the configuration:** choose the tab **FluidNC**, click the green
   folder icon, upload the file with "Upload files". It then appears in the
   list. "Close".
5. **Enter the settings:** in the same tab under "Flash Settings" set
   `Hostname` and `Config/Filename` as in the table, each with "Set".
6. **Restart** (reset or `$Bye`) and watch the console for error messages.

⚠️ **Each file on its board.** With the configuration of `hand` on the board
`base` the motors move the wrong distance and in the wrong direction.

⚠️ **Leave homing and limit pins in the files.** The `homing` sections and
the `limit_all_pin` entries must be set even if nothing is connected to them;
otherwise the software does not run correctly.

✅ After the restart the board reports no errors reading the configuration;
`$CD` shows its own file.

## 4.2 Set up Wi-Fi and fix the address

1. **Enter the Wi-Fi,** in the console or in the terminal of the web UI
   (commands per FluidNC wiki):
   ```
   $Sta/SSID=MyWifi
   $Sta/Password=MyPassword
   $WiFi/Mode=STA>AP
   $Bye
   ```
2. **Fixed address:** reserve an address for each board in the router, or
   set a static one in the board.
3. **Write the address down,** on the board's label.
4. **Open in the browser:** `http://<address>`; the FluidNC web UI appears.

ℹ️ Host software running in a container may not resolve names such as
`fluidncbase.local`; it needs fixed numeric addresses.

✅ Board reachable in the browser at its fixed address.

## 4.3 Test run

1. Motor on the connector of the axis, power supply on, open the console of
   the web UI.
2. `$X` (clear the alarm after start-up), then `G91 G1 x10 F300`: the shaft
   turns a bit and stops. Back with `G91 G1 x-10 F300`. Repeat for `y` and
   `z`; power supply off before moving the motor to another connector.
3. `run_amps` per axis never above the motor's rated current; after 10 min
   of turning the motor housing must still be touchable.

⚠️ Never plug or unplug motor cables under power; a TMC2209 whose motor is
disconnected while running can burn out.

## 4.4 Configuration per use: what to adapt

| Entry | Meaning | Arm `base` x / y / z | Arm `elbow` x | Arm `hand` x / y / z |
|---|---|---|---|---|
| `steps_per_mm` | steps per unit (on the arm per degree, except the carriage per mm) | 102 / 530 / 470 | 221.8 | 248.888 / 32.8 / 248.888 |
| `max_rate_mm_per_min` | maximum speed | 15000 / 2200 / 8000 | 20000 | 20000 / 15000 / 20000 |
| `acceleration_mm_per_sec2` | acceleration | 1000 / 220 / 300 | 1500 | 1500 / 100 / 1500 |
| `run_amps` | motor current (A) | 1.2 / 0.8 / 0.9 | 1.2 | 1.4 / 1.4 / 1.4 |
| `hold_amps` | holding current (A) | 0.1 / 0.1 / 0.15 | 0.2 | 0.8 / 0.8 / 0.8 |
| `microsteps` | microsteps | 16 / 32 / 16 | 32 | 32 / 4 / 32 |
| `direction_pin` `:low`/`:high` | direction of rotation | | | |

On `base`, y and z (NEMA 23 on external SERVO57) still carry a `tmc_2209`
section; the current there has no effect when the driver is not fitted or
not connected to the motor. The working current of the SERVO57 is set on the
driver (shoulder 3.2 A, elbow 2.4–2.8 A).

The Scara (two NEMA 14 pancake motors, ratio 14, 32 microsteps) uses
248.888 steps per degree on X and Z; its file is in the hardwareScara
repository.

A board running in another device needs its own file; the GPIO assignment
(`step_pin`, `direction_pin`, `disable_pin`, `uart1`) stays, because the PCB
dictates it (`01_Board.md` §1.3).
