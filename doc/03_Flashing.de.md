# 3 Flashen: FluidNC mit der Pogo-Pin-Klammer

*English version: [03_Flashing.md](03_Flashing.md)*

Am Ende läuft FluidNC v4.0.0 auf dem Board, und `$I` meldet die Version.
Das Board lässt sich jederzeit herausnehmen, neu flashen oder ersetzen.

ℹ️ Firmware mit I2C-Befehlen für den Lagesensor (Fork
<https://github.com/ChKendel/FluidNC>, Zweig `v4.0.0-i2c`, Release `v4.0.0-i2c-1`, nicht Teil dieses
Projekts): die `firmware.bin` aus diesem Release nehmen (oder dort mit
PlatformIO bauen, Umgebung `wifi`), neben die Skripte legen und auf demselben
Weg flashen, mit dieser Datei anstelle von `firmware400.bin`. Der Sensor antwortet erst, wenn
die Konfiguration `i2c0:` enthält (`3axis_hand_v8.yaml`,
`04_FluidNC_Configuration.de.md`); sonst meldet M260 «I2C: bus 0 not
configured».

| | |
|---|---|
| Zeit | rund 0.5 h, wenn alles bereitliegt; je weiteres Board 5 min |
| Schwierigkeit | mittel: Befehle am Raspberry Pi eintippen |
| Vorher | Board bestückt (`02_Ordering.de.md`), Raspberry Pi, Pogo-Pin-Klammer |

## Teile und Werkzeug

| Teil | Anz. | Bemerkung |
|---|---|---|
| hardware3Driver, bestückt | 1 oder mehr | gleiche Leiterplatten; erst die Konfiguration macht daraus `base`, `elbow`, `hand` (Arm) oder das Scara-Board |
| Raspberry Pi mit Speicherkarte und Netzteil | 1 | Werkzeug zum Flashen; beim Autor ein Raspberry Pi 5 Model B |
| Pogo-Pin-Klammer, 6 Stifte | 1 | z. B. AliExpress 1005005832969596 |
| Steckbrücken-Kabel Buchse–Buchse | 6 | von der Klammer zur GPIO-Leiste, falls die Klammer keine Buchsen hat |
| USB-Seriell-Adapter 3.3 V | optional | der erprobte Weg des Autors (`upload.sh`) |
| Etiketten oder Malerkrepp | – | Boards beschriften |

Computer mit Browser · Raspberry Pi mit Bildschirm und Tastatur oder über
SSH · Filzstift

![Belegung der Pogo-Pin-Klammer am Raspberry Pi](images/02_pogo_pi.svg)

*Belegung der Pogo-Pin-Klammer an der GPIO-Leiste des Raspberry Pi 5. Die
Kontakte des Boards stehen auf seinem Aufdruck (Foto in Schritt 3), die
beiden GPIO in `firmware/flash/toggleGPIO.py`.*

---

## Schritt 1 · Raspberry Pi vorbereiten

🔩 Raspberry Pi 5 mit Speicherkarte
🔧 Computer, Internet

Das Board hat keinen USB-Anschluss, sondern Kontakte auf der Rückseite für
eine Pogo-Pin-Klammer. Geflasht wird von einem Raspberry Pi aus, über seine
serielle Schnittstelle an der GPIO-Leiste.

1. **Raspberry Pi OS** auf die Speicherkarte schreiben (Raspberry Pi
   Imager) und den Pi starten.
2. **Serielle Schnittstelle einschalten:** `sudo raspi-config` →
   «Interface Options» → «Serial Port»: Anmelde-Shell über die serielle
   Schnittstelle **nein**, serielle Hardware **ja**. Neu starten.
3. **Programme installieren:**
   ```
   sudo apt install curl pipx python3-rpi-lgpio
   pipx install esptool
   pipx ensurepath
   ```
   `esptool` schreibt die Firmware. `python3-rpi-lgpio` schaltet die GPIO aus
   den Python-Skripten heraus; das ältere `RPi.GPIO` läuft auf dem Pi 5
   nicht. Danach das Terminal neu öffnen.
4. **Ordner `firmware/flash/` aus diesem Repository auf den Pi kopieren** und
   darin FluidNC laden:
   ```
   sh download_fluidnc.sh
   ```
   Das Skript holt FluidNC v4.0.0 aus dem offiziellen Release und prüft die
   Prüfsumme. Alle Boards bekommen dieselbe Firmware (`firmware/README.de.md`).

ℹ️ Der Autor flasht mit einem Raspberry Pi 5 Model B, esptool v5.1.0 und dem
Skript `upload.sh`, mit RX und TX über einen USB-Seriell-Adapter an
`/dev/ttyUSB0`. Direkt über die GPIO-Leiste braucht es keinen Adapter; darum
beschreibt diese Anleitung diesen Weg (`upload_gpio.sh`); am Board erprobt
ist er noch nicht.

✅ `ls -l /dev/ttyAMA0` zeigt die serielle Schnittstelle der GPIO-Leiste,
`esptool version` antwortet, und im Ordner `flash` liegen vier `.bin`-Dateien.

## Schritt 2 · Pogo-Pin-Klammer an den Pi anschliessen

🔩 Pogo-Pin-Klammer · 6 Steckbrücken-Kabel
🔧 Zeichnung oben, Filzstift

⚠️ **Pi ausschalten und ausstecken,** bevor du an der GPIO-Leiste steckst.
Ein Kabel auf dem falschen Pin unter Spannung kann den Pi oder das Board
zerstören.

⚠️ **Nie die Pins 2 und 4 (5 V) verbinden.** Die Signale von Pi und ESP32
arbeiten mit 3.3 V; 5 V an einem Signal zerstört den ESP32.

