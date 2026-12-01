Copyright Christoph Kendel.

hardware3Driver is Open Hardware: an own design of the author (no derived
layout; the pin assignment follows the FluidNC example "ESP32 Dev
Controller V4"). Different parts are under different licences; the full
texts are in the folder [LICENSES/](LICENSES/).

| What                                                                 | Licence            | Folder                        | Text |
|----------------------------------------------------------------------|--------------------|-------------------------------|------|
| Hardware: KiCad project, schematic, layout, Gerber, BOM, CPL, schematic PDF | CERN-OHL-W-2.0 | `hardware/`                   | [`LICENSES/CERN-OHL-W-2.0.txt`](LICENSES/CERN-OHL-W-2.0.txt) |
| Scripts and FluidNC configurations                                   | GPL-3.0-or-later   | `firmware/flash/`, `firmware/tools/`, `firmware/fluidnc-config/` | [`LICENSES/GPL-3.0.txt`](LICENSES/GPL-3.0.txt) |
| Documentation, drawings, photos (except the images listed below)     | CC BY 4.0          | all `README*.md`, `doc/`      | [`LICENSES/CC-BY-4.0.txt`](LICENSES/CC-BY-4.0.txt) |
| BOM export script `bom2grouped_csv_jlcpcb.xsl` (from the KiCad project, not the author's work) | GPL-2.0 | `hardware/kicad/` | [`LICENSES/GPL-2.0.txt`](LICENSES/GPL-2.0.txt) |

Images that are not the author's work and therefore **not** under CC BY 4.0
(reproduced for documentation only; the rights remain with their makers):

- `doc/images/hardware3Driver_jlcpcb_oben.png`, `..._unten.png`: views of
  the production data rendered by JLCPCB during order checking.
- `doc/images/hardware3Driver_motorkabel_muster_1.jpg`, `..._2.jpg`:
  approval photos of the motor cable sample taken by the cable manufacturer.

Notes:

- The firmware is the unmodified official FluidNC v4.0.0
  (<https://github.com/bdring/FluidNC>, GPL-3.0). It is not included in
  this repository; `firmware/flash/download_fluidnc.sh` downloads the
  official release and checks its checksum. This project contains no
  modifications to FluidNC. The fork that reads the on-board accelerometer
  (<https://github.com/ChKendel/FluidNC>, branch `v4.0.0-i2c`, release `v4.0.0-i2c-1`, GPL-3.0) is
  a separate project.
- Source files in the sense of the CERN-OHL are the KiCad files; the
  Gerber data alone are not enough. Both are in `hardware/`.
- CERN-OHL-W (weakly reciprocal) rather than S, because the board is a
  component for several devices (MakerArm 7M, Scara). A device that
  incorporates the board only has to disclose changes to the board itself.
- Purchased, non-open components on the board (ESP32 module, TMC2209,
  LIS2DH12, regulator) are not covered by these licences; their data sheets
  belong to their manufacturers.

Hardware: you may redistribute and modify this source and make products
using it under the terms of the CERN-OHL-W v2 (https://cern.ch/cern-ohl).
This source is distributed WITHOUT ANY EXPRESS OR IMPLIED WARRANTY,
INCLUDING OF MERCHANTABILITY, SATISFACTORY QUALITY AND FITNESS FOR A
PARTICULAR PURPOSE. Please see the CERN-OHL-W v2 for applicable
conditions.

Source location: https://github.com/ChKendel/hardware3Driver

As per CERN-OHL-W v2 section 4.1, should You produce hardware based on
these sources, You must maintain the Source Location visible on the
product you make using this source. Proposed silkscreen text for the next
board revision: `hardware3Driver · CERN-OHL-W-2.0 ·
github.com/ChKendel/hardware3Driver`.
