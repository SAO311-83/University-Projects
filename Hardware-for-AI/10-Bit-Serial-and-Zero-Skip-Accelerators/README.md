# Bit-parallel, bit-serial and zero-skip accelerators

[University Projects](../../README.md) · Hardware Design for Artificial Intelligence Applications · Homework 10

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf) · [Benchmark records](backend/sim/benchmark_results)

I compared three ways to compute a quantized linear layer. The baseline multiplies a full input word at once. The bit-serial design visits all eight bits. The zero-skip design visits only the set bits, so its work depends on the input.

## Recorded simulation results

The [latency test](backend/sim/test_latency.py) uses 17 inputs, 32 outputs and a 40 ns logic clock. The input vector contains 22 set bits. The table separates the arithmetic cycle count calculated by the test from the simulated time for the complete transaction.

| Architecture | Scheduled processing elements | Compute cycles | End-to-end cycles | Simulated time |
| --- | ---: | ---: | ---: | ---: |
| [Bit-parallel](backend/sim/benchmark_results/bit_parallel_4pe.json) | 4 | 136 | 322 | 12.88 µs |
| [Bit-serial](backend/sim/benchmark_results/bit_serial_32pe.json) | 32 | 136 | 244 | 9.73 µs |
| [Zero-skip](backend/sim/benchmark_results/zero_skip_32pe.json) | 32 | 22 | 167 | 6.65 µs |

The scheduler splits 32 outputs into eight groups for the four-element baseline. The serial designs handle all 32 outputs together. With equal parallelism, zero-skip took about 32% less simulated time than bit-serial for this input. The timings include transfers and control overhead. They do not measure FPGA clock speed or silicon area.

## Design and verification

- The [bit-serial processing element](backend/hw/hdl/src/bit_serial/bit_serial_pe.v) shifts a signed weight and subtracts the sign-bit contribution. The [zero-skip serializer](backend/hw/hdl/src/zero_skip/zero_skip_serializer.v) uses a priority encoder to select and clear one set bit at a time.
- The [integration patch](integration.patch) connects the cores to the course wrapper and changes the baseline control, datapath and memory interface.
- The [cocotb driver](backend/sim/driver.py) handles the AXI interfaces. The [scheduler](backend/sim/scheduler.py) splits linear and convolutional layers into tiles. The [system tests](backend/sim/test_driver.py) compare accelerator outputs with reference calculations.
- The [standalone ModelSim and Questa tests](modelsim_tb) include SystemVerilog models, self-checking testbenches and waveform scripts. From that directory, use `vsim -do scripts/run_bit_serial.do` or `vsim -do scripts/run_zero_skip.do` in a fresh simulation workspace.

## Full system simulation

Start from this assignment directory with Git, Make, Python and Icarus Verilog. The [backend files](backend) and patch target [EAIoT-Backend at c6ce719](https://github.com/EAIoTIR/EAIoT-Backend/tree/c6ce7191d1687bac04401be71a35ed1d2a0e718a).

```sh
git clone https://github.com/EAIoTIR/EAIoT-Backend.git work
git -C work checkout c6ce7191d1687bac04401be71a35ed1d2a0e718a
git -C work apply ../integration.patch
cp -R backend/. work/
cd work/sim
python -m pip install -r requirements.txt
bash run_regression.sh
```

The [regression script](backend/sim/run_regression.sh) selects the three cores with `CORE_VARIANT` values 0, 1 and 2, runs the unit tests and writes fresh benchmark JSON files in the working copy.