1. **Pin 1 finden:** Er ist auf der Platine des Pi eckig umrandet und liegt
   an der Ecke der Leiste, die zur Speicherkarte zeigt.
2. **3.3 V:** Pin 1 an 3.3 V der Klammer. Darüber bekommt das Board Strom.
3. **GND:** Pin 6 an GND der Klammer.
4. **TX und RX kreuzen:** Pin 8 (TXD, GPIO14) an RX des Boards, Pin 10
   (RXD, GPIO15) an TX des Boards.
5. **«Programmieren» und «Reset»:** Pin 18 (GPIO24) an IO0, Pin 16 (GPIO23)
   an EN.
6. **Kabel beschriften,** am Ende bei der Klammer.

ℹ️ Die beiden GPIO stehen in `toggleGPIO.py` und `ResetGPIO.py` (`G0 = 24`,
`EN = 23`). Wer andere Pins nimmt, ändert sie in beiden Dateien.

✅ Sechs Kabel, je eines an Pin 1, 6, 8, 10, 16 und 18; Pin 2 und 4 frei.

## Schritt 3 · Board in den Download-Modus bringen

![Rückseite des Boards mit den Kontakten für die Klammer](images/02_kontakte.jpg)

*Rückseite des Boards, noch im Nutzen. Links die sechs Kontakte für die
Klammer, von oben: IO0, EN, TX, RX, GND, 3.3 V.*

![Pogo-Pin-Klammer auf den Kontakten des Boards](images/02_03.jpg)

*Pogo-Pin-Klammer auf den Kontakten am Rand des Boards.*

🔩 ein Board · Klammer am Pi
🔧 Terminal am Pi

1. **Board auf eine isolierende Unterlage legen** (Holz, Karton), nicht auf
   Metall.
2. **Klammer aufsetzen:** am Rand der Rückseite, auf die sechs Kontakte IO0,
   EN, TX, RX, GND und 3.3 V. Der Aufdruck auf dem Board nennt jeden Kontakt.
   Alle Stifte müssen aufliegen.
3. **Versorgung:** Das Board bekommt seine 3.3 V über die Klammer. Das reicht
   zum Flashen, das Netzteil braucht es dafür nicht.
4. **Download-Modus:** im Ordner `flash` am Pi
   ```
   python3 ./toggleGPIO.py
   ```
   Das Skript zieht IO0 auf GND, setzt den ESP32 über EN kurz zurück und lässt
   IO0 wieder los. Der ESP32 wartet dann auf neue Firmware. Am Ende meldet es
   «should wait for download».

ℹ️ IO0 entscheidet beim Start des ESP32, ob er die Firmware startet oder eine
neue empfängt; EN ist sein Reset.

💡 Antwortet der ESP32 nicht: zuerst prüfen, ob alle Stifte aufliegen, dann
RX und TX tauschen.

✅ Dieser Befehl meldet den Chiptyp ESP32:
```
esptool --chip esp32 --port /dev/ttyAMA0 chip-id
```
Danach startet das Board neu; das Skript in Schritt 4 holt es selbst wieder in
den Download-Modus.

## Schritt 4 · FluidNC flashen

🔩 Board mit aufgesetzter Klammer
🔧 Raspberry Pi mit esptool und dem Ordner `flash`

1. **Flash-Vorgang starten** im Ordner `flash` am Pi:
   ```
   sh upload_gpio.sh
   ```
   Das Skript bringt das Board in den Download-Modus, schreibt FluidNC v4.0.0
   über `/dev/ttyAMA0` und startet das Board neu. Mit USB-Seriell-Adapter
   stattdessen `sh upload.sh`; das nimmt `/dev/ttyUSB0`.
2. **Warten,** bis esptool «Hash of data verified» oder eine gleichwertige
   Erfolgsmeldung zeigt. Die Klammer dabei nicht bewegen.
3. **Neustart abwarten:** Am Ende meldet das Skript «should restart», und das
   Board startet mit FluidNC.
4. **Prüfen:** eine serielle Konsole am Pi öffnen (etwa
   `python3 -m serial.tools.miniterm /dev/ttyAMA0 115200`) und `$I`
   eingeben.

⚠️ **Klammer während des Flashens ruhig halten.** Rutscht ein Stift ab,
bricht der Vorgang ab. Dann einfach neu beginnen (Schritt 3); das Board
nimmt keinen Schaden.

💡 Die Konsole am Pi bleibt das Werkzeug, wenn ein Board später nicht ins
WLAN findet: Klammer aufsetzen, `$I` und die WLAN-Befehle aus
`04_FluidNC_Configuration.de.md` direkt eintippen.

✅ `$I` meldet FluidNC v4.0.0.

## Schritt 5 · Weitere Boards flashen und beschriften

🔩 die weiteren Boards
🔧 wie Schritt 3 und 4, Etiketten, Filzstift

1. **Jedes weitere Board** genauso flashen.
2. **Beschriften:** Etikett mit dem Einsatz (Arm: `base`, `elbow`, `hand`;
   oder `scara`) auf jedes Board, gleich nach dem Flashen.
3. **Zuordnung merken** (Arm): `base` sitzt auf dem Schlitten (Motoren
   Schlitten, Schulter, Ellbogen), `elbow` im Ellbogen (Unterarm-Dreher),
   `hand` im Unterarm (Hand-Dreher, Greifer, Knick).

✅ Jedes Board beschriftet, jedes meldet auf `$I` FluidNC v4.0.0.

---

Weiter mit `04_FluidNC_Configuration.de.md` (Weboberfläche, Konfiguration,
WLAN).
