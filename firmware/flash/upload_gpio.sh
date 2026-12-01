#!/bin/sh
# Flashes FluidNC v4.0.0 through the serial port of the GPIO header, without
# a USB-to-serial adapter. Same files and addresses as upload.sh; only the
# port differs (doc/03_Flashing.md, step 4).
#
# Usage:  sh upload_gpio.sh [port]      Default: /dev/ttyAMA0 (Raspberry Pi 5)
#
# Not yet tried on the board. Proven is upload.sh with a USB-to-serial adapter.
set -e
PORT="${1:-/dev/ttyAMA0}"
cd "$(dirname "$0")"

python3 ./toggleGPIO.py
esptool --chip esp32 --port "$PORT" --baud 921600 --before default_reset --after hard_reset write_flash -z --flash_mode dio --flash_freq 80m --flash_size detect 0xe000 boot_app0.bin 0x1000 bootloader.bin 0x10000 firmware400.bin 0x8000 partitions.bin
python3 ./ResetGPIO.py
