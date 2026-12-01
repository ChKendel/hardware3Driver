# firmware: FluidNC

*Deutsche Fassung: [README.de.md](README.de.md)*

All boards run the same firmware: **FluidNC v4.0.0**, unmodified, board type
"ESP32 Dev Controller V4" (as reported by `$I`). They differ only in their
configuration.

FluidNC comes from <https://github.com/bdring/FluidNC> and is licensed under
GPL-3.0. It is not in this repository: `flash/download_fluidnc.sh` downloads
the four binaries and `index.html.gz` from the official release v4.0.0 (tag
`v4.0.0`, commit `b812b52a`) and checks the SHA-256 sum of the zip.

The scripts and configurations in this folder are licensed under
GPL-3.0-or-later (`../LICENSE.md`).

## Contents

| Folder | Content | In the repository |
|---|---|---|
| `flash/` | scripts to download and flash FluidNC v4.0.0 | yes, without the downloaded files |
| `fluidnc-config/` | configuration per use (boards `base`, `elbow`, `hand` of the MakerArm 7M) | yes |
| `tools/` | helper scripts for the serial port | yes |

`flash/*.bin` and `flash/index.html.gz` are in `.gitignore`: the firmware
comes from the release.

## Flashing

The steps for a rebuild are in `../doc/03_Flashing.md`.

Short version on the Raspberry Pi 5. Download the firmware once:

```bash
cd firmware/flash
sh download_fluidnc.sh
```

Then per board, with the clip attached:

```bash
sh upload.sh          # USB-to-serial adapter on /dev/ttyUSB0, proven
sh upload_gpio.sh     # directly through the GPIO header, /dev/ttyAMA0, not yet tried on this board
```

Both scripts do the same:

1. `toggleGPIO.py` puts the ESP32 into download mode.
2. `esptool` writes the four files.
3. `ResetGPIO.py` restarts the board.

| Address | File |
|---|---|
| `0x1000` | `bootloader.bin` |
| `0x8000` | `partitions.bin` |
| `0xe000` | `boot_app0.bin` |
| `0x10000` | `firmware400.bin` |

Settings: `--chip esp32 --baud 921600 --flash_mode dio --flash_freq 80m
--flash_size detect`. On the author's Pi: esptool v5.1.0 (installed with
`pipx`), `python3-rpi-lgpio` 0.6. That package replaces `RPi.GPIO`, which
does not run on the Pi 5; the scripts still import `RPi.GPIO`.

`upload.sh` does not write the file system with the web UI. That is why
`index.html.gz` is uploaded first thing after flashing
(`../doc/04_FluidNC_Configuration.md`).

Note on the release file: `wifi/firmware.bin` from the release and the file
the author's boards were originally flashed with contain the same code; they
differ only in two header bytes (flash mode, size and frequency: DIO, 4 MB,
80 MHz in the release) and in the trailing checksum that follows from them.

### Connections

Clip on the pads on the back of the board. The GPIO numbers are fixed in the
two Python scripts (`G0`, `EN`, BCM numbering). The 3.3 V through the clip
are enough for flashing; Wi-Fi needs the power supply.

| Pad on the board | Raspberry Pi | via USB-to-serial adapter |
|---|---|---|
| IO0 | pin 18 (GPIO24) | pin 18 (GPIO24) |
| EN | pin 16 (GPIO23) | pin 16 (GPIO23) |
| TX | pin 10 (RXD) | RX of the adapter |
| RX | pin 8 (TXD) | TX of the adapter |
| GND | pin 6 | GND of the adapter and pin 6 |
| 3.3 V | pin 1 | 3.3 V of the adapter or pin 1 |

## Configuration

| Use | File in `fluidnc-config/` | `Hostname` |
|---|---|---|
| MakerArm 7M, board `base` | `3axis_base_v5.yaml` | `FluidNCBase` |
| MakerArm 7M, board `elbow` | `3axis_ellbow_v5.yaml` | `FluidNCEllbow` |
| MakerArm 7M, board `hand` | `3axis_hand_v8.yaml` (v7 + `i2c0:`) | `FluidNCHand` |
| Scara | `firmware/scara_xz.yaml` in <https://github.com/ChKendel/hardwareScara> | see there |

The files were read from the author's boards and carry the names set there
under `Config/Filename`. They contain no Wi-Fi credentials; those are stored
in the board.

The `homing` sections and the `limit_all_pin` entries must be set even if
nothing is connected to them; otherwise the software does not run correctly.
The arm has no limit switches and does not home.

What the files reveal about the board's pin assignment:
`fluidnc-config/README.md` and `../doc/01_Board.md`.

## Accelerometer firmware (option)

The LIS2DH12 on the board is not read by unmodified FluidNC. The separate
fork <https://github.com/ChKendel/FluidNC>, branch `v4.0.0-i2c`, release `v4.0.0-i2c-1`, adds the
G-code commands M260/M261 for I2C; built there, its `firmware.bin` is flashed
with the same scripts in place of `firmware400.bin`. It is not part of this
project (`../doc/01_Board.md` §1.6).

## Helper scripts (`tools/`)

| File | Purpose |
|---|---|
| `askStatus_Serial.py` | sends `?` and then the whole `Config_DollarDollar.txt` to `/dev/ttyUSB0` |
| `Config_DollarDollar.txt` | Wi-Fi commands and old `$` values; **redacted**, see below |
| `elf_to_bin.sh` | converts `firmware.elf` to `firmware.bin` |
| `fluidterm.sh` | starts FluidTerm; expects the folder `fluidterm/` from FluidNC, which is not included here |

`Config_DollarDollar.txt` originally contained the names and passwords of
two Wi-Fi networks in plain text. Here they read `<WLAN-NAME>` and
`<WLAN-PASSWORT>`. If you use `askStatus_Serial.py`, enter your own Wi-Fi
first and do not commit the file.
