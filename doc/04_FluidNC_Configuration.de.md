# 4 FluidNC einrichten: Weboberfläche, Konfiguration, WLAN

*English version: [04_FluidNC_Configuration.md](04_FluidNC_Configuration.md)*

## 4.1 Weboberfläche und Konfiguration hochladen

🔩 Board · Netzteil (12–24 V) · `index.html.gz` · Konfigurationsdatei aus
`firmware/fluidnc-config/`
🔧 Computer mit Browser

Jedes Board bekommt seine eigene Konfiguration. Sie legt fest, welche
Achse an welchem Anschluss hängt, wie viele Schritte ein Millimeter oder
ein Grad sind, und wie viel Strom die Motoren bekommen. FluidNC nennt sie
allgemein `config.yaml`; hier trägt jede Datei einen eigenen Namen, und der
Eintrag `Config/Filename` sagt dem Board, welche gilt.

| Einsatz | Datei | `Hostname` |
|---|---|---|
| MakerArm 7M, `base` | `3axis_base_v5.yaml` | `FluidNCBase` |
| MakerArm 7M, `elbow` | `3axis_ellbow_v5.yaml` | `FluidNCEllbow` |
| MakerArm 7M, `hand` | `3axis_hand_v8.yaml` (v7 + `i2c0:` für den Lagesensor) | `FluidNCHand` |
| Scara | `firmware/scara_xz.yaml` in <https://github.com/ChKendel/hardwareScara>, hochgeladen als `config.yaml` | siehe dort |
| eigener Einsatz | Kopie von `3axis_ellbow_v5.yaml`, angepasst (`firmware/fluidnc-config/README.de.md`) | frei |

ℹ️ **Lagesensor:** `3axis_hand_v8.yaml` ist `3axis_hand_v7.yaml` plus den
Abschnitt `i2c0:` (vor `start:`, ohne Einrückung). Nur mit der
Fork-Firmware `v4.0.0-i2c-1` oder neuer nutzbar (M260/M261, `01_Board.de.md` §1.6); mit
unverändertem FluidNC ist der Abschnitt harmlos, aber ungenutzt.
```yaml
i2c0:
  sda_pin: gpio.21
  scl_pin: gpio.22
  frequency: 100000
```
Für `base` und `elbow` gibt es noch keine Datei mit `i2c0:`. Bei `base`
belegt `PWM: enable_pin` gpio.22 (SCL); dort zuerst den Abschnitt `PWM`
entfernen.

1. **Dateien auf den Computer holen:** die Datei des Boards und
   `index.html.gz`, das `download_fluidnc.sh` in den Ordner `flash` gelegt
   hat.
2. **Board ans Netzteil anschliessen** und mit seinem WLAN verbinden. Die
   3.3 V der Klammer reichen nur zum Flashen; fürs WLAN braucht das Board das
   Netzteil. Die Klammer vorher abnehmen. Ein frisch geflashtes FluidNC
   öffnet ein eigenes WLAN namens «FluidNC»; im Browser ist es dann unter
   `http://192.168.0.1` erreichbar (Werkseinstellung FluidNC).
3. **Weboberfläche hochladen:** Direkt nach dem Flashen zeigt das Board nur
   eine einfache Seite zum Hochladen. Dort `index.html.gz` hochladen und die
   Seite neu laden: Die Oberfläche «ESP3D for FluidNC» erscheint.
4. **Konfiguration hochladen:** Reiter **FluidNC** wählen, auf das grüne
   Ordner-Symbol klicken, mit «Upload files» die Datei hochladen. Sie steht
   dann in der Liste. «Close».
5. **Eintragen:** Im selben Reiter unter «Flash Settings» `Hostname` und
   `Config/Filename` nach der Tabelle setzen, jeweils mit «Set».
6. **Neu starten** (Reset oder `$Bye`) und in der Konsole auf
   Fehlermeldungen achten.

⚠️ **Jede Datei auf ihr Board.** Mit der Konfiguration von `hand` auf dem
Board `base` fahren die Motoren falsch weit und in falsche Richtungen.

