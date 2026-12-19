# hardware3Driver

*English version: [README.md](README.md)*

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24739404.svg)](https://doi.org/10.5281/zenodo.24739404)
[![OSHWA CH000033](https://img.shields.io/badge/OSHWA-CH000033-5b9bd5)](https://certification.oshwa.org/ch000033.html)

**ESP32-Board mit drei TMC2209-Schrittmotortreibern für FluidNC**, 59 × 29 mm,
klein genug für die Gelenke eines Roboterarms. Es läuft mit dem unveränderten
offiziellen [FluidNC](https://github.com/bdring/FluidNC) v4.0.0 und
unterscheidet sich von einem Standard-FluidNC-Board in drei Punkten: eine
I2C-Schnittstelle nach aussen, ein optional auflötbarer Step/Dir-Anschluss für
zwei der drei Motoren (externe Closed-Loop-Treiber wie MKS SERVO57) und ein
Lagesensor LIS2DH12 auf der Platine.

![Das Board, noch in den Nutzenrändern des Herstellers](doc/images/hardware3Driver_board.jpg)

*Das Board wie von JLCPCB geliefert (Bestellung Y116), noch in den Nutzenrändern: links das ESP32-Modul, rechts die drei TMC2209 mit den Motorsteckern.*

Dasselbe Board steckt in zwei Geräten:

| Gerät | Boards | Achsen |
|---|---|---|
| **MakerArm 7M**, ein 7-achsiger Roboterarm | 3 je Arm (`base`, `elbow`, `hand`) | 3 Motoren je Board; auf `base` zwei davon per Step/Dir an externe Treiber |
| **Scara**, ein kleiner SCARA-Arm mit zwei Gelenken, <https://github.com/ChKendel/hardwareScara> | 1 im Sockel | X (Oberarm) und Z (Unterarm); Y frei |

![Board mit zwei angeschlossenen Schrittmotoren](doc/images/hardware3Driver_board_motors.jpg)

*Zwei Motoren angeschlossen, wie im Scara: X und Z, der mittlere Stecker Y frei.*

Das Board ist ein eigenständiges Open-Hardware-Projekt: eigener Entwurf,
eigene Releases, Lizenz CERN-OHL-W-2.0. Stand 2026-12-02: Boards bei JLCPCB
gefertigt und bestückt (Bestellung Y116), in beiden Geräten im Einsatz;
Release v1.0.0 auf Zenodo archiviert, DOI
[10.5281/zenodo.24739405](https://doi.org/10.5281/zenodo.24739405) (diese Version),
[10.5281/zenodo.24739404](https://doi.org/10.5281/zenodo.24739404) (alle Versionen);
seit 2026-12-04 von der OSHWA als Open Source Hardware zertifiziert, UID
[CH000033](https://certification.oshwa.org/ch000033.html).

## Was das Board ist

| | |
|---|---|
| Controller | ESP32-WROOM-32D, FluidNC v4.0.0, Board-Typ «ESP32 Dev Controller V4» |
| Leiterplatte | 59 × 29 mm, 4 Lagen, 1.6 mm, Bestückung Oberseite |
| Treiber | 3 × TMC2209 im UART-Modus (ein UART, Adressen 0–2), `r_sense` 0.10 Ω, bis 1.4 A je Motor in den heutigen Konfigurationen; die thermische Grenze des Boards ist nicht bestimmt |
| Versorgung | 12 V (Scara, USB-C PD) oder 24 V (MakerArm 7M); höchstens 29 V, Grenze der TMC2209. Abwärtswandler XL1509-3.3 für die Logik |
| Schnittstellen | WLAN (FluidNC-Weboberfläche, WebSocket, Telnet), I2C nach aussen (Lötaugen, 3.3 V, Pull-ups auf dem Board), optional Step/Dir für y und z (Molex CLIK-Mate), sensorloses Homing über DIAG der TMC2209 |
| Sensor | LIS2DH12, 3-Achsen-Beschleunigungssensor (I2C-Adresse 0x18); von FluidNC v4.0.0 nicht gelesen, siehe unten |
| Programmieren | kein USB; sechs Kontakte auf der Rückseite (IO0, EN, TX, RX, GND, 3.3 V) für eine Pogo-Pin-Klammer, Flashen vom Raspberry Pi |
| Entwurf | KiCad 9; gefertigt und bestückt bei JLCPCB (PCBWay oder Aisler gehen ebenso) |
| Lizenz | Hardware CERN-OHL-W-2.0 · Doku CC BY 4.0 · Skripte und Konfigurationen GPL-3.0-or-later ([LICENSE.md](LICENSE.md)) · OSHWA-Zertifizierung [CH000033](https://certification.oshwa.org/ch000033.html) |

Kenndaten, Belegung, Stecker und Bestückungsvarianten:
[doc/01_Board.de.md](doc/01_Board.de.md).

### Lagesensor (Option)

Der LIS2DH12 ist immer bestückt (der Symbolwert im KiCad-Schaltplan lautet
fälschlich «LIS2HH12»; massgebend ist die BOM mit LCSC C110926 = LIS2DH12TR).
Unverändertes FluidNC liest ihn nicht. Ein separater Fork,
<https://github.com/ChKendel/FluidNC>, Zweig `main`, Release `v4.0.0-i2c-1` (FluidNC v4.0.0
plus die G-Code-Befehle M260/M261 für I2C), liest den Sensor über die
FluidNC-Konsole; an zwei Boards geprüft (2026-11-24 und 2026-11-27). Der Fork
ist nicht Teil dieses Projekts; das Board funktioniert ohne ihn.

## Aufbau des Repositories

| Ordner | Inhalt |
|---|---|
| [`hardware/kicad/`](hardware/kicad/) | KiCad-9-Projekt (Schaltplan, Layout; Symbole und Footprints eingebettet) |
| [`hardware/fabrication/`](hardware/fabrication/) | Gerber-ZIP, BOM, CPL, Schaltplan-PDF, Stand der Fertigung (JLCPCB-Bestellung Y116) |
| [`firmware/flash/`](firmware/flash/) | Skripte: FluidNC v4.0.0 aus dem offiziellen Release laden und über die Klammer flashen (Raspberry Pi) |
| [`firmware/fluidnc-config/`](firmware/fluidnc-config/) | FluidNC-Konfigurationen der Boards des MakerArm 7M (`base`, `elbow`, `hand`); die Scara-Konfiguration liegt im Repository hardwareScara |
| [`firmware/tools/`](firmware/tools/) | Hilfsskripte serielle Schnittstelle |
| [`doc/`](doc/) | Anleitungen, siehe unten |
| [`LICENSES/`](LICENSES/) | Lizenztexte |
| [`CHANGELOG.md`](CHANGELOG.md), [`CITATION.cff`](CITATION.cff) | Versionen; Zitierdaten (GitHub «Cite this repository», Zenodo) |

## Dokumentation (`doc/`)

Englisch unter dem Hauptnamen, Deutsch daneben als `.de.md`.

| Datei | Inhalt |
|---|---|
| [01_Board.de.md](doc/01_Board.de.md) | Kenndaten, GPIO-Belegung, Steckerbelegung, Bestückungsvarianten |
| [02_Ordering.de.md](doc/02_Ordering.de.md) | Bestückte Boards bestellen bei JLCPCB, PCBWay, Aisler; Motorkabel |
| [03_Flashing.de.md](doc/03_Flashing.de.md) | FluidNC flashen mit Raspberry Pi und Pogo-Pin-Klammer (Schritte 1–5) |
| [04_FluidNC_Configuration.de.md](doc/04_FluidNC_Configuration.de.md) | Weboberfläche, Konfiguration hochladen, WLAN, Probelauf, Werte je Einsatz |

## Schnellstart

1. Board bestückt bestellen ([02](doc/02_Ordering.de.md)).
2. FluidNC v4.0.0 flashen ([03](doc/03_Flashing.de.md)):
   ```bash
   cd firmware/flash && sh download_fluidnc.sh && sh upload_gpio.sh
   ```
3. Weboberfläche und Konfiguration hochladen, WLAN setzen
   ([04](doc/04_FluidNC_Configuration.de.md)).

## FluidNC

FluidNC (<https://github.com/bdring/FluidNC>, GPL-3.0) ist nicht in diesem
Repository enthalten. `firmware/flash/download_fluidnc.sh` lädt das offizielle
Release v4.0.0 (Tag `v4.0.0`, Commit `b812b52a`) und prüft seine
SHA-256-Summe. Das Projekt hält FluidNC unverändert; die einzige Erweiterung
auf Firmware-Seite, das Auslesen des Lagesensors, liegt im oben genannten
separaten Fork.

## Hinweis zu Zulassungen

Das Board wird als Entwurf veröffentlicht, nicht als Produkt verkauft. Es ist
nicht auf elektromagnetische Verträglichkeit oder elektrische Sicherheit
geprüft (CE, FCC oder Ähnliches); es enthält schaltende Leistungselektronik
(Schrittmotortreiber mit bis zu 24 V). Wer das Board baut, verkauft oder
betreibt, ist selbst für die Regeln verantwortlich, die für ihn gelten. Die
Lizenzen schliessen jede Gewährleistung aus (`LICENSE.md`).

## Zitieren

Kendel, C. (2026). *hardware3Driver: ESP32 board with three TMC2209 stepper
drivers for FluidNC* (v1.0.0) [Physical object]. Zenodo.
<https://doi.org/10.5281/zenodo.24739405>

Die DOI <https://doi.org/10.5281/zenodo.24739404> zeigt immer auf die neuste
Version. Maschinenlesbar: [`CITATION.cff`](CITATION.cff) (GitHub «Cite this
repository»).
