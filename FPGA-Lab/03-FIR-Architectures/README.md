[University Projects](../../README.md) / [FPGA Lab](../) / Lab 03

# Serial and parallel FIR filters

[Team report](reports/report-en.pdf) · Arman Ouraie, Bardia Fatemi and Arian Barati

How much hardware does it take to produce one filtered audio sample per clock? We compared two implementations of a 64-tap low-pass FIR filter on the DE2 board.

| Architecture | Output rate | Logic elements | Embedded 9-bit multipliers |
| --- | --- | ---: | ---: |
| [Fully serial](hdlsrc/filterFullyserial.v) | One sample per 64 enabled cycles | 2,801 | 4 |
| [Fully parallel](hdlsrc/filterFullyParallel.v) | One sample per enabled cycle | 15,197 | 70 |

The counts come from the Quartus summaries in the report. The serial filter reuses one multiplier across all taps. The parallel design computes multiple products at once and uses shifts for two coefficients.

## Design files

- The [Simulink model](model/AudioFIR.slx) switches between audio paths. The [model folder](model) includes the WAV input, [filter design](model/fir-design.fda) and [coefficients](model/coeffs.txt).
- MATLAB HDL Coder generated the [Verilog files and ModelSim scripts](hdlsrc). The [testbench](hdlsrc/filter_tb.v) contains the input and expected output data for [filterTB](hdlsrc/filterTB.v).
- Part 2 of the report describes a Nios II custom instruction. The processor integration and application code are shown in the report only.
