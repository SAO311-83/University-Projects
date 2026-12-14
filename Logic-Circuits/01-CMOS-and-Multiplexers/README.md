[University Projects](../../README.md) / [Logic Circuits](../) / CA1

# CMOS gates and multiplexers

How does a change in circuit structure affect the path from a select line to an output? This assignment implements the same four-input selection function with transistor switches, NOR primitives and a tree of smaller multiplexers.

## From switches to a selector

| Circuit | Design | Stimulus |
| --- | --- | --- |
| Two-input NOR with series PMOS and parallel NMOS devices | [CMOS NOR](rtl/cmos_nor.sv) | [Testbench](tb/cmos_nor_tb.sv) |
| Two-input pass-transistor multiplexer | [2-to-1 mux](rtl/pass_mux2.sv) | [Testbench](tb/pass_mux2_tb.sv) |
| Four-input mux built from CMOS gates | [Switch model](rtl/cmos_mux4.sv) | [Testbench](tb/cmos_mux4_tb.sv) |
| Four-input mux built from NOR primitives | [NOR network](rtl/nor_mux4.sv) | [Testbench](tb/nor_mux4_tb.sv) |
| Four-input mux with wider NOR gates | [Wide NOR network](rtl/wide_nor_mux4.sv) | [Testbench](tb/wide_nor_mux4_tb.sv) |
| Three two-input muxes connected in two levels | [Mux tree](rtl/mux_tree.sv) | [Testbench](tb/mux_tree_tb.sv) |

## Comparing the outputs

The [comparison module](rtl/compare_muxes.sv) drives the wide NOR network and the mux tree from the same inputs. It exposes their outputs as `w1` and `w2`. The [paired testbench](tb/compare_muxes_tb.sv) changes the input signals in 100 ns steps.

Read the select bits in **s0, s1** order. The combinations `00`, `01`, `10` and `11` select `a`, `b`, `c` and `d`, respectively. The declared delays model how the two structures respond during a transition.

Several independent exercises define their own `Mynot`, `MyNor` or `MyMux` modules. The paired comparison uses only the wide NOR network, mux tree, comparison module and paired testbench.
