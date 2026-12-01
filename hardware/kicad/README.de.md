# hardware/kicad

*English version: [README.md](README.md)*

KiCad-Projekt des Boards, Stand der Fertigung (Bestellung Y116).

| Datei | Inhalt |
|---|---|
| `hardware3Driver.kicad_pro`, `.kicad_sch`, `.kicad_pcb` | Projekt, Schaltplan, Layout. KiCad 9 (Dateiformat 20250114 / 20241229); die Gerber-Daten wurden mit KiCad 9.0.2 geplottet |
| `fabrication-toolkit-options.json` | Einstellungen des Plugins «Fabrication Toolkit»; es schreibt nach `production/`, die Ergebnisse werden von Hand nach `../fabrication/` umbenannt |
| `bom2grouped_csv_jlcpcb.xsl` | BOM-Skript für JLCPCB, GPL v2 (Kopf der Datei) |

Symbole und Footprints stecken eingebettet im Projekt; es gibt keinen Ordner
`lib/`, und das Projekt öffnet ohne fremde Bibliotheken. Titel des
Schaltplans: «Small Driver Board with ESP32 and three TMC 2209».

Hinweise:

- Der Wert von U3 im Schaltplan lautet «LIS2HH12». Bestückt ist ein
  **LIS2DH12** (BOM, LCSC C110926 = LIS2DH12TR); die BOM ist massgebend. Der
  Symbolwert bleibt vorerst.
- Das Versorgungsnetz heisst «36V», der Testpunkt «29V»; das Board läuft mit
  12–24 V, höchstens 29 V (`../../doc/01_Board.de.md` §1.2).
- Der Step/Dir-Anschluss (Y, Z), die Versorgungsstecker J2/J3/J4/J7, J16 und
  J1 stehen nicht in der BOM; sie werden von Hand gelötet oder als Lötaugen
  genutzt (`../../doc/01_Board.de.md` §1.5, `../../doc/02_Ordering.de.md`
  §2.2).

Prüfungen:

- DRC in KiCad am Rechner des Autors (2026-11-24): 8 Verstösse, 0
  unverbunden, 5 Tests ignoriert: 3 × Sperrfläche (Fd3, J1), 5 ×
  Courtyard-Überschneidung (U1/Fd3, Fd4/J7, Fd4/J3, J2/J4, J7/J3).
- `kicad-cli` 9.0.9 ohne globale Bibliotheken meldet viele
  `lib_symbol_issues` / `lib_footprint_issues` (Bibliothek fehlt in dieser
  Umgebung) und Kurzschluss-Befunde, die falsch sind: Der Kupfertext
  «ChK 2026» (B.Cu, knockout) ist in Garamond gesetzt; ohne diese Schrift
  nimmt der Prüfer eine breitere Schrift, die Vias überdeckt. Vor einem DRC
  mit kicad-cli Garamond installieren.

Lizenz CERN-OHL-W-2.0 (`../../LICENSE.md`).
