# 2 Bestellen: Leiterplatte fertig bestückt

*English version: [02_Ordering.md](02_Ordering.md)*

Die Fertigungsdaten sind offen; das Board bestellt man selbst bei einem
Leiterplattenfertiger mit Bestückung (PCBA). Flashen muss man selbst
(`03_Flashing.de.md`); kein Fertiger flasht ein Board ohne USB im normalen
Ablauf.

`hardware/fabrication/` enthält Gerber, BOM, CPL und Schaltplan-PDF; mit
genau diesen Daten wurden die Boards bei JLCPCB gefertigt (Bestellung Y116).
Die Bildschirmwege der Fertiger ändern sich, darum sind nur die Grundzüge
beschrieben.

## 2.1 Welche Dateien

| Datei | JLCPCB | PCBWay | Aisler |
|---|---|---|---|
| Gerber-ZIP | Pflicht | Pflicht | Pflicht (oder KiCad-Projekt direkt) |
| BOM (CSV mit LCSC-Nummern) | Pflicht für Bestückung | Pflicht, eigene Spaltennamen | Pflicht, eigene Vorlage |
| CPL / Pick-and-place (CSV) | Pflicht für Bestückung | Pflicht | aus KiCad |
| Schaltplan-PDF | hilfreich bei Rückfragen | hilfreich | hilfreich |

KiCad-Export für JLCPCB: Plugin «Fabrication Toolkit» oder «JLCPCB Tools»
erzeugt Gerber, BOM und CPL in der erwarteten Form (Drehungen der Footprints
prüfen; die Plugins korrigieren bekannte Abweichungen).

## 2.2 JLCPCB

1. Konto anlegen, «Order now», Gerber-ZIP hochladen.
2. Leiterplatte: 4 Lagen, 1.6 mm, 59 × 29 mm (`01_Board.de.md` §1.2), Menge 5
   (kleinste Menge; der Arm braucht 3, der Scara 1). Übrige Einstellungen
   wie bei der ersten Bestellung (Y116), Tabelle in
   `hardware/fabrication/README.de.md`: grün/weiss, 1 oz aussen, HASL,
   Vias verschlossen, ohne Bestellnummer auf dem Druck.
3. «PCB Assembly» einschalten: nur **Oberseite** (Top). Die Teile auf der
   Unterseite lötet man von Hand, siehe Tabelle unten.
4. BOM und CPL hochladen; die Teileliste prüfen: Teile ohne Lager markiert
   JLCPCB; sie sind von Hand nachzubestücken oder durch gleichwertige zu
   ersetzen. ESP32-Modul und TMC2209 sind bei LCSC geführt, Lager
   schwankt.
5. Bestückungsvorschau: Drehung von ESP32-Modul, TMC2209 und Stecker
   prüfen.
6. Von Hand löten, was nicht in der BOM steht (Tabelle).

**Werk und Hand** (Fertigung Y116)

| Teil | Typ | Bestückt | Wer |
|---|---|---|---|
| alles in `hardware3Driver_bom.csv` (ESP32, 3 × TMC2209, LIS2DH12, Wandler, Motorstecker X2/Y2/Z2 …) | siehe BOM | ja | Werk |
| J2, J3 Versorgung | JST PH 2-polig, Steckmontage, B2B-PH-K | ja | Hand |
| J4, J7 Versorgung (Alternative zu J2/J3) | JST PH 2-polig, SMD, B2B-PH-SM4-TB | nein | – |
| J16 I2C | Footprint JST PH 4-polig B4B-PH-K | nein, Kabel direkt an die Lötaugen | Hand, bei Bedarf |
| Y, Z Step/Dir | Molex CLIK-Mate 502386-0570, 5-polig, Unterseite | nur an Boards für externe Treiber (`base`) | Hand |
| J1 Programmierkontakte | Footprint JST PH 6-polig | nein, nur Kontaktflächen für die Pogo-Pin-Klammer | – |
| Testpunkte, Passmarken (FD) | – | – | – |

Belegung aller Stecker: `01_Board.de.md` §1.4.

**Kabel und Gegenstücke**

| Stecker am Board | Gegenstück (übliche Teile der Serie) | Beim Autor |
|---|---|---|
| X2, Y2, Z2 Molex PicoBlade 53398-0471 | Gehäuse 51021-0400, Crimpkontakte 50079-8000 | fertige Motorkabel von Yz-Link (siehe unten) |
| J2, J3 JST PH 2-polig | Gehäuse PHR-2, Kontakte SPH-002T-P0.5S | nicht festgehalten |
| Y, Z Molex CLIK-Mate 502386-0570 | Gehäuse 502578-0500, Kontakte 502579-0000 | nicht festgehalten |

