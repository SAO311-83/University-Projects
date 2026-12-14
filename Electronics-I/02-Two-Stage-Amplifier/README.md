[University Projects](../../README.md) / [Electronics I](../) / Design 02

# Two-stage BJT amplifier

A Q2N4355 PNP transistor drives the [BC368 output stage](../01-Output-Stage/) through a 1 µF capacitor. The main design question is how much the middle-stage signal can swing before the waveform visibly distorts.

## Setting the collector resistance

The original bias display gives a collector current of 3.734 mA. A Thévenin model of the base divider gives 3.765 mA. Balancing the two swing limits leads to a collector resistor of **302.37 Ω**. The shared report compares waveforms at input amplitudes of 3 V, 3.79 V, 4 V and 5 V.

| Quantity | Hand calculation | Archived PSpice reading |
| --- | ---: | ---: |
| Input resistance | 73.28 kΩ | 72.908 kΩ at 100.925 Hz |
| Middle-stage gain magnitude | 0.30 V/V | 0.297335 V/V at 145.546 Hz |

The saved AC profile spans 1 Hz to 100 kHz. The Probe configuration uses `MIDOUT` to show the middle-stage voltage before the output buffer. The final load is connected to `OUT`.

**Next design** · [Adding a common-base input](../03-Three-Stage-Amplifier/)

## Design files

[OrCAD project](problem2.opj) · [Capture schematic](PROBLEM2.DSN) · [PSpice profile](problem2-SCHEMATIC1-p2sim.sim) · [SPICE netlist](PROBLEM2-SCHEMATIC1.net)

Keep the files in this folder together. The saved circuit deck references `nom.lib` from the local PSpice installation. The project file uses relative paths to the schematic and simulation profile.

## Final project report

[English edition](../reports/electronics-i-en.pdf), pages 8–12 · [Persian submission](../reports/electronics-i-fa.pdf), pages 9–16

The figures and measurements come from the original project. The saved files capture one configuration from the design process.
