# 3 Flashing: FluidNC with the pogo-pin clip

*Deutsche Fassung: [03_Flashing.de.md](03_Flashing.de.md)*

At the end FluidNC v4.0.0 runs on the board and `$I` reports the version.
The board can be taken out, re-flashed or replaced at any time.

ℹ️ Firmware with I2C commands for the accelerometer (fork
<https://github.com/ChKendel/FluidNC>, branch `v4.0.0-i2c`, release `v4.0.0-i2c-1`, not part of this
project): take `firmware.bin` from that release (or build it there with
PlatformIO, environment `wifi`), copy it next to the scripts and flash it the
same way, with that file in place of `firmware400.bin`. The sensor answers only when the
configuration contains `i2c0:` (`3axis_hand_v8.yaml`,
`04_FluidNC_Configuration.md`); otherwise M260 reports "I2C: bus 0 not
configured".

| | |
|---|---|
| Time | about 0.5 h when everything is at hand; 5 min per further board |
| Difficulty | medium: typing commands on the Raspberry Pi |
| Before | assembled board (`02_Ordering.md`), Raspberry Pi, pogo-pin clip |

## Parts and tools

| Part | Qty | Note |
|---|---|---|
| hardware3Driver, assembled | 1 or more | identical boards; only the configuration later makes them `base`, `elbow`, `hand` (arm) or the Scara board |
| Raspberry Pi with SD card and power supply | 1 | tool for flashing; the author uses a Raspberry Pi 5 Model B |
| Pogo-pin clip, 6 pins | 1 | e.g. AliExpress 1005005832969596 |
| Jumper wires female–female | 6 | from the clip to the GPIO header, if the clip has no sockets |
| USB-to-serial adapter 3.3 V | optional | the author's proven route (`upload.sh`) |
| Labels or masking tape | – | to mark the boards |

Computer with browser · Raspberry Pi with screen and keyboard or via SSH ·
marker pen

![Pogo-pin clip wiring at the Raspberry Pi](images/02_pogo_pi.svg)

*Wiring of the pogo-pin clip at the GPIO header of the Raspberry Pi 5. The
board's pads are labelled on its silkscreen (photo in step 3); the two GPIOs
are set in `firmware/flash/toggleGPIO.py`.*

---

## Step 1 · Prepare the Raspberry Pi

🔩 Raspberry Pi 5 with SD card
🔧 computer, internet

The board has no USB connector but pads on the back for a pogo-pin clip. It
is flashed from a Raspberry Pi through the serial port on its GPIO header.

1. **Write Raspberry Pi OS** to the SD card (Raspberry Pi Imager) and boot
   the Pi.
2. **Enable the serial port:** `sudo raspi-config` → "Interface Options" →
   "Serial Port": login shell over serial **no**, serial hardware **yes**.
   Reboot.
3. **Install the programs:**
   ```
   sudo apt install curl pipx python3-rpi-lgpio
   pipx install esptool
   pipx ensurepath
   ```
   `esptool` writes the firmware. `python3-rpi-lgpio` drives the GPIOs from
   the Python scripts; the older `RPi.GPIO` does not run on the Pi 5. Open a
   new terminal afterwards.
4. **Copy the folder `firmware/flash/` of this repository to the Pi** and
   download FluidNC in it:
   ```
   sh download_fluidnc.sh
   ```
   The script fetches FluidNC v4.0.0 from the official release and checks
   the checksum. All boards get the same firmware (`firmware/README.md`).

ℹ️ The author flashes with a Raspberry Pi 5 Model B, esptool v5.1.0 and the
script `upload.sh`, with RX and TX through a USB-to-serial adapter on
`/dev/ttyUSB0`. Directly through the GPIO header no adapter is needed, which
is the route this guide describes (`upload_gpio.sh`); it has not yet been
tried on this board.

✅ `ls -l /dev/ttyAMA0` shows the serial port of the GPIO header,
`esptool version` answers, and the folder `flash` contains four `.bin`
files.

## Step 2 · Connect the pogo-pin clip to the Pi

🔩 pogo-pin clip · 6 jumper wires
🔧 drawing above, marker pen

⚠️ **Switch off and unplug the Pi** before wiring the GPIO header. A wire on
the wrong pin under power can destroy the Pi or the board.

⚠️ **Never connect pins 2 and 4 (5 V).** The signals of Pi and ESP32 are
3.3 V; 5 V on a signal destroys the ESP32.

