[University Projects](../../README.md) / [Electronics I](../) / Design 03

# Three-stage BJT amplifier

The full design connects a 50 Ω source to a 7.25 Ω load through three capacitively coupled stages on a 10 V supply. The input network is designed for approximately 100 Ω. The goal for the first stage is a voltage gain magnitude above 60.

![Three-stage OrCAD schematic from the original project](figures/three-stage-schematic.png)

## Signal path

| Stage | Device | Role |
| --- | --- | --- |
| Q1 | BC368 | Common-base input with a bypassed base and an 8.6 kΩ collector resistor |
| Q2 | Q2N4355 | [Common-emitter middle stage](../02-Two-Stage-Amplifier/) with a 302.37 Ω collector resistor |
| Q3 | BC368 | [Output buffer](../01-Output-Stage/) with the load coupled to the emitter resistor tap |

## Where the gain is measured

The source resistor and the amplifier input form a voltage divider. Using the nominal 100 Ω input resistance, two thirds of the source voltage reaches the amplifier. This explains why the hand estimate falls from **0.216 V/V** at the input node to **0.144 V/V** when referenced to the source.

The archived plots show 0.243891 V/V at 12.162 kHz for the amplifier and 0.163317 V/V at 12.218 kHz for the complete source-to-load path. The saved AC profile stops at 10 kHz. Those higher-frequency cursor readings belong to earlier sweeps in the report.

The English edition also identifies a discrepancy in the original discussion. The final schematic shows an emitter-driven Q1 with the base bypassed by C2, while one written answer describes a common-emitter input.

## Design files

[OrCAD project](problem3.opj) · [Capture schematic](PROBLEM3.DSN) · [PSpice profile](problem3-SCHEMATIC1-testp3.sim) · [SPICE netlist](PROBLEM3-SCHEMATIC1.net)

Keep the files in this folder together. The saved circuit deck references `nom.lib` from the local PSpice installation. The project file uses relative paths to the schematic and simulation profile.

## Final project report

[English edition](../reports/electronics-i-en.pdf), pages 13–19 · [Persian submission](../reports/electronics-i-fa.pdf), pages 16–23

The figures and measurements come from the original project. The saved files capture one configuration from the design process.