⚠️ **Homing und Limit-Pins in den Dateien lassen.** Die Abschnitte `homing`
und die Einträge `limit_all_pin` müssen gesetzt sein, auch wenn nichts daran
angeschlossen ist. Sonst läuft die Software nicht korrekt.

✅ Nach dem Neustart meldet das Board keine Fehler beim Lesen der
Konfiguration; `$CD` zeigt die eigene Datei an.

## 4.2 WLAN einrichten und Adresse festlegen

1. **WLAN eintragen,** in der Konsole oder im Terminal der Weboberfläche
   (Befehle nach FluidNC-Wiki):
   ```
   $Sta/SSID=MeinWLAN
   $Sta/Password=MeinPasswort
   $WiFi/Mode=STA>AP
   $Bye
   ```
2. **Feste Adresse:** im Router für jedes Board eine Adresse reservieren,
   oder statisch im Board setzen.
3. **Adresse notieren,** auf dem Etikett des Boards.
4. **Im Browser öffnen:** `http://<Adresse>`; die FluidNC-Weboberfläche
   erscheint.

ℹ️ Host-Software in einem Container löst Namen wie `fluidncbase.local`
unter Umständen nicht auf; sie braucht feste Zahlenadressen.

✅ Board im Browser unter seiner festen Adresse erreichbar.

## 4.3 Probelauf

1. Motor an den Anschluss der Achse, Netzteil an, Konsole der
   Weboberfläche öffnen.
2. `$X` (Alarm nach dem Start aufheben), dann `G91 G1 x10 F300`: Die Welle
   dreht ein Stück und hält. Zurück mit `G91 G1 x-10 F300`. Für `y` und `z`
   wiederholen; Netzteil aus, bevor du den Motor umsteckst.
3. `run_amps` je Achse nie über dem Nennstrom des Motors; nach 10 min
   Drehen muss sich das Motorgehäuse anfassen lassen.

⚠️ Motorkabel nie unter Spannung ein- oder ausstecken; ein TMC2209, dessen
Motor im Betrieb abgezogen wird, kann durchbrennen.

## 4.4 Konfiguration je Einsatz: was anzupassen ist

| Eintrag | Bedeutung | Arm `base` x / y / z | Arm `elbow` x | Arm `hand` x / y / z |
|---|---|---|---|---|
| `steps_per_mm` | Schritte je Einheit (am Arm: je Grad, ausser Schlitten je mm) | 102 / 530 / 470 | 221.8 | 248.888 / 32.8 / 248.888 |
| `max_rate_mm_per_min` | Höchstgeschwindigkeit | 15000 / 2200 / 8000 | 20000 | 20000 / 15000 / 20000 |
| `acceleration_mm_per_sec2` | Beschleunigung | 1000 / 220 / 300 | 1500 | 1500 / 100 / 1500 |
| `run_amps` | Motorstrom (A) | 1.2 / 0.8 / 0.9 | 1.2 | 1.4 / 1.4 / 1.4 |
| `hold_amps` | Haltestrom (A) | 0.1 / 0.1 / 0.15 | 0.2 | 0.8 / 0.8 / 0.8 |
| `microsteps` | Mikroschritte | 16 / 32 / 16 | 32 | 32 / 4 / 32 |
| `direction_pin` `:low`/`:high` | Drehrichtung | | | |

Bei `base` tragen y und z (Nema23 an externen SERVO57) trotzdem einen
`tmc_2209`-Abschnitt; der Strom dort ist wirkungslos, wenn der Treiber nicht
bestückt oder nicht am Motor ist. Der Arbeitsstrom der SERVO57 wird am
Treiber eingestellt (Schulter 3.2 A, Ellbogen 2.4–2.8 A).

Der Scara (zwei Nema14-Pancake-Motoren, Übersetzung 14, 32 Mikroschritte)
verwendet 248.888 Schritte je Grad auf X und Z; seine Datei liegt im
Repository hardwareScara.

Ein Board, das in einem anderen Gerät läuft, braucht eine eigene Datei; die
Belegung der GPIO (`step_pin`, `direction_pin`, `disable_pin`, `uart1`)
bleibt, weil sie die Leiterplatte vorgibt (`01_Board.de.md` §1.3).