1. **Find pin 1:** it has a square outline on the Pi's PCB and sits at the
   corner of the header nearest the SD card.
2. **3.3 V:** pin 1 to 3.3 V of the clip. This powers the board.
3. **GND:** pin 6 to GND of the clip.
4. **Cross TX and RX:** pin 8 (TXD, GPIO14) to RX of the board, pin 10
   (RXD, GPIO15) to TX of the board.
5. **"Program" and "reset":** pin 18 (GPIO24) to IO0, pin 16 (GPIO23) to
   EN.
6. **Label the wires** at the clip end.

ℹ️ The two GPIOs are set in `toggleGPIO.py` and `ResetGPIO.py` (`G0 = 24`,
`EN = 23`). If you use other pins, change them in both files.

✅ Six wires, one each on pins 1, 6, 8, 10, 16 and 18; pins 2 and 4 free.

## Step 3 · Put the board into download mode

![Back of the board with the pads for the clip](images/02_kontakte.jpg)

*Back of the board, still in the panel. On the left the six pads for the
clip, from the top: IO0, EN, TX, RX, GND, 3.3 V.*

![Pogo-pin clip on the pads of the board](images/02_03.jpg)

*Pogo-pin clip on the pads at the edge of the board.*

🔩 one board · clip at the Pi
🔧 terminal on the Pi

1. **Place the board on an insulating surface** (wood, cardboard), not on
   metal.
2. **Put the clip on:** at the edge of the back, on the six pads IO0, EN,
   TX, RX, GND and 3.3 V. The silkscreen names each pad. All pins must
   touch.
3. **Power:** the board gets its 3.3 V through the clip. That is enough for
   flashing; the power supply is not needed for it.
4. **Download mode:** in the folder `flash` on the Pi
   ```
   python3 ./toggleGPIO.py
   ```
   The script pulls IO0 to GND, briefly resets the ESP32 via EN and releases
   IO0. The ESP32 then waits for new firmware. At the end it prints "should
   wait for download".

ℹ️ At boot, IO0 decides whether the ESP32 starts the firmware or receives a
new one; EN is its reset.

💡 If the ESP32 does not answer: first check that all pins touch, then swap
RX and TX.

✅ This command reports the chip type ESP32:
```
esptool --chip esp32 --port /dev/ttyAMA0 chip-id
```
The board then restarts; the script in step 4 puts it back into download
mode by itself.

## Step 4 · Flash FluidNC

🔩 board with the clip attached
🔧 Raspberry Pi with esptool and the folder `flash`

1. **Start flashing** in the folder `flash` on the Pi:
   ```
   sh upload_gpio.sh
   ```
   The script puts the board into download mode, writes FluidNC v4.0.0
   through `/dev/ttyAMA0` and restarts the board. With a USB-to-serial
   adapter use `sh upload.sh` instead; it uses `/dev/ttyUSB0`.
2. **Wait** until esptool shows "Hash of data verified" or an equivalent
   success message. Do not move the clip meanwhile.
3. **Wait for the restart:** at the end the script prints "should restart",
   and the board boots FluidNC.
4. **Check:** open a serial console on the Pi (for example
   `python3 -m serial.tools.miniterm /dev/ttyAMA0 115200`) and type `$I`.

⚠️ **Keep the clip still while flashing.** If a pin slips, the process
aborts. Simply start again (step 3); the board is not damaged.

💡 The console on the Pi remains the tool when a board later cannot find the
Wi-Fi: attach the clip, type `$I` and the Wi-Fi commands from
`04_FluidNC_Configuration.md` directly.

✅ `$I` reports FluidNC v4.0.0.

## Step 5 · Flash further boards and label them

🔩 the further boards
🔧 as in steps 3 and 4, labels, marker pen

1. **Flash each further board** the same way.
2. **Label:** a label with the use (arm: `base`, `elbow`, `hand`; or
   `scara`) on each board, right after flashing.
3. **Remember the assignment** (arm): `base` sits on the carriage (motors
   carriage, shoulder, elbow), `elbow` in the elbow (forearm rotation),
   `hand` in the forearm (hand rotation, gripper, bend).

✅ Every board labelled, every one reports FluidNC v4.0.0 on `$I`.

---

Continue with `04_FluidNC_Configuration.md` (web UI, configuration, Wi-Fi).
