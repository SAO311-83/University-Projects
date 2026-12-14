[University Projects](../../README.md) / [Digital Electronics](../) / Project 04

# 101 sequence detector

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

This circuit detects overlapping occurrences of `101`. In the input `110101101`, the matches end at bits 4, 6 and 9.

| Block | Design files |
| --- | --- |
| Register | [Timing](hspice/register/timing), [clock overlap](hspice/register/overlap) and [active-low reset](hspice/register/reset) |
| Next-state logic | [Input combinations](hspice/logic/testbench) and [delay measurements](hspice/logic/delay) |
| Complete detector | [4 ns clock](hspice/detector/full-circuit), [135 ps clock](hspice/detector/max-frequency) and [100 ps clock](hspice/detector/over-limit) |

Each testbench has a local `cells.sp` file. All three blocks share the [32 nm transistor models](hspice/32nm_bulk.pm).
