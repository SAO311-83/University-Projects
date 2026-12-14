[University Projects](../../README.md) / [Digital Electronics](../) / Project 02

# OAI21 gate

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

The [OAI21 gate](hspice/Q1.sp) implements `Y = NOT ((A OR B) AND C)` with three NMOS and three PMOS transistors.

The [input test](hspice/Q2.sp) uses piecewise linear signals. The report measures the time between the midpoints of the input and output transitions. It compares delay and average power at room temperature, [0 °C](hspice/Q3-T0.sp) and [100 °C](hspice/Q3-T100.sp).
