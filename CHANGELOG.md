# Changelog

All notable changes to this project are listed here, newest first. Hardware
and documentation share one version number; the Git tag of a version is
`v<version>`.

## v1.0.0 – 2026-12-02

First release, archived on Zenodo: DOI [10.5281/zenodo.24739405](https://doi.org/10.5281/zenodo.24739405)
(all versions: [10.5281/zenodo.24739404](https://doi.org/10.5281/zenodo.24739404)).
Certified open source hardware by OSHWA on 2026-12-04, UID [CH000033](https://certification.oshwa.org/ch000033.html).
Board as manufactured and assembled at JLCPCB on 2025-12-17
(order Y116, 10 pieces), in use since then in the MakerArm 7M (three boards)
and in the Scara (one board).

- Hardware: KiCad 9 project (`hardware/kicad/`), fabrication data as
  manufactured (`hardware/fabrication/`: Gerber, BOM, CPL, schematic PDF,
  designator list, IPC netlist). ESP32-WROOM-32D, 3 × TMC2209 (UART,
  addresses 0–2, `r_sense` 0.10 Ω), XL1509-3.3 regulator, LIS2DH12
  accelerometer, I2C pads, optional step/dir header for y and z, six
  programming pads on the back.
- Firmware: unmodified FluidNC v4.0.0; download and flashing scripts for a
  Raspberry Pi with a pogo-pin clip (`firmware/flash/`), serial helpers
  (`firmware/tools/`), configurations of the three MakerArm 7M boards
  (`firmware/fluidnc-config/`).
- Documentation (English, German next to it): board, ordering, flashing,
  FluidNC configuration (`doc/01`–`04`), READMEs per folder.
- Licences: hardware CERN-OHL-W-2.0, documentation CC BY 4.0, scripts and
  configurations GPL-3.0-or-later (`LICENSE.md`).

Known limitations of this version:

- The symbol value of the accelerometer in the schematic reads "LIS2HH12";
  the fitted part is the LIS2DH12 (BOM, LCSC C110926). Corrected in the next
  hardware revision.
- No version number or source location on the silkscreen; planned for the
  next revision.
- The thermal limit of the board has not been characterised (one thermal
  image, conditions not recorded).
- The board has not been tested for EMC or electrical safety (README,
  "Regulatory note").
