# 1 Das Board: Kenndaten, Belegung, Varianten

*English version: [01_Board.md](01_Board.md)*

Stand 2026-12-01. Quellen: das KiCad-Projekt in `hardware/kicad/` («KiCad»),
die FluidNC-Konfigurationen in `firmware/fluidnc-config/` («config»),
Messungen am Board und Angaben des Autors.

## 1.1 Was es ist

Ein Steuerboard für drei Schrittmotoren: ESP32 mit FluidNC, drei TMC2209 im
UART-Modus, 12–24-V-Versorgung mit Abwärtswandler für die Logik, so klein,
dass es in die Gelenke eines Roboterarms passt. Elektrisch ein
Standard-FluidNC-Board (Board-Typ «ESP32 Dev Controller V4»), dazu drei
Dinge, die ein Standard-Board meist nicht hat:

- eine **I2C-Schnittstelle nach aussen**,
- ein **optional auflötbarer Step/Dir-Anschluss** für zwei der drei Motoren,
  für externe Closed-Loop-Treiber wie MKS SERVO57C/57D,
- ein **Lagesensor LIS2DH12** (3-Achsen-Beschleunigungssensor,
  STMicroelectronics) auf der Platine, von unverändertem FluidNC nicht
  gelesen (§1.6).

Kein USB-Anschluss: geflasht wird über sechs Kontakte auf der Rückseite mit
einer Pogo-Pin-Klammer (`03_Flashing.de.md`).

![Das Board, noch in den Nutzenrändern des Herstellers](images/hardware3Driver_board.jpg)

*Das Board wie von JLCPCB geliefert (Bestellung Y116), noch in den Nutzenrändern: links das ESP32-Modul, rechts die drei TMC2209 mit den Motorsteckern.*

Das Board steckt in zwei Geräten:

