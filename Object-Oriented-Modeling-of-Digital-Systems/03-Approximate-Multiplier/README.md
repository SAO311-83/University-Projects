[University Projects](../../README.md) / [Object-Oriented Modeling of Digital Systems](../) / CA03

# Approximate multiplier

Arman Ouraie

This SystemC design approximates the product of two unsigned 16-bit operands using an 8-bit multiplier. It keeps the most significant eight bits of each large operand and uses the shift amounts to restore the scale of the product.

## From operands to product

1. Locate the highest set bit in each operand. Values that fit in eight bits keep their original value.
2. Shift each larger operand right until its highest set bit reaches bit 7. Discarding the low bits introduces the approximation.
3. Multiply the two eight-bit values and shift the product left by the sum of the two shift amounts.

For example, the testbench includes `31 × 280`. The controller keeps 31 unchanged, shifts 280 right once to 140 and records one position for the final left shift.

## Two SystemC models

| Component | Design |
| --- | --- |
| [Controller](src/vam16_multiplier.cpp) · [ports](src/vam16_multiplier.h) | Selects the operand bits, pulses `startB` and waits for `readyB` from the radix-2 core. |
| [Radix-2 core](src/radix2_multiplier.cpp) · [ports](src/radix2_multiplier.h) | Examines one multiplier bit per step and adds the shifted multiplicand when the bit is set. |
| [Behavioral model](src/vam16_multiplier_bfm.cpp) · [ports](src/vam16_multiplier_bfm.h) | Multiplies the selected values directly, waits eight clock cycles and raises `readyA`. |

[Original radix-2 datapath sketch](design/radix-2-sketch.jpg)

## Testbench and source notes

[main.cpp](src/main.cpp) includes the [testbench](src/testbench.cpp), which selects the controller model, generates a 10 ns clock and supplies seven operand pairs. It prints the low 16 bits of the result alongside the low 16 bits of the exact product.

The [original makefile](archive/original.mk) names `SystemMonitor.cpp`, which is absent from the assignment folder. The supplied radix-2 output port is 16 bits wide, while the controller connects it to a 32-bit signal. The controller also stores the shifted result in 16 bits, whereas the behavioral model keeps 32 bits.
