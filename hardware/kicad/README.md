# hardware/kicad

*Deutsche Fassung: [README.de.md](README.de.md)*

KiCad project of the board, as manufactured (order Y116).

| File | Content |
|---|---|
| `hardware3Driver.kicad_pro`, `.kicad_sch`, `.kicad_pcb` | project, schematic, layout. KiCad 9 (file format 20250114 / 20241229); the Gerber data were plotted with KiCad 9.0.2 |
| `fabrication-toolkit-options.json` | settings of the plugin "Fabrication Toolkit"; it writes to `production/`, the results are renamed by hand into `../fabrication/` |
| `bom2grouped_csv_jlcpcb.xsl` | BOM script for JLCPCB, GPL v2 (header of the file) |

Symbols and footprints are embedded in the project; there is no `lib/`
folder, and the project opens without external libraries. Schematic title:
"Small Driver Board with ESP32 and three TMC 2209".

Notes:

- The value of U3 in the schematic reads "LIS2HH12". The part fitted is a
  **LIS2DH12** (BOM, LCSC C110926 = LIS2DH12TR); the BOM is authoritative.
  The symbol value is left as is for now.
- The supply net is called "36V" and the test point "29V"; the board runs
  at 12–24 V, 29 V at most (`../../doc/01_Board.md` §1.2).
- The step/dir header (Y, Z), the supply connectors J2/J3/J4/J7, J16 and J1
  are not in the BOM; they are soldered by hand or used as pads
  (`../../doc/01_Board.md` §1.5, `../../doc/02_Ordering.md` §2.2).

Checks:

- DRC in KiCad on the author's computer (2026-11-24): 8 violations, 0
  unconnected, 5 tests ignored: 3 × keep-out (Fd3, J1), 5 × courtyard
  overlap (U1/Fd3, Fd4/J7, Fd4/J3, J2/J4, J7/J3).
- `kicad-cli` 9.0.9 without global libraries reports many
  `lib_symbol_issues` / `lib_footprint_issues` (library missing in that
  environment) and short-circuit findings that are false: the copper text
  "ChK 2026" (B.Cu, knockout) is set in Garamond; without that font the
  checker substitutes a wider font that overlaps vias. Install Garamond
  before running DRC with kicad-cli.

Licence CERN-OHL-W-2.0 (`../../LICENSE.md`).