| Gerät | Boards | Einsatz |
|---|---|---|
| MakerArm 7M (7-achsiger Roboterarm) | 3: `base` auf dem Schlitten, `elbow` im Ellbogen, `hand` im Unterarm | `base` treibt Schulter und Ellbogen über den Step/Dir-Anschluss und externe MKS SERVO57 |
| Scara (<https://github.com/ChKendel/hardwareScara>) | 1 im Sockel | Achsen X (Oberarm) und Z (Unterarm); Y frei; 12 V von einem USB-C-PD-Trigger-Board |

![Rückseite des Boards mit den sechs Kontakten](images/02_kontakte.jpg)

*Rückseite des Boards, noch im Nutzen. Links die sechs Kontakte für die
Klammer, von oben: IO0, EN, TX, RX, GND, 3.3 V.*

## 1.2 Kenndaten

| Grösse | Wert | Quelle |
|---|---|---|
| Masse der Leiterplatte (mm) | 59 × 29 | KiCad (Edge.Cuts) |
| Lagen, Dicke | 4 Lagen (F.Cu, In1, In2, B.Cu), 1.6 mm, Bohrung ab 0.2 mm | KiCad, Gerber |
| Bestückung | Oberseite maschinell (JLCPCB); Unterseite nur Testpunkte, Programmierkontakte und die Step/Dir-Option, von Hand gelötet | KiCad, Fertigung Y116 |
| ESP32-Modul | ESP32-WROOM-32D (U1, LCSC C529577) | KiCad |
| Flash-Modus | DIO, 80 MHz, 4 MB (Release-Firmware) | `firmware/flash/upload.sh` |
| Achsen je Board | 3 | config |
| Treiber | 3 × TMC2209, UART-Modus (Adressen 0, 1, 2 an einem UART) | config |
| Mikroschritte | je Achse in der Konfiguration; verwendet 4, 16, 32 | config |
| `r_sense_ohms` | 0.10 Ω | config |
| Motorstrom je Achse | in den Konfigurationen bis 1.4 A (`run_amps`); die thermische Grenze des Boards ist nicht bestimmt (Wärmebild `images/hardware3Driver_waermebild.png` zeigt 43.9 °C, Bedingungen nicht festgehalten) | config |
| Versorgung (V) | **24 V** im MakerArm 7M (Mean Well LRS-150-24), **12 V** im Scara (USB-C PD). **Höchstens 29 V**: Grenze der TMC2209. Das Netz heisst in KiCad noch «36V» (ursprünglich auf 36 V gerechnet), der Testpunkt «29V» | Autor, KiCad |
| Logikversorgung | 3.3 V für ESP32 und Sensor; Abwärtswandler XL1509-3.3 (U5) mit Drossel L1 | KiCad |
| Versorgung zum Flashen | 3.3 V über die Klammer genügt; fürs WLAN braucht es das Netzteil | Autor |
| USB mit Auto-Reset | nein; Programmierkontakte IO0, EN, TX, RX, GND, 3.3 V | Foto, Skripte |
| I2C nach aussen | ja: Lötaugen J16 (3.3 V, SDA, SCL, GND), derselbe Bus wie der Lagesensor, gpio.21/22, Pull-ups 3.3 kΩ auf dem Board (R38, R39), Pegel 3.3 V | KiCad, Autor |
| Lagesensor | **LIS2DH12** (U3, LCSC C110926 = LIS2DH12TR; der Wert im Schaltplan lautet fälschlich «LIS2HH12»), registergleich mit dem LIS3DH, I2C-Adresse **0x18** (SA0 an GND; am Board gemessen mit `M260`, 2026-11-24), INT1/INT2 nicht verbunden | BOM/LCSC, KiCad, Messung |
| Step/Dir-Anschluss | optional, für y und z: Molex CLIK-Mate Y und Z auf der Unterseite, Pegel 3.3 V, von Hand gelötet, nur an manchen Boards | KiCad, Autor |
| Endschalter-Eingänge | keine eigenen Stecker; gpio.18/19/32 sind die DIAG-Ausgänge der TMC2209 x/y/z (Netze DiagX/DiagY/DiagZ, sensorloses Homing) | KiCad, config |
| Weitere Anschlüsse (Probe, Not-Halt, Lüfter) | keine; alle Stecker stehen in §1.4 | KiCad |
| Firmware | FluidNC v4.0.0, Board-Typ «ESP32 Dev Controller V4» | `$I` |
| Entwurf | eigener Entwurf des Autors; die Pinbelegung folgt dem FluidNC-Beispiel «ESP32 Dev Controller V4». Lizenz CERN-OHL-W-2.0; OSHWA-Zertifizierung [CH000033](https://certification.oshwa.org/ch000033.html) (2026-12-04) | Autor |

## 1.3 Belegung des ESP32 (aus den Konfigurationen)

Gelesen aus den drei Konfigurationen (`firmware/fluidnc-config/README.de.md`).
Was in allen dreien gleich ist, ist die Verdrahtung der Leiterplatte; der
Rest kann aus dem FluidNC-Beispiel stammen.

| Funktion | GPIO | Sicherheit |
|---|---|---|
| TMC2209 UART TX / RX | gpio.10 / gpio.9 | alle drei Dateien |
| Motor x Step / Dir | gpio.12 / gpio.14 | alle drei |
| Motor y Step / Dir | gpio.26 / gpio.15 | alle drei |
| Motor z Step / Dir | gpio.27 / gpio.33 | alle drei |
| Enable gemeinsam (low) | gpio.13 | alle drei, verschieden eingetragen |
| Enable x / z einzeln | gpio.25 / gpio.2 | nur elbow, hand |
| Endschalter | gpio.18, 19, 32 | elbow, hand (`high:pu`); laut KiCad die DIAG-Ausgänge der TMC2209 x/y/z |
| Endschalter | gpio.4, 16 | nur base (`low:pu`); KiCad: gpio.16 = Testpunkt «Uart2_16», gpio.4 nicht herausgeführt |
| Probe | gpio.32 | nur base (= DiagZ) |
| PWM / Enable (Spindel-Rest) | gpio.2 / gpio.22 | nur base |
| I2C SDA / SCL | gpio.21 / gpio.22 | KiCad (Netze Accel-SDA/-SCL). Achtung: `3axis_base_v5.yaml` belegt gpio.22 als PWM-Enable; vor `i2c0:` dort entfernen |
| LIS2DH12 INT1 / INT2 | nicht verbunden | KiCad |
| IO0, EN, TX0 (gpio.1), RX0 (gpio.3) | Programmierkontakte | Flash-Skripte, KiCad (J1) |

Hinweis gpio.9/gpio.10: am WROOM-Modul die Flash-Leitungen SD2/SD3; frei nur
im DIO-Modus (so geflasht). KiCad bestätigt: Pad 17 (SD2) und Pad 18 (SD3)
gehen an den UART der TMC2209.

## 1.4 Steckerbelegung

Aus KiCad (Footprints und Netze); was bestückt ist, nach Angabe des Autors.
Übersicht, was im Werk und was von Hand bestückt wird: `02_Ordering.de.md`
§2.2.

**Versorgung** J2, J3 (JST PH, 2-polig, Raster 2.0 mm, Steckmontage
B2B-PH-K; von Hand gelötet)

| Pin | Signal | Bemerkung |
|---|---|---|
| 1 | GND | |
| 2 | +V (Netz «36V») | 12–24 V, höchstens 29 V (TMC2209) |

J2 und J3 sind parallel: einer speist ein, der andere führt die Versorgung
zum nächsten Board weiter. J4 und J7 (JST PH, Oberflächenmontage
B2B-PH-SM4-TB) sind dieselbe Versorgung als Alternative, nicht bestückt.
JST PH ist für etwa 2 A je Kontakt ausgelegt (Herstellerangabe), das
begrenzt auch, wie viele Boards hintereinander hängen.

**Motor x, y, z** X2, Y2, Z2 (Molex PicoBlade 53398-0471, 4-polig, Raster
1.25 mm, senkrecht; im Werk bestückt)

| Pin | TMC2209 | Spule |
|---|---|---|
| 1 | OA2 | A |
| 2 | OB1 | B |
| 3 | OA1 | A |
| 4 | OB2 | B |

Die Spulen liegen also auf Pin 1+3 (A) und 2+4 (B), nicht auf 1+2 und 3+4.

**Step/Dir-Option** Y, Z (Molex CLIK-Mate 502386-0570, 5-polig, Raster
1.25 mm, liegend, Unterseite; von Hand gelötet, nur an manchen Boards)

| Pin | Signal | Bemerkung |
|---|---|---|
| 1 | +V | Versorgung für den externen Treiber |
| 2 | GND | |
| 3 | 3.3 V | |
| 4 | DIR (yDir bzw. zDir) | Pegel 3.3 V vom ESP32 |
| 5 | STEP (yStep bzw. zStep) | Pegel 3.3 V vom ESP32 |

Achsen y und z; am MakerArm 7M `base y` (Schulter) und `base z` (Ellbogen)
an MKS SERVO57. Die Signale sind **parallel** zum TMC2209 derselben Achse
abgegriffen (gleiche Netze); die TMC2209 bleiben bestückt. Kein Enable am
Stecker. In der Konfiguration `3axis_base_v5.yaml` tragen y und z weiterhin
einen `tmc_2209`-Abschnitt mit `use_enable: false`.

**I2C** J16 (Footprint JST PH, 4-polig; nicht bestückt, als Lötaugen
genutzt)

| Pin | Signal | Bemerkung |
|---|---|---|
| 1 | 3.3 V | |
| 2 | SDA (gpio.21) | Pull-up 3.3 kΩ auf dem Board (R38) |
| 3 | SCL (gpio.22) | Pull-up 3.3 kΩ auf dem Board (R39) |
| 4 | GND | |

Derselbe Bus wie der LIS2DH12 (Adresse 0x18). Der ESP32 ist Master (sobald
FluidNC den Bus konfiguriert); externe Geräte an J16 müssen Slaves mit
anderer Adresse sein. Die Pull-ups auf dem Board erfüllen den Hinweis aus
bdring/FluidNC Issue #1887.

**Weitere Lötaugen** (Unterseite, Testpunkte): TX0, RX0, EN, IO0, 3.3 V,
GND, «29V» (= Versorgung), «Uart2_16»/«Uart2_17» (gpio.16/17), Spulen von x
und y (TP1–TP4, ya±, yb±).

**Programmierkontakte** J1 (Rückseite, Footprint JST PH 6-polig, Raster
2.0 mm, nicht bestückt; nur für die Pogo-Pin-Klammer)

| Kontakt | Signal | Pi-Pin (BCM) |
|---|---|---|
| 1 | IO0 | Pin 18 (GPIO24) |
| 2 | EN | Pin 16 (GPIO23) |
| 3 | TX | Pin 10 (RXD) |
| 4 | RX | Pin 8 (TXD) |
| 5 | GND | Pin 6 |
| 6 | 3.3 V | Pin 1 |

Belegung der Pi-Pins: Zeichnung `images/02_pogo_pi.svg`, Ablauf
`03_Flashing.de.md`.

## 1.5 Bestückungsvarianten

Es gibt nur eine Werksbestückung (eine BOM/CPL); die Varianten entstehen
beim Löten von Hand.

| Variante | Von Hand gelötet | Einsatz |
|---|---|---|
| **Standard** | J2, J3 (Versorgung) | `elbow`, `hand` des Arms; Scara; alle Einsätze mit bis zu drei Motoren direkt am Board |
| **Step/Dir** | J2, J3, dazu Y und Z (Molex CLIK-Mate, Unterseite) | `base` des Arms: y und z an MKS SERVO57 |
| **mit I2C-Gerät** | Kabel direkt an die Lötaugen J16 | externer Sensor am Bus des LIS2DH12 |

Der LIS2DH12 ist immer bestückt.

## 1.6 Lagesensor (Option)

Der LIS2DH12 hängt am I2C-Bus gpio.21/22 unter Adresse 0x18, Pull-ups 3.3 kΩ
auf dem Board, CS an 3.3 V (I2C aktiv), INT1/INT2 nicht verbunden. Er ist
registergleich mit dem LIS3DH (WHO_AM_I 0x0F = 0x33).

Unverändertes FluidNC v4.0.0 liest ihn nicht. Der separate Fork
<https://github.com/ChKendel/FluidNC>, Zweig `main`, Release `v4.0.0-i2c-1` (v4.0.0 plus die
G-Code-Befehle M260/M261 für I2C), liest ihn über die FluidNC-Konsole, sobald
die Konfiguration einen Abschnitt `i2c0:` enthält
(`04_FluidNC_Configuration.de.md` §4.1). An zwei Boards geprüft (2026-11-24,
2026-11-27): der Scan findet 0x18, WHO_AM_I liefert 0x33, die
Beschleunigungswerte sind plausibel (Betrag etwa 1 g). Der Fork ist nicht
Teil dieses Projekts. Ein Beschleunigungssensor sieht keine Drehung um die
senkrechte Achse und misst nur in Ruhe; der Scara nutzt ihn nicht.

## 1.7 Offen

- Stromgrenze je Treiber (Kühlung): nicht bestimmt.
- Foto der bestückten Oberseite mit Beschriftung der Stecker.
