# firmware/fluidnc-config: Konfiguration je Einsatz

*English version: [README.md](README.md)*

Die Dateien beschreiben die drei Boards des MakerArm 7M, so von den Boards
gelesen. Wie eine Datei aufs Board kommt:
`../../doc/04_FluidNC_Configuration.de.md`. Die Konfiguration des Scara (ein
Board, Achsen X und Z) liegt in dessen Repository: `firmware/scara_xz.yaml`
in <https://github.com/ChKendel/hardwareScara>.

| Datei | Einsatz | Achsen | Besonderes |
|---|---|---|---|
| `3axis_base_v5.yaml` | Arm, Board `base` auf dem Schlitten | x Nema17 (Schlitten), y Nema23 Schulter, z Nema23 Ellbogen | y und z gehen als Step/Dir an externe Treiber MKS SERVO57; `shared_stepper_disable_pin` gpio.13; `probe` und `PWM` noch aus dem FluidNC-Beispiel |
| `3axis_ellbow_v5.yaml` | Arm, Board `elbow` im Ellbogen | x Nema14 (Unterarm-Dreher a); y, z unbenutzt | je Motor eigener `disable_pin` |
| `3axis_hand_v7.yaml` | Arm, Board `hand` im Unterarm | x Knick b, y Hand-Drehung c, z Greifer e (Nema14) | wie elbow, andere Schrittzahlen und Ströme |
| `3axis_hand_v8.yaml` | wie v7, seit 2026-11-27 auf dem Board `hand` | wie v7 | v7 + Abschnitt `i2c0:` (gpio.21/22, 100 kHz) für den Lagesensor; nur mit der Fork-Firmware `v4.0.0-i2c-1` oder neuer (M260/M261) von Nutzen, sonst harmlos |

## Was alle drei gemeinsam haben (Belegung des Boards)

Aus den Dateien gelesen; sie beschreiben dieselbe Leiterplatte. Die GPIO,
die in allen drei Dateien gleich sind, sind fest verdrahtet. Was nur in
einer Datei steht, kann vom FluidNC-Beispiel «ESP32 Dev Controller V4» übrig
sein; der Schaltplan entscheidet (`../../doc/01_Board.de.md`).

| Funktion | GPIO | in allen drei Dateien |
|---|---|---|
| TMC2209 UART, TX (ESP32 → Treiber) | gpio.10 | ja (`uart1.txd_pin`) |
| TMC2209 UART, RX | gpio.9 | ja (`uart1.rxd_pin`) |
| TMC2209-Adressen | 0, 1, 2 für x, y, z | ja (`addr`) |
| Motor x: Step / Dir | gpio.12 / gpio.14 | ja |
| Motor y: Step / Dir | gpio.26 / gpio.15 | ja |
| Motor z: Step / Dir | gpio.27 / gpio.33 | ja |
| Treiber-Enable gemeinsam | gpio.13 (low) | base: `shared_stepper_disable_pin`; elbow/hand: als `disable_pin` des Motors y. Laut KiCad ist gpio.13 nur der Enable des TMC2209 y (Netz «EnnY») |
| Treiber-Enable einzeln | x gpio.25, z gpio.2 | nur elbow/hand; KiCad: «EnnX», «EnnZ» |
| Endschalter-Eingänge | elbow/hand: gpio.18, 19, 32 (`high:pu`); base: gpio.4, 16 (`low:pu`) | nein, unterschiedlich. KiCad: gpio.18/19/32 sind die DIAG-Ausgänge der TMC2209 x/y/z (sensorloses Homing, bei hand y mit `stallguard: 9`); gpio.16 ist ein Testpunkt, gpio.4 nicht herausgeführt |
| `probe` | gpio.32 | nur base |
| `PWM` Spindel-Ausgang / Enable | gpio.2 / gpio.22 | nur base (Rest aus dem Beispiel; gpio.2 ist bei hand der Enable von z) |
| `r_sense_ohms` | 0.10 | ja |
| `stepping.engine` | RMT | ja |

Hinweise:

- gpio.9 und gpio.10 sind beim ESP32-WROOM-32 die Flash-Leitungen SD2/SD3.
  Sie sind nur frei, wenn der Flash im DIO-Modus läuft, nicht in QIO. Die
  Flash-Skripte schreiben mit `--flash_mode dio`. KiCad bestätigt: Die
  beiden Pins gehen an den UART der TMC2209.
- Die Dateien enthalten keine WLAN-Daten; diese liegen im Flash des Boards
  (`$Sta/SSID`, `$Sta/Password`).
- `homing` und `limit_all_pin` bleiben gesetzt, auch ohne Endschalter.

## Eigener Einsatz

Für ein Board ausserhalb des Arms: `3axis_ellbow_v5.yaml` kopieren (die
einfachste der drei), `steps_per_mm`, `max_rate_mm_per_min`,
`acceleration_mm_per_sec2` und `run_amps` je Achse anpassen, Datei unter
eigenem Namen hochladen und `Config/Filename` setzen. `run_amps` nie über
dem Nennstrom des Motors; die TMC2209 auf diesem Board sind auf höchstens
1.4 A eingestellt (höchster Wert in den drei Dateien; die thermische Grenze
des Boards ist nicht bestimmt, `../../doc/01_Board.de.md`).
