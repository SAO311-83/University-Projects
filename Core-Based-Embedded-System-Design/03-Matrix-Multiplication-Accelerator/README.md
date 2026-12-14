[University Projects](../../README.md) / [Core-Based Embedded System Design](../) / CA3

# Matrix multiplication accelerator

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

Arman Ouraie · University of Tehran

I integrated a 4 × 4 matrix multiplication accelerator with the AFTAB RISC-V core and compared its output with a software calculation. The supplied C++ example multiplies a 2 × 8 matrix by an 8 × 8 matrix.

## Data flow

1. The [firmware](software/src/matrix_multiplication.cpp) fills both input matrices and computes a reference product.
2. The [top module](hardware/system/sys_cpu_mem_acc.v) routes requests to [memory](hardware/memory/general_memory.v) or the [accelerator](hardware/accelerator/nvdla_matrix_multiplication_4x4.v).
3. The CPU writes the input values and dimensions, starts the accelerator and waits for an interrupt. The handler sets a completion flag and clears the accelerator status.
4. The firmware reads the output and compares each element with the reference. It writes `0xAAAAAAAA` for a match or `0xFFFFFFFF` for a mismatch.

| Address | Contents |
| --- | --- |
| `0x1111` | Result flag in the C++ program |
| `0x2000` and `0x2100` | Input matrices |
| `0x2200` and `0x2300` | Software and accelerator products |
| `0x4000–0x4FFF` | Accelerator buffers and control registers |

## How to read the timing figures

The [testbench](hardware/system/tb_cpu_mem_acc.v) includes a fallback calculation that scales the software cycle count by 1.5 and divides it by an assumed 1,280 accelerator cycles. Both screenshots in the report use this fallback. One shows 21.11× and the other shows 0.00× with a zero software count. These figures do not establish a measured end-to-end speedup.

## Design files

The [simulation file list](hardware/sim/files.f) selects the [AFTAB processor](hardware/cpu_aftab) and the [accelerator modules](hardware/accelerator) supplied for the course. The [system testbench](hardware/system/tb_cpu_mem_acc.v), [firmware image](hardware/sw/mem.hex) and [startup code](software/src/boot) accompany the integration.
