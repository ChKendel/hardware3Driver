# hardware/fabrication

*English version: [README.md](README.md)*

Fertigungsdaten, mit denen man das Board bestückt bestellt
(`../../doc/02_Ordering.de.md`), erzeugt aus dem KiCad-Projekt in `../kicad/`.

| Datei | Inhalt | Für |
|---|---|---|
| `hardware3Driver_gerber.zip` | Gerber und Bohrdaten (Excellon), alle Lagen | JLCPCB, PCBWay, Aisler |
| `hardware3Driver_bom.csv` | Bestückungsliste: Referenz, Wert, Footprint, Hersteller-Teilenummer, LCSC-Nummer | JLCPCB-Bestückung |
| `hardware3Driver_cpl.csv` | Bestückungsplan (Pick-and-place): Referenz, X, Y, Drehung, Seite | JLCPCB-Bestückung |
| `hardware3Driver_schematic.pdf` | Schaltplan als PDF | Nachbauer |
| `hardware3Driver_designators.csv`, `..._netlist.ipc` | Referenzliste und IPC-Netzliste (Fabrication Toolkit) | JLCPCB, Prüfung |

Es gibt nur eine Bestückungsvariante; der Step/Dir-Anschluss und die
Versorgungsstecker werden von Hand gelötet (`../../doc/01_Board.de.md` §1.5).

| Datum | KiCad | Hinweise |
|---|---|---|
| 2025-12-17 | 9.0.2 (Gerber), Schaltplan-PDF 9.0.9 | BOM ohne J2–J4, J7, J16, Y, Z und Testpunkte, CPL ohne Fiducials FD1–FD9 (nicht vom Fertiger bestückt). So bei JLCPCB gefertigt: Bestellung «FuenfTreiber_Y116», 10 Stk., PCBA, geliefert; Gerber byte-gleich mit der Produktionsdatei von JLCPCB (geprüft 2026-11-24) |

## Bestellparameter der Fertigung Y116 (JLCPCB, 2025-12-17)

Gelesen aus der Produktionsdatei von JLCPCB (nicht im Repository: sie enthält
Kundennummer und Bestellnummer). Ein Nachbau kann diese Werte übernehmen.

| Einstellung | Wert |
|---|---|
| Material, Lagen, Dicke | FR-4, 4 Lagen, 1.6 mm |
| Kupfer aussen / innen | 1 oz / 0.5 oz |
| Lötstopplack / Druck | grün / weiss (Standard) |
| Oberfläche | HASL mit Blei (bleifrei oder ENIG geht ebenso, kostet mehr) |
| Vias | mit Lötstopplack verschlossen («plugged»), kleinste Bohrung 0.3 mm (ohne Aufpreis) |
| Impedanzkontrolle, Halbloch, Goldkontakte | nein |
| Bestellnummer auf dem Druck | nein («Remove Order Number») |
| Menge | 10 |
| Bestückung (PCBA) | ja, Standard-PCBA, nur Oberseite, eine Schablone |
| Nutzen | keiner; JLCPCB fügt für die Bestückung selbst Fertigungsränder an (auf 7 × 7 cm ergänzt), mit Passmarken und Code |

Ansichten aus der Prüfung bei JLCPCB: `../../doc/images/hardware3Driver_jlcpcb_oben.png`
(Oberseite), `../../doc/images/hardware3Driver_jlcpcb_unten.png` (Unterseite
mit Beschriftung aller Lötaugen).

Lizenz CERN-OHL-W-2.0 (`../../LICENSE.md`).
