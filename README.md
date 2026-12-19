# hardware3Driver

*Deutsche Fassung: [README.de.md](README.de.md)*

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24739404.svg)](https://doi.org/10.5281/zenodo.24739404)
[![OSHWA CH000033](https://img.shields.io/badge/OSHWA-CH000033-5b9bd5)](https://certification.oshwa.org/ch000033.html)

**ESP32 board with three TMC2209 stepper drivers for FluidNC**, 59 × 29 mm,
small enough to fit inside the joints of a robot arm. It runs the unmodified
official [FluidNC](https://github.com/bdring/FluidNC) v4.0.0 and differs from
a standard FluidNC board in three points: an I2C interface to the outside, an
optional solder-on step/direction header for two of the three motors (external
closed-loop drivers such as MKS SERVO57), and a LIS2DH12 accelerometer on the
board.

![The board, still in the manufacturer's panel rails](doc/images/hardware3Driver_board.jpg)

*The board as delivered by JLCPCB (order Y116), still in the panel rails: ESP32 module on the left, the three TMC2209 with the motor connectors on the right.*

The same board is used in two devices:

| Device | Boards | Axes |
|---|---|---|
| **MakerArm 7M**, a 7-axis robot arm | 3 per arm (`base`, `elbow`, `hand`) | 3 motors per board; on `base` two of them via step/dir to external drivers |
| **Scara**, a small two-joint SCARA arm, <https://github.com/ChKendel/hardwareScara> | 1 in the base | X (upper arm) and Z (forearm); Y free |

![Board with two stepper motors connected](doc/images/hardware3Driver_board_motors.jpg)

*Two motors connected, as in the Scara: X and Z, the middle connector Y free.*

The board is an independent open-hardware project of its own: own design,
own releases, licensed under CERN-OHL-W-2.0. Hardware status 2026-12-02:
boards manufactured and assembled at JLCPCB (order Y116), in use in both
devices; release v1.0.0 archived on Zenodo, DOI
[10.5281/zenodo.24739405](https://doi.org/10.5281/zenodo.24739405) (this version),
[10.5281/zenodo.24739404](https://doi.org/10.5281/zenodo.24739404) (all versions);
certified open source hardware by OSHWA since 2026-12-04, UID
[CH000033](https://certification.oshwa.org/ch000033.html).

## The board

| | |
|---|---|
| Controller | ESP32-WROOM-32D, FluidNC v4.0.0, board type "ESP32 Dev Controller V4" |
| PCB | 59 × 29 mm, 4 layers, 1.6 mm, components on the top side |
| Drivers | 3 × TMC2209 in UART mode (one UART, addresses 0–2), `r_sense` 0.10 Ω, up to 1.4 A per motor in the current configurations; the thermal limit of the board has not been characterised |
| Supply | 12 V (Scara, USB-C PD) or 24 V (MakerArm 7M); 29 V at most, the TMC2209 limit. XL1509-3.3 step-down regulator for the logic |
| Interfaces | Wi-Fi (FluidNC web UI, WebSocket, Telnet), I2C to the outside (solder pads, 3.3 V, pull-ups on board), optional step/dir for y and z (Molex CLIK-Mate), sensorless homing via the TMC2209 DIAG outputs |
| Sensor | LIS2DH12 3-axis accelerometer (I2C address 0x18); not read by FluidNC v4.0.0, see below |
| Programming | no USB; six pads on the back (IO0, EN, TX, RX, GND, 3.3 V) for a pogo-pin clip, flashed from a Raspberry Pi |
| Design | KiCad 9; manufactured and assembled at JLCPCB (PCBWay or Aisler work as well) |
| Licence | hardware CERN-OHL-W-2.0 · documentation CC BY 4.0 · scripts and configurations GPL-3.0-or-later ([LICENSE.md](LICENSE.md)) · OSHWA certification [CH000033](https://certification.oshwa.org/ch000033.html) |

Specifications, pin assignment, connectors and assembly variants:
[doc/01_Board.md](doc/01_Board.md).

### Accelerometer (option)

The LIS2DH12 is always fitted (the symbol value in the KiCad schematic reads
"LIS2HH12" by mistake; the BOM with LCSC C110926 = LIS2DH12TR is
authoritative). Unmodified FluidNC does not read it. A separate fork,
<https://github.com/ChKendel/FluidNC>, branch `main`, release `v4.0.0-i2c-1` (FluidNC v4.0.0
plus the G-code commands M260/M261 for I2C), reads the sensor through the
FluidNC console; this has been verified on two boards (2026-11-24 and
2026-11-27). The fork is not part of this project; the board works without
it.

## Repository layout

| Folder | Content |
|---|---|
| [`hardware/kicad/`](hardware/kicad/) | KiCad 9 project (schematic, layout; symbols and footprints embedded) |
| [`hardware/fabrication/`](hardware/fabrication/) | Gerber ZIP, BOM, CPL, schematic PDF, as manufactured (JLCPCB order Y116) |
| [`firmware/flash/`](firmware/flash/) | scripts: download FluidNC v4.0.0 from the official release and flash it through the clip (Raspberry Pi) |
| [`firmware/fluidnc-config/`](firmware/fluidnc-config/) | FluidNC configurations of the MakerArm 7M boards (`base`, `elbow`, `hand`); the Scara configuration lives in the hardwareScara repository |
| [`firmware/tools/`](firmware/tools/) | serial helper scripts |
| [`doc/`](doc/) | guides, see below |
| [`LICENSES/`](LICENSES/) | licence texts |
| [`CHANGELOG.md`](CHANGELOG.md), [`CITATION.cff`](CITATION.cff) | versions; citation metadata (GitHub "Cite this repository", Zenodo) |

## Documentation (`doc/`)

English under the main name, German next to it as `.de.md`.

| File | Content |
|---|---|
| [01_Board.md](doc/01_Board.md) | specifications, GPIO assignment, connector pinouts, assembly variants |
| [02_Ordering.md](doc/02_Ordering.md) | ordering assembled boards at JLCPCB, PCBWay, Aisler; motor cables |
| [03_Flashing.md](doc/03_Flashing.md) | flashing FluidNC with a Raspberry Pi and a pogo-pin clip (steps 1–5) |
| [04_FluidNC_Configuration.md](doc/04_FluidNC_Configuration.md) | web UI, uploading the configuration, Wi-Fi, test run, values per use |

## Quick start

1. Order assembled boards ([02](doc/02_Ordering.md)).
2. Flash FluidNC v4.0.0 ([03](doc/03_Flashing.md)):
   ```bash
   cd firmware/flash && sh download_fluidnc.sh && sh upload_gpio.sh
   ```
3. Upload the web UI and the configuration, set Wi-Fi
   ([04](doc/04_FluidNC_Configuration.md)).

## FluidNC

FluidNC (<https://github.com/bdring/FluidNC>, GPL-3.0) is not included in
this repository. `firmware/flash/download_fluidnc.sh` downloads the official
release v4.0.0 (tag `v4.0.0`, commit `b812b52a`) and checks its SHA-256 sum.
This project keeps FluidNC unmodified; the only firmware-side extension, the
accelerometer read-out, lives in the separate fork named above.

## Regulatory note

The board is published as a design, not sold as a product. It has not been
tested for electromagnetic compatibility or electrical safety (CE, FCC or
similar); it contains switching power electronics (stepper drivers at up to
24 V). Whoever builds, sells or operates the board is responsible for the
rules that apply to them. The licences exclude any warranty (`LICENSE.md`).

## Citing

Kendel, C. (2026). *hardware3Driver: ESP32 board with three TMC2209 stepper
drivers for FluidNC* (v1.0.0) [Physical object]. Zenodo.
<https://doi.org/10.5281/zenodo.24739405>

The DOI <https://doi.org/10.5281/zenodo.24739404> always resolves to the latest
version. Machine-readable: [`CITATION.cff`](CITATION.cff) (GitHub "Cite this
repository").
