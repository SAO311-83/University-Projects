[University Projects](../../README.md) / [Logic Circuits](../) / CA5

# 8-bit restoring divider

An iterative divider separates the arithmetic datapath from a four-state controller. The design loads an eight-bit dividend and divisor, produces a quotient bit on each shift and raises `ready` when it publishes the quotient and remainder.

**[Illustrated design report](reports/divider-design.pdf)** · [Original course report with student ID removed](reports/course-report.pdf)

## One iteration

1. Shift the combined partial remainder and quotient registers `{A, Q}` left by one.
2. Subtract the divisor `M` from `A`.
3. Inspect the high bit of the trial remainder. If it is set, restore the previous value by adding `M` back and write zero into `Q[0]`. Otherwise, keep the subtraction and write one.

## Design files

| Module | Responsibility |
| --- | --- |
| [Top module](rtl/TopModule.sv) | Connect the controller and datapath through `shift` and `done` |
| [Controller](rtl/controller.sv) | Sequence `IDLE`, `INIT`, `SHIFT` and `DONE` and count eight iterations |
| [Datapath](rtl/Datapath.sv) | Store the operands and apply the shift, subtraction and conditional restoration |
| [Testbench](tb/Testbench.sv) | Supply a 10 ns clock and nine operand pairs, waiting for `ready` after each request |

## What the report shows

The archived waveform includes 100 divided by 3, with quotient 33 and remainder 1. The original report also records a separate simulation of the Quartus-generated design in which the outputs remained unknown (`X`). That issue remains unresolved. All nine examples use nonzero divisors.
