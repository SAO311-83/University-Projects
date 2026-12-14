[University Projects](../../README.md) / [FPGA Lab](../) / Lab 01

# UART audio link and FIR filter

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

This lab connects a UART to a 64-tap FIR filter on the DE2 board. The [MATLAB script](matlab/Matlab.m) sends each audio sample as two bytes at 115,200 baud. It reads the returned bytes, reconstructs the samples and saves the filtered audio.

## Follow a sample

1. The [UART exercises](uart/rtl) cover baud ticks, transmission and reception. The [testbenches](uart/testbench) include the bytes `0xA5` and `0x3C`. The report shows the corresponding waveforms.
2. In the [integrated design](rtl/top.v), a [state machine](rtl/FSMTOPLAB.v) collects two bytes and starts the filter.
3. The [FIR datapath](rtl/FIR_DP.sv) multiplies stored samples by [coefficients](rtl/coeffs.txt) and accumulates the products in a 38-bit register. The controller then sends two output bytes over the UART.

## Project files

The [Quartus project](quartus/LAB1_top.qpf) uses [LAB1_top](rtl/LAB1_top.v) as the board wrapper. The standalone UART and integrated design contain separate versions of the serial modules.

The integrated wrapper and [system testbench](testbench/top_TB.v) use the name `Reciever` and different port names from the supplied [Receiver](rtl/async_receiver.v). The [FIR testbench](testbench/FIR_TB.sv) also refers to `inputs.txt` and `outputs.txt`, which were missing from the lab files.
