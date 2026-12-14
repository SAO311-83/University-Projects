[University Projects](../../README.md) / [Digital Electronics](../) / Project 03

# CMOS logic styles

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

The [static CMOS](hspice/Q1-staticCMOS.sp) and [DCVSL](hspice/Q2-DCVSL.sp) circuits implement the same four-input function. The report compares their delay, switching power and leakage.

The second part studies charge sharing in a dynamic NAND gate. Compare the [original gate](hspice/Q3-4inputNand.sp) with the [version with a PMOS keeper](hspice/Q3-fixedDynamic4Nand.sp). The keeper helps the output stay high when charge moves to internal nodes.

[Power measurements](hspice/Q3-DyCm_4Nand_Power.sp) use a longer input sequence.
