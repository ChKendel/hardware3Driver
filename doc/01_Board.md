# 1 The board: specifications, pin assignment, variants

*Deutsche Fassung: [01_Board.de.md](01_Board.de.md)*

Status 2026-12-01. Sources: the KiCad project in `hardware/kicad/` ("KiCad"),
the FluidNC configurations in `firmware/fluidnc-config/` ("config"),
measurements on the board, and statements of the author.

## 1.1 What it is

A controller board for three stepper motors: ESP32 with FluidNC, three
TMC2209 in UART mode, 12–24 V supply with a step-down regulator for the
logic, small enough to fit inside the joints of a robot arm. Electrically it
is a standard FluidNC board (board type "ESP32 Dev Controller V4"), plus three
things a standard board usually lacks:

- an **I2C interface to the outside**,
- an **optional solder-on step/direction header** for two of the three
  motors, for external closed-loop drivers such as MKS SERVO57C/57D,
- a **LIS2DH12 accelerometer** (3-axis, STMicroelectronics) on the board,
  not read by unmodified FluidNC (§1.6).

No USB connector: the board is flashed through six pads on the back with a
pogo-pin clip (`03_Flashing.md`).

![The board, still in the manufacturer's panel rails](images/hardware3Driver_board.jpg)

*The board as delivered by JLCPCB (order Y116), still in the panel rails: ESP32 module on the left, the three TMC2209 with the motor connectors on the right.*

The board is used in two devices:

| Device | Boards | Use |
|---|---|---|
| MakerArm 7M (7-axis robot arm) | 3: `base` on the carriage, `elbow` in the elbow, `hand` in the forearm | `base` drives shoulder and elbow through the step/dir header and external MKS SERVO57 drivers |
| Scara (<https://github.com/ChKendel/hardwareScara>) | 1 in the base | axes X (upper arm) and Z (forearm); Y free; 12 V from a USB-C PD trigger board |

![Back of the board with the six programming pads](images/02_kontakte.jpg)

*Back of the board, still in the panel. On the left the six pads for the
clip, from the top: IO0, EN, TX, RX, GND, 3.3 V.*

## 1.2 Specifications

| Item | Value | Source |
|---|---|---|
| PCB size (mm) | 59 × 29 | KiCad (Edge.Cuts) |
| Layers, thickness | 4 layers (F.Cu, In1, In2, B.Cu), 1.6 mm, drills from 0.2 mm | KiCad, Gerber |
| Assembly | top side by machine (JLCPCB); bottom side only test points, programming pads and the step/dir option, soldered by hand | KiCad, order Y116 |
| ESP32 module | ESP32-WROOM-32D (U1, LCSC C529577) | KiCad |
| Flash mode | DIO, 80 MHz, 4 MB (release firmware) | `firmware/flash/upload.sh` |
| Axes per board | 3 | config |
| Drivers | 3 × TMC2209, UART mode (addresses 0, 1, 2 on one UART) | config |
| Microsteps | per axis in the configuration; 4, 16 and 32 in use | config |
| `r_sense_ohms` | 0.10 Ω | config |
| Motor current per axis | up to 1.4 A (`run_amps`) in the configurations; the thermal limit of the board has not been characterised (thermal image `images/hardware3Driver_waermebild.png` shows 43.9 °C, conditions not recorded) | config |
| Supply (V) | **24 V** in the MakerArm 7M (Mean Well LRS-150-24), **12 V** in the Scara (USB-C PD). **29 V at most**: limit of the TMC2209. The net is still called "36V" in KiCad (originally planned for 36 V), the test point "29V" | author, KiCad |
| Logic supply | 3.3 V for ESP32 and sensor; XL1509-3.3 step-down regulator (U5) with inductor L1 | KiCad |
| Supply for flashing | 3.3 V through the clip is enough; Wi-Fi needs the power supply | author |
| USB with auto-reset | no; programming pads IO0, EN, TX, RX, GND, 3.3 V | photo, scripts |
| I2C to the outside | yes: pads J16 (3.3 V, SDA, SCL, GND), same bus as the accelerometer, gpio.21/22, 3.3 kΩ pull-ups on the board (R38, R39), 3.3 V level | KiCad, author |
| Accelerometer | **LIS2DH12** (U3, LCSC C110926 = LIS2DH12TR; the value in the schematic reads "LIS2HH12" by mistake), register-compatible with the LIS3DH, I2C address **0x18** (SA0 to GND; measured on the board with `M260`, 2026-11-24), INT1/INT2 not connected | BOM/LCSC, KiCad, measurement |
| Step/dir header | optional, for y and z: Molex CLIK-Mate Y and Z on the bottom side, 3.3 V level, soldered by hand, only on some boards | KiCad, author |
| Limit switch inputs | no dedicated connectors; gpio.18/19/32 are the DIAG outputs of the TMC2209 x/y/z (nets DiagX/DiagY/DiagZ, sensorless homing) | KiCad, config |
| Other connectors (probe, e-stop, fan) | none; all connectors are listed in §1.4 | KiCad |
| Firmware | FluidNC v4.0.0, board type "ESP32 Dev Controller V4" | `$I` |
| Design | own design of the author; the pin assignment follows the FluidNC example "ESP32 Dev Controller V4". Licence CERN-OHL-W-2.0; OSHWA certification [CH000033](https://certification.oshwa.org/ch000033.html) (2026-12-04) | author |

## 1.3 ESP32 pin assignment (from the configurations)

Read from the three configurations (`firmware/fluidnc-config/README.md`).
What is identical in all three is the wiring of the PCB; the rest may stem
from the FluidNC example.

| Function | GPIO | Certainty |
|---|---|---|
| TMC2209 UART TX / RX | gpio.10 / gpio.9 | all three files |
| Motor x step / dir | gpio.12 / gpio.14 | all three |
| Motor y step / dir | gpio.26 / gpio.15 | all three |
| Motor z step / dir | gpio.27 / gpio.33 | all three |
| Enable, shared (low) | gpio.13 | all three, entered differently |
| Enable x / z separately | gpio.25 / gpio.2 | elbow, hand only |
| Limit switches | gpio.18, 19, 32 | elbow, hand (`high:pu`); per KiCad the DIAG outputs of the TMC2209 x/y/z |
| Limit switches | gpio.4, 16 | base only (`low:pu`); KiCad: gpio.16 = test point "Uart2_16", gpio.4 not brought out |
| Probe | gpio.32 | base only (= DiagZ) |
| PWM / enable (spindle remnant) | gpio.2 / gpio.22 | base only |
| I2C SDA / SCL | gpio.21 / gpio.22 | KiCad (nets Accel-SDA/-SCL). Note: `3axis_base_v5.yaml` uses gpio.22 as PWM enable; remove that section before adding `i2c0:` there |
| LIS2DH12 INT1 / INT2 | not connected | KiCad |
| IO0, EN, TX0 (gpio.1), RX0 (gpio.3) | programming pads | flash scripts, KiCad (J1) |

Note on gpio.9/gpio.10: on the WROOM module these are the flash lines
SD2/SD3; they are free only in DIO flash mode (which is how the board is
flashed). KiCad confirms: pad 17 (SD2) and pad 18 (SD3) go to the UART of the
TMC2209.

## 1.4 Connector pinouts

From KiCad (footprints and nets); what is fitted follows the author's
information. Which parts are fitted in the factory and which by hand:
`02_Ordering.md` §2.2.

**Supply** J2, J3 (JST PH, 2-pin, 2.0 mm pitch, through-hole B2B-PH-K;
soldered by hand)

| Pin | Signal | Note |
|---|---|---|
| 1 | GND | |
| 2 | +V (net "36V") | 12–24 V, 29 V at most (TMC2209) |

J2 and J3 are in parallel: one feeds the board, the other passes the supply
on to the next board. J4 and J7 (JST PH, surface-mount B2B-PH-SM4-TB) are the
same supply as an alternative, not fitted. JST PH is rated for about 2 A per
contact (manufacturer's figure), which also limits how many boards can be
daisy-chained.

**Motors x, y, z** X2, Y2, Z2 (Molex PicoBlade 53398-0471, 4-pin, 1.25 mm
pitch, vertical; fitted in the factory)

| Pin | TMC2209 | Coil |
|---|---|---|
| 1 | OA2 | A |
| 2 | OB1 | B |
| 3 | OA1 | A |
| 4 | OB2 | B |

The coils are on pins 1+3 (A) and 2+4 (B), not on 1+2 and 3+4.

**Step/dir option** Y, Z (Molex CLIK-Mate 502386-0570, 5-pin, 1.25 mm pitch,
horizontal, bottom side; soldered by hand, only on some boards)

| Pin | Signal | Note |
|---|---|---|
| 1 | +V | supply for the external driver |
| 2 | GND | |
| 3 | 3.3 V | |
| 4 | DIR (yDir or zDir) | 3.3 V level from the ESP32 |
| 5 | STEP (yStep or zStep) | 3.3 V level from the ESP32 |

Axes y and z; on the MakerArm 7M `base y` (shoulder) and `base z` (elbow) to
MKS SERVO57. The signals are tapped **in parallel** to the TMC2209 of the
same axis (same nets); the TMC2209 stay fitted. No enable on the header. In
the configuration `3axis_base_v5.yaml`, y and z keep a `tmc_2209` section
with `use_enable: false`.

**I2C** J16 (footprint JST PH, 4-pin; not fitted, used as solder pads)

| Pin | Signal | Note |
|---|---|---|
| 1 | 3.3 V | |
| 2 | SDA (gpio.21) | 3.3 kΩ pull-up on the board (R38) |
| 3 | SCL (gpio.22) | 3.3 kΩ pull-up on the board (R39) |
| 4 | GND | |

Same bus as the LIS2DH12 (address 0x18). The ESP32 is the master (once
FluidNC configures the bus); external devices on J16 must be slaves with a
different address. The pull-ups on the board satisfy the note in
bdring/FluidNC issue #1887.

**Other pads** (bottom side, test points): TX0, RX0, EN, IO0, 3.3 V, GND,
"29V" (= supply), "Uart2_16"/"Uart2_17" (gpio.16/17), coils of x and y
(TP1–TP4, ya±, yb±).

**Programming pads** J1 (back, footprint JST PH 6-pin, 2.0 mm pitch, not
fitted; only for the pogo-pin clip)

| Pad | Signal | Pi pin (BCM) |
|---|---|---|
| 1 | IO0 | pin 18 (GPIO24) |
| 2 | EN | pin 16 (GPIO23) |
| 3 | TX | pin 10 (RXD) |
| 4 | RX | pin 8 (TXD) |
| 5 | GND | pin 6 |
| 6 | 3.3 V | pin 1 |

Pi pin assignment: drawing `images/02_pogo_pi.svg`, procedure
`03_Flashing.md`.

## 1.5 Assembly variants

There is only one factory assembly (one BOM/CPL); the variants arise when
soldering by hand.

| Variant | Soldered by hand | Use |
|---|---|---|
| **Standard** | J2, J3 (supply) | `elbow`, `hand` of the arm; Scara; every use with up to three motors directly on the board |
| **Step/dir** | J2, J3, plus Y and Z (Molex CLIK-Mate, bottom side) | `base` of the arm: y and z to MKS SERVO57 |
| **with I2C device** | cable directly to the pads J16 | external sensor on the bus of the LIS2DH12 |

The LIS2DH12 is always fitted.

## 1.6 Accelerometer (option)

The LIS2DH12 sits on the I2C bus gpio.21/22 at address 0x18, 3.3 kΩ
pull-ups on the board, CS pulled to 3.3 V (I2C active), INT1/INT2 not
connected. It is register-compatible with the LIS3DH (WHO_AM_I 0x0F = 0x33).

Unmodified FluidNC v4.0.0 does not read it. The separate fork
<https://github.com/ChKendel/FluidNC>, branch `main`, release `v4.0.0-i2c-1` (v4.0.0 plus the
G-code commands M260/M261 for I2C), reads it through the FluidNC console once
the configuration contains an `i2c0:` section (`04_FluidNC_Configuration.md`
§4.1). Verified on two boards (2026-11-24, 2026-11-27): scan finds 0x18,
WHO_AM_I reads 0x33, acceleration values are plausible (magnitude about
1 g). The fork is not part of this project. An accelerometer sees no
rotation about the vertical axis and measures only at rest; the Scara does
not use it.

## 1.7 Open

- Current limit per driver (cooling): not characterised.
- Photo of the assembled top side with labelled connectors.
