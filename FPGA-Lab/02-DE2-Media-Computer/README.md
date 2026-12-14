[University Projects](../../README.md) / [FPGA Lab](../) / Lab 02

# DE2 Media Computer reference design

**Course reference design** · Altera DE2 · Cyclone II EP2C35F672C6

The lab used the DE2 Media Computer as a reference for a Nios II system. The board wrapper connects the processor system to SDRAM, audio, VGA, the serial port and other peripherals.

| File | What it contains |
| --- | --- |
| [DE2_Media_Computer.v](quartus/DE2_Media_Computer.v) | Board signals and connections to the Nios II system |
| [nios_system.qsys](quartus/nios_system.qsys) | Processor, peripherals and their interconnects |
| [Quartus project](quartus/DE2_Media_Computer.qpf) and [assignments](quartus/DE2_Media_Computer.qsf) | Device selection and pin mapping |
| [Timing constraints](quartus/DE2_Media_Computer.sdc) | Clock and timing definitions |

The project references `nios_system/synthesis/nios_system.qip`, generated from the Qsys design. This folder keeps the reference source and constraints. Generated IP, programming files and local build data are excluded.
