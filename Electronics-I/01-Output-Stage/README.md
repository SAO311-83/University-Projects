[University Projects](../../README.md) / [Electronics I](../) / Design 01

# BC368 output stage

The final amplifier was designed from the load back toward the source. This first circuit isolates the emitter follower so that its bias, input resistance and output swing can be studied before adding the earlier stages.

## From bias to load

The initial operating point gave a base–emitter voltage of 0.685 V and a current gain of about 135. For a target collector current of 2 mA, the bias calculation led to a 327 kΩ upper divider resistor. The load was then selected for an input resistance close to 50 kΩ.

| Quantity | Hand calculation | Archived PSpice reading |
| --- | ---: | ---: |
| Input resistance | 50 kΩ target | 50.541 kΩ at 9.3541 kHz |
| Voltage gain magnitude | 0.01219 V/V | 0.013702 V/V at 10.093 kHz |

The saved [netlist](PROJECT1-SCHEMATIC1.net) uses a 10 V supply, two 500 Ω emitter resistors, a 7.25 Ω load and a 10 kHz sine source. The output is taken through a coupling capacitor at the midpoint of the two emitter resistors.

The report contains several sweeps and transient plots. The archived circuit deck has no active AC or transient directive.

**Next design** · [Adding the PNP middle stage](../02-Two-Stage-Amplifier/)

## Design files

[OrCAD project](Project1.opj) · [Capture schematic](PROJECT1.DSN) · [PSpice profile](project1-SCHEMATIC1-p1test.sim) · [SPICE netlist](PROJECT1-SCHEMATIC1.net)

Keep the files in this folder together. The saved circuit deck references `nom.lib` from the local PSpice installation. The project file uses relative paths to the schematic and simulation profile.

## Final project report

[English edition](../reports/electronics-i-en.pdf), pages 2–7 · [Persian submission](../reports/electronics-i-fa.pdf), pages 1–8

The figures and measurements come from the original project. The saved files capture one configuration from the design process.
