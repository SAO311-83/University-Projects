[University Projects](../../README.md) / [Core-Based Embedded System Design](../) / CA2

# CV32E40P and interrupt-driven GPIO

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

Arman Ouraie · University of Tehran

I connected a CV32E40P RISC-V core to separate instruction and data memories, then added GPIO. A factorial example uses an external interrupt to handle new inputs. A second interface streams groups of nine values for matrix multiplication.

## Experiments

| Part | Main files | Purpose |
| --- | --- | --- |
| A | [Factorial program](hardware/sw/factorial_0.cpp) · [Simulation script](hardware/sim/run_sim_A.tcl) | Store 10! at CPU address `0x1000` in the example system. |
| B | [Memory system](hardware/system_cpu_mem.sv) · [Testbench](hardware/tb_cpu_mem.sv) · [File list](hardware/sim/files_B.f) | Check the four result bytes and count clock cycles. |
| C | [GPIO system](hardware/Part3/system_cpu_mem_gpio.sv) · [Interrupt handler](hardware/Part3/factorial_GPIO.cpp) · [Testbench](hardware/Part3/tb_cpu_mem_gpio.sv) | Read an input in the handler, compute its factorial and return the result. |
| D | [Matrix system](hardware/system_cpu_mem_gpio_Matrix.sv) · [C++ program](software/src/Matrix_Mul.cpp) · [Testbench](hardware/tb_cpu_mem_gpio_Matrix.sv) | Poll the status register, read a 3 × 3 matrix and multiply it by a fixed matrix. |

## Source variants

- The [Part C files](hardware/Part3) use GPIO base address `0x2000`. The [other factorial handler](software/src/factorial_gpio_interrupt.cpp) uses `0x10000000`. The [other top module](hardware/system_cpu_mem_io.sv) decodes GPIO at `0x2000`.
- The [original Part D file list](hardware/sim/files_D.f) points to a missing `Part4` directory. The [local file list](hardware/sim/files_D_local.f) points to the included files. It selects the [top-level GPIO variant](hardware/gpio_mat.sv). The [other version](hardware/io/gpio_mat/gpio_mat.sv) is preserved separately.
- The [simulation scripts](hardware/sim) refer to `files.f`, whose active entries select the GPIO case. The other file lists document the different designs.

## Processor source

The [included CPU files](hardware/cpu/cv32e40p) come from [OpenHW Group's CV32E40P](https://github.com/openhwgroup/cv32e40p/tree/e1891cd1f76082420c9035d82be55a7c7d6a80db). The course copy changes the example subsystem parameters, RAM exports and boot address. The [original license](hardware/cpu/cv32e40p/LICENSE) is included.
