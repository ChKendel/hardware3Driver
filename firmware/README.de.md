# firmware: FluidNC

*English version: [README.md](README.md)*

Alle Boards laufen mit derselben Firmware: **FluidNC v4.0.0**, unverändert,
Board-Typ «ESP32 Dev Controller V4» (gelesen mit `$I`). Sie unterscheiden
sich nur in der Konfiguration.

FluidNC stammt von <https://github.com/bdring/FluidNC> und steht unter der
GPL-3.0. Es liegt nicht in diesem Repository: `flash/download_fluidnc.sh`
lädt die vier Binärdateien und `index.html.gz` aus dem offiziellen Release
v4.0.0 (Tag `v4.0.0`, Commit `b812b52a`) und prüft dabei die SHA-256-Summe
des Zip.

Die Skripte und Konfigurationen in diesem Ordner stehen unter
GPL-3.0-or-later (`../LICENSE.md`).

## Inhalt

| Ordner | Inhalt | im Repository |
|---|---|---|
| `flash/` | Skripte zum Laden und Flashen von FluidNC v4.0.0 | ja, ohne die geladenen Dateien |
| `fluidnc-config/` | Konfiguration je Einsatz (Boards `base`, `elbow`, `hand` des MakerArm 7M) | ja |
| `tools/` | Hilfsskripte für die serielle Schnittstelle | ja |

`flash/*.bin` und `flash/index.html.gz` stehen in `.gitignore`: Die Firmware
kommt aus dem Release.

## Flashen

Die Schritte für den Nachbau stehen in `../doc/03_Flashing.de.md`.

Kurzfassung am Raspberry Pi 5. Einmal die Firmware laden:

```bash
cd firmware/flash
sh download_fluidnc.sh
```

Dann je Board, Klammer aufgesetzt:

```bash
sh upload.sh          # USB-Seriell-Adapter an /dev/ttyUSB0, erprobt
sh upload_gpio.sh     # direkt über die GPIO-Leiste, /dev/ttyAMA0, am Board noch nicht erprobt
```

Beide Skripte machen dasselbe:

1. `toggleGPIO.py` bringt den ESP32 in den Download-Modus.
2. `esptool` schreibt die vier Dateien.
3. `ResetGPIO.py` startet das Board neu.

| Adresse | Datei |
|---|---|
| `0x1000` | `bootloader.bin` |
| `0x8000` | `partitions.bin` |
| `0xe000` | `boot_app0.bin` |
| `0x10000` | `firmware400.bin` |

Einstellungen: `--chip esp32 --baud 921600 --flash_mode dio --flash_freq 80m
--flash_size detect`. Am Pi des Autors: esptool v5.1.0 (mit `pipx`
installiert), `python3-rpi-lgpio` 0.6. Das Paket ersetzt `RPi.GPIO`, das auf
dem Pi 5 nicht läuft; die Skripte importieren weiterhin `RPi.GPIO`.

`upload.sh` schreibt das Dateisystem mit der Weboberfläche nicht. Darum kommt
direkt nach dem Flashen zuerst `index.html.gz` aufs Board
(`../doc/04_FluidNC_Configuration.de.md`).

Hinweis zur Release-Datei: `wifi/firmware.bin` aus dem Release und die
Datei, mit der die Boards des Autors ursprünglich geflasht wurden, enthalten
denselben Code; sie weichen nur in zwei Bytes des Kopfs ab (Flash-Modus,
-Grösse und -Takt: DIO, 4 MB, 80 MHz im Release) und in der angehängten
Prüfsumme, die daraus folgt.

### Anschlüsse

Klammer auf den Kontakten der Board-Rückseite. Die GPIO-Nummern stehen fest
in den beiden Python-Skripten (`G0`, `EN`, Zählung BCM). Zum Flashen reichen
die 3.3 V über die Klammer; fürs WLAN braucht das Board das Netzteil.

| Kontakt am Board | Raspberry Pi | über USB-Seriell-Adapter |
|---|---|---|
| IO0 | Pin 18 (GPIO24) | Pin 18 (GPIO24) |
| EN | Pin 16 (GPIO23) | Pin 16 (GPIO23) |
| TX | Pin 10 (RXD) | RX des Adapters |
| RX | Pin 8 (TXD) | TX des Adapters |
| GND | Pin 6 | GND des Adapters und Pin 6 |
| 3.3 V | Pin 1 | 3.3 V des Adapters oder Pin 1 |

## Konfiguration

| Einsatz | Datei in `fluidnc-config/` | `Hostname` |
|---|---|---|
| MakerArm 7M, Board `base` | `3axis_base_v5.yaml` | `FluidNCBase` |
| MakerArm 7M, Board `elbow` | `3axis_ellbow_v5.yaml` | `FluidNCEllbow` |
| MakerArm 7M, Board `hand` | `3axis_hand_v8.yaml` (v7 + `i2c0:`) | `FluidNCHand` |
| Scara | `firmware/scara_xz.yaml` in <https://github.com/ChKendel/hardwareScara> | siehe dort |

Die Dateien stammen von den Boards des Autors und tragen die Namen, die dort
unter `Config/Filename` stehen. Sie enthalten keine WLAN-Daten; die liegen
im Board.

Die Abschnitte `homing` und die Einträge `limit_all_pin` müssen gesetzt sein,
auch wenn nichts daran angeschlossen ist; sonst läuft die Software nicht
korrekt. Der Arm hat trotzdem keine Endschalter und fährt kein Homing.

Was die Dateien über die Belegung des Boards verraten, steht in
`fluidnc-config/README.de.md` und `../doc/01_Board.de.md`.

## Firmware für den Lagesensor (Option)

Den LIS2DH12 auf dem Board liest unverändertes FluidNC nicht. Der separate
Fork <https://github.com/ChKendel/FluidNC>, Zweig `v4.0.0-i2c`, Release `v4.0.0-i2c-1`, ergänzt die
G-Code-Befehle M260/M261 für I2C; dort gebaut, wird seine `firmware.bin` mit
denselben Skripten anstelle von `firmware400.bin` geflasht. Er ist nicht Teil
dieses Projekts (`../doc/01_Board.de.md` §1.6).

## Hilfsskripte (`tools/`)

| Datei | Zweck |
|---|---|
| `askStatus_Serial.py` | schickt `?` und danach die ganze `Config_DollarDollar.txt` an `/dev/ttyUSB0` |
| `Config_DollarDollar.txt` | WLAN-Befehle und alte `$`-Werte; **geschwärzt**, siehe unten |
| `elf_to_bin.sh` | wandelt `firmware.elf` in `firmware.bin` |
| `fluidterm.sh` | startet FluidTerm; erwartet den Ordner `fluidterm/` aus FluidNC, der hier fehlt |

In `Config_DollarDollar.txt` standen im Original die Namen und Passwörter
zweier WLAN im Klartext. Hier stehen stattdessen `<WLAN-NAME>` und
`<WLAN-PASSWORT>`. Wer `askStatus_Serial.py` verwendet, trägt zuerst das
eigene WLAN ein; die Datei damit nicht einchecken.
