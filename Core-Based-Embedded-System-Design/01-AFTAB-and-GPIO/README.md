[University Projects](../../README.md) / [Core-Based Embedded System Design](../) / CA1

# AFTAB, memory and GPIO polling

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

Arman Ouraie · University of Tehran

I connected the AFTAB RISC-V core to memory and a general-purpose I/O (GPIO) peripheral. The first program writes a factorial to memory. The other programs poll the GPIO status register to read new inputs and send the results back through the output ports.

## Experiments

| Part | Firmware | Hardware and testbench |
| --- | --- | --- |
| A · Memory | [Compute 10!](software/src/PartA.cpp) and store 3,628,800 at `0x1100`. | [CPU and memory](hardware/sys_cpu_mem.v) · [Testbench](hardware/tb_cpu_mem.v) |
| B · GPIO | [Read the operand from port 0](software/src/PartB.cpp) and write the 32-bit result. | [Top module](hardware/sys_cpu_mem_io.v) · [Testbench](hardware/tb_cpu_mem_io.v) |
| B · Error flag | [Attempt a write to an input port](software/src/PartB_bonus.cpp) and inspect status bit 5. | [GPIO registers](hardware/io/gpio.v) · [Error test](hardware/partB_bonus_TB.v) |
| C · Matrix product | [Read eight bytes](software/src/PartC.cpp) as two 2 × 2 matrices and pack the low byte of each result into one word. | [Fixed inputs](hardware/partC_tb_fixed.v) · [Five random cases](hardware/partC_tb_random.v) |

## Reading the results

For the fixed matrix test, the four output bytes are 19, 22, 43 and 50 in row order. The English report corrects a repeated expression in the calculation of the last element. The original result is unchanged.

The factorial program uses 32-bit unsigned arithmetic. For 15!, the saved trace shows the low 32 bits, `0x77775800`. The full factorial exceeds the output width.

## Files

The [AFTAB processor](hardware/cpu) is the course core. The [hardware folder](hardware) contains the integration modules, memory, firmware images and simulation files. The [software folder](software/src) contains the C++ programs, startup assembly and linker scripts. The supplied Makefile defaults to `sample`, while this assignment’s sources are named after the individual parts.
