[University Projects](../../README.md) / [Digital Electronics](../) / Project 01

# MOSFETs and CMOS gates

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

The first circuit compares a 180 nm NMOS library model with a Level 1 model. The other two circuits show how transistor connections and sizes affect a logic gate.

| Circuit | HSPICE files |
| --- | --- |
| NMOS | [Drain current sweep](hspice/Q1.sp) at four gate voltages |
| Two-input NAND | [Pulse inputs and transistor network](hspice/Q2.sp) |
| Inverter | [PMOS width sweep](hspice/Q3.sp) and [2.1 µm case](hspice/Q3part2.sp) |

The report uses the two points where the inverter curve has a slope near −1 to find the noise margins.
