[University Projects](../../README.md) / [Digital Electronics](../) / Project 05

# NAND and counter layouts

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

## Two-input NAND

The [L-Edit layout](nand/Layout1.tdb) shows how the contacts, gates and metal layers connect the four transistors. The [extracted netlist](nand/NAND2.sp) includes the parasitic capacitances. The [HSPICE testbench](nand/NAND2test.sp) drives all four input combinations.

## Four-bit up counter

The [S-Edit schematic](counter/4bitUpCounter.sdb) connects four T flip-flops. Each output clocks the next stage. The [counter files](counter) include the flip-flop schematics, the [SPICE export](counter/4bitUpCounter.sp), the [placement and routing input](counter/4bitUpCounter.tpr) and the [L-Edit layout](counter/4bitUpCounterLayOut.tdb).
