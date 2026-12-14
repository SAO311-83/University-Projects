[University Projects](../../README.md) / [Logic Circuits](../) / CA2

# Two-bit adders and propagation delay

Two 2-bit operands and a carry input form a five-bit stimulus. The three output bits represent the carry out and the two sum bits. This project compares gate-level and multiplexer-based circuits with arithmetic expressions that have explicit delays.

| Model | Implementation | Timing model |
| --- | --- | --- |
| [Adder](rtl/nor_adder.sv) | Six half-adder instances built from NOT and NOR gates | Separate rise and fall delays |
| [A_Adder](rtl/delay_106ns.sv) | Continuous assignment for the full sum | Fixed 106 ns |
| [M_Adder](rtl/mux_adder.sv) | Multiplexers implement sum and carry selection | 12 ns per mux plus inverter delays |
| [A_M_Adder](rtl/delay_60ns.sv) | Alternate continuous assignment | Fixed 60 ns |

## Transition coverage

The [comparison wrapper](rtl/compare_adders.sv) exposes three parallel results for `Adder`, `A_Adder` and `M_Adder`. The 60 ns expression is a separate model. The [comparison testbench](tb/compare_adders_tb.sv) enumerates 32 starting patterns and 32 destination patterns, including unchanged inputs. It holds each pattern for 300 ns. The loops generate stimuli for waveform inspection without asserting output equality.

The [NOR bench](tb/nor_adder_tb.sv) and its [alternate version](tb/nor_adder_alt_tb.sv) both instantiate `Adder` and share the module name `testbench`. They are separate alternatives. The [mux bench](tb/mux_adder_tb.sv) targets `M_Adder`.
