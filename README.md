# FPGA Engineering Insights

Practical, reproducible FPGA engineering examples, VHDL, Avalon-MM, DDR3, DSP, embedded systems, simulation, and hardware validation.

An independent educational project by Alexandre Magalhães. All examples are original and designed for public learning; no employer source code or proprietary designs are included.

## Episodes

| Episode | Topic | Status |
| --- | --- | --- |
| [01 — Avalon-MM burst reset](01-avalon-mm-ddr3-reset/) | VHDL simulation of an interrupted versus drained write burst | Initial draft; ModelSim validation pending |
| 02 — DDR3 on Cyclone V | Arrow SoCKit hardware integration and SignalTap | Planned |

## Development environment

The initial target is Windows 11 with Quartus Prime Standard and ModelSim/Questa. The first simulation only requires a VHDL-2008 simulator and does not use a vendor memory IP. Hardware work will target the Arrow SoCKit. Exact installed tool versions and board configuration will be confirmed.

See each episode README for setup, assumptions, expected tests, and validation status.

## License

MIT. See [LICENSE](LICENSE).
