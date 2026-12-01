# 2 Ordering: assembled PCB

*Deutsche Fassung: [02_Ordering.de.md](02_Ordering.de.md)*

The fabrication data are open; you order the board yourself from a PCB
manufacturer with assembly service (PCBA). Flashing is up to you
(`03_Flashing.md`); no manufacturer flashes a board without USB in the normal
workflow.

`hardware/fabrication/` holds Gerber, BOM, CPL and the schematic PDF; the
boards were manufactured at JLCPCB with exactly these data (order Y116). The
manufacturers' web forms change, so only the essentials are described here.

## 2.1 Which files

| File | JLCPCB | PCBWay | Aisler |
|---|---|---|---|
| Gerber ZIP | required | required | required (or the KiCad project directly) |
| BOM (CSV with LCSC numbers) | required for assembly | required, own column names | required, own template |
| CPL / pick-and-place (CSV) | required for assembly | required | from KiCad |
| Schematic PDF | helpful for queries | helpful | helpful |

KiCad export for JLCPCB: the plugin "Fabrication Toolkit" or "JLCPCB Tools"
produces Gerber, BOM and CPL in the expected form (check footprint rotations;
the plugins correct known deviations).

## 2.2 JLCPCB

1. Create an account, "Order now", upload the Gerber ZIP.
2. PCB: 4 layers, 1.6 mm, 59 × 29 mm (`01_Board.md` §1.2), quantity 5
   (smallest quantity; the arm needs 3, the Scara 1). Remaining settings as
   in the first order (Y116), table in `hardware/fabrication/README.md`:
   green/white, 1 oz outer copper, HASL, plugged vias, no order number on
   the silkscreen.
3. Enable "PCB Assembly": **top side** only. The parts on the bottom side
   are soldered by hand, see the table below.
4. Upload BOM and CPL; check the parts list: JLCPCB marks parts out of
   stock; fit them by hand later or replace them with equivalents. The ESP32
   module and the TMC2209 are stocked at LCSC, stock fluctuates.
5. Assembly preview: check the rotation of the ESP32 module, the TMC2209 and
   the connectors.
6. Solder by hand what is not in the BOM (table).

**Factory and hand** (order Y116)

| Part | Type | Fitted | By |
|---|---|---|---|
| everything in `hardware3Driver_bom.csv` (ESP32, 3 × TMC2209, LIS2DH12, regulator, motor connectors X2/Y2/Z2, …) | see BOM | yes | factory |
| J2, J3 supply | JST PH 2-pin, through-hole, B2B-PH-K | yes | hand |
| J4, J7 supply (alternative to J2/J3) | JST PH 2-pin, SMD, B2B-PH-SM4-TB | no | – |
| J16 I2C | footprint JST PH 4-pin B4B-PH-K | no, cable directly to the pads | hand, if needed |
| Y, Z step/dir | Molex CLIK-Mate 502386-0570, 5-pin, bottom side | only on boards for external drivers (`base`) | hand |
| J1 programming pads | footprint JST PH 6-pin | no, pads only, for the pogo-pin clip | – |
| test points, fiducials (FD) | – | – | – |

Pinouts of all connectors: `01_Board.md` §1.4.

**Cables and mating parts**

| Connector on the board | Mating part (standard parts of the series) | Used by the author |
|---|---|---|
| X2, Y2, Z2 Molex PicoBlade 53398-0471 | housing 51021-0400, crimp contacts 50079-8000 | ready-made motor cables from Yz-Link (see below) |
| J2, J3 JST PH 2-pin | housing PHR-2, contacts SPH-002T-P0.5S | not recorded |
| Y, Z Molex CLIK-Mate 502386-0570 | housing 502578-0500, contacts 502579-0000 | not recorded |

The mating parts are the standard parts of the respective series
(manufacturers' data sheets); the author has not confirmed them.

**Motor cables.** Crimping yourself is not worth it: 1.25 mm pitch on the
board side is hardly feasible by hand, 1.5 mm on the motor side barely,
about 15 min per connector. The author has the cables made by Yz-Link
Technology Co. (Shanghai, via Alibaba/AliExpress as "YZlink Custom Cable
Wiring Harness"), quoted at about 0.22 USD per cable for a batch of 60; the
manufacturer sends sample photos for approval before production. The same
cable is used in the Scara (part P08 there).

| Item | Value |
|---|---|
| Length | 12 cm |
| Wires | 4, grey |
| Board side | Molex PicoBlade, 4-pin, 1.25 mm pitch |
| Motor side | 4-pin, 1.5 mm pitch, matching the motor's connector |
| Wire order | straight through: pin 1 board = pin 1 motor, and so on |
| Cross-section | unknown (no longer traceable) |

Motor: NEMA 14 pancake, for example
<https://de.aliexpress.com/item/1005006423228157.html>. Because the wires go
straight through, one coil of the motor connector must be on pins 1+3 and
the other on pins 2+4 (board: `01_Board.md` §1.4). This is the case with the
motor named and works. With another motor, check before the first power-up:
measure at the motor connector with an ohmmeter; pins 1–3 and pins 2–4 each
show a few ohms (coil), pins 1–2 open. If a coil sits on 1+2, order the
cable crossed (swap 2 and 3) from the cable maker. Reversed polarity within
one coil is harmless, it only reverses the direction (invertible in the
configuration).

![Sample of the motor cable on a ruler, for approval by the manufacturer](images/hardware3Driver_motorkabel_muster_1.jpg)

*Approval photo from the manufacturer: motor cable, 12 cm, board connector
on the left.*

![Sample of the motor cable from above](images/hardware3Driver_motorkabel_muster_2.jpg)

*Second approval photo.*

Flashing: JLCPCB flashes only within the normal assembly order, for a fee,
through an interface on the board; for this board without USB it is not
worth it. You flash yourself.

## 2.3 PCBWay, "Shared Project"

As in 2.2. In addition, the board could be listed as a "Shared Project":
others order with one click and the originator receives a commission (check
the current rate with the manufacturer). PCB only or PCB with assembly, no
flashing. The licence must be stated with the project (CERN-OHL-W-2.0). Not
listed yet.

## 2.4 Aisler (EU)

Accepts KiCad projects directly or Gerber; assembly with its own BOM
template; manufactured in Germany, no customs within the EU, customs for
Switzerland as with the others. More expensive per board, small quantities
(3 pieces) possible.

## 2.5 After delivery

1. Visual check: solder bridges at the TMC2209 and the ESP32 module,
   connector polarity.
2. Without motors: apply 12–24 V (never above 29 V), measure 3.3 V at the
   programming pad.
3. Flash (`03_Flashing.md`), configure (`04_FluidNC_Configuration.md`).
4. One motor per board on the bench (`04_FluidNC_Configuration.md` §4.3).

## 2.6 Open

- First order JLCPCB "FuenfTreiber_Y116" (2025-12-17, 10 pieces, PCBA,
  parameters in `hardware/fabrication/README.md`): price per board and
  whether any parts were out of stock not recorded.
- Motor cable: series of the connector on the motor (1.5 mm pitch, JST ZH?).
