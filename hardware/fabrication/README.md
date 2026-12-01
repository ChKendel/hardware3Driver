# hardware/fabrication

*Deutsche Fassung: [README.de.md](README.de.md)*

Fabrication data for ordering the board assembled (`../../doc/02_Ordering.md`),
generated from the KiCad project in `../kicad/`.

| File | Content | For |
|---|---|---|
| `hardware3Driver_gerber.zip` | Gerber and drill data (Excellon), all layers | JLCPCB, PCBWay, Aisler |
| `hardware3Driver_bom.csv` | bill of materials: reference, value, footprint, manufacturer part number, LCSC number | JLCPCB assembly |
| `hardware3Driver_cpl.csv` | component placement (pick-and-place): reference, X, Y, rotation, side | JLCPCB assembly |
| `hardware3Driver_schematic.pdf` | schematic as PDF | builders |
| `hardware3Driver_designators.csv`, `..._netlist.ipc` | designator list and IPC netlist (Fabrication Toolkit) | JLCPCB, checks |

There is one assembly variant only; the step/dir header and the supply
connectors are soldered by hand (`../../doc/01_Board.md` §1.5).

| Date | KiCad | Note |
|---|---|---|
| 2025-12-17 | 9.0.2 (Gerber), schematic PDF 9.0.9 | BOM without J2–J4, J7, J16, Y, Z and test points, CPL without fiducials FD1–FD9 (not fitted by the manufacturer). Manufactured at JLCPCB with these data: order "FuenfTreiber_Y116", 10 pieces, PCBA, delivered; Gerber byte-identical with JLCPCB's production file (checked 2026-11-24) |

## Order parameters of run Y116 (JLCPCB, 2025-12-17)

Read from JLCPCB's production file (not in the repository: it contains
customer and order numbers). A rebuild can take over these values.

| Setting | Value |
|---|---|
| Material, layers, thickness | FR-4, 4 layers, 1.6 mm |
| Copper outer / inner | 1 oz / 0.5 oz |
| Solder mask / silkscreen | green / white (standard) |
| Surface finish | HASL with lead (lead-free or ENIG work as well, cost more) |
| Vias | plugged with solder mask, smallest drill 0.3 mm (no surcharge) |
| Impedance control, castellated holes, gold fingers | no |
| Order number on the silkscreen | no ("Remove Order Number") |
| Quantity | 10 |
| Assembly (PCBA) | yes, standard PCBA, top side only, one stencil |
| Panel | none; JLCPCB adds its own rails for assembly (extended to 7 × 7 cm), with fiducials and code |

Views from the check at JLCPCB: `../../doc/images/hardware3Driver_jlcpcb_oben.png`
(top), `../../doc/images/hardware3Driver_jlcpcb_unten.png` (bottom, with all
pads labelled).

Licence CERN-OHL-W-2.0 (`../../LICENSE.md`).