Die Gegenstücke sind die Standardteile der jeweiligen Serie (Datenblätter
der Hersteller), vom Autor nicht bestätigt.

**Motorkabel.** Selbst crimpen lohnt sich nicht: Raster 1.25 mm am Board ist
von Hand kaum machbar, 1.5 mm am Motor knapp, rund 15 min je Stecker. Der
Autor lässt die Kabel fertig herstellen bei Yz-Link Technology Co.
(Shanghai, über Alibaba/AliExpress als «YZlink Custom Cable Wiring
Harness»), Preis laut Angebot etwa 0.22 USD je Kabel für eine Serie von 60
Stück; der Hersteller schickt vor der Fertigung Musterfotos zur Freigabe.
Dasselbe Kabel wird im Scara verwendet (dort Teil P08).

| Angabe | Wert |
|---|---|
| Länge | 12 cm |
| Adern | 4, grau |
| Board-Seite | Molex PicoBlade, 4-polig, Raster 1.25 mm |
| Motor-Seite | 4-polig, Raster 1.5 mm, passend zum Stecker des Motors |
| Adernfolge | gerade durch: Pin 1 Board = Pin 1 Motor usw. |
| Querschnitt | unbekannt (nicht mehr feststellbar) |

Motor: Nema14 Pancake, Beispiel
<https://de.aliexpress.com/item/1005006423228157.html>. Weil die Adern
gerade durchgehen, muss am Motorstecker eine Spule auf Pin 1+3 und die
andere auf Pin 2+4 liegen (Board: `01_Board.de.md` §1.4). Beim genannten
Motor ist das so und läuft. Bei einem anderen Motor vor dem ersten
Einschalten prüfen: Mit dem Ohmmeter am Motorstecker messen, Pin 1–3 und
Pin 2–4 zeigen je einige Ohm (Spule), Pin 1–2 offen. Liegt eine Spule auf
1+2, beim Kabelhersteller gekreuzt bestellen (2 und 3 tauschen). Eine
vertauschte Polung innerhalb einer Spule ist harmlos, sie dreht nur die
Richtung um (in der Konfiguration umkehrbar).

![Muster des Motorkabels auf dem Massstab, zur Freigabe vom Hersteller](images/hardware3Driver_motorkabel_muster_1.jpg)

*Freigabefoto des Herstellers: Motorkabel, 12 cm, Board-Stecker links.*

![Muster des Motorkabels von oben](images/hardware3Driver_motorkabel_muster_2.jpg)

*Zweites Freigabefoto.*

Flashen: JLCPCB flasht nur im normalen Bestückungsauftrag gegen Gebühr über
eine Schnittstelle am Board; für dieses Board ohne USB lohnt es sich nicht.
Man flasht selbst.

## 2.3 PCBWay, «Shared Project»

Wie 2.2. Zusätzlich könnte das Board als «Shared Project» eingestellt werden:
Nachbesteller bestellen mit einem Klick, der Urheber bekommt eine Provision
(Höhe aktuell beim Fertiger prüfen). Nur Leiterplatte oder Leiterplatte mit
Bestückung, kein Flashen. Lizenz muss beim Projekt angegeben werden
(CERN-OHL-W-2.0). Noch nicht eingestellt.

## 2.4 Aisler (EU)

Nimmt KiCad-Projekte direkt oder Gerber; Bestückung («Assembly») mit
eigener BOM-Vorlage; Fertigung in Deutschland, kein Zoll in der EU, für die
Schweiz Zoll wie bei den anderen. Teurer je Board, kleine Mengen (3 Stück)
möglich.

## 2.5 Nach dem Eintreffen

1. Sichtprüfung: Lötbrücken an TMC2209 und ESP32-Modul, Stecker-Polung.
2. Ohne Motoren: 12–24 V anlegen (nie über 29 V), 3.3 V am
   Programmierkontakt messen.
3. Flashen (`03_Flashing.de.md`), Konfiguration
   (`04_FluidNC_Configuration.de.md`).
4. Je Board ein Motor am Tisch (`04_FluidNC_Configuration.de.md` §4.3).

## 2.6 Offen

- Erste Bestellung JLCPCB «FuenfTreiber_Y116» (2025-12-17, 10 Stück, PCBA,
  Parameter in `hardware/fabrication/README.de.md`): Preis je Board und ob
  Teile ohne Lager waren, nicht festgehalten.
- Motorkabel: Serie des Steckers am Motor (Raster 1.5 mm, etwa JST ZH?).
