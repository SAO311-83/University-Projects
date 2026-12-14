[University Projects](../../README.md) / [Logic Circuits](../) / CA3

# 16-bit arithmetic logic unit

Two SystemVerilog descriptions explore the same operation set. The [behavioral version](rtl/behavioral_alu.sv) uses a case statement. The [dataflow version](rtl/dataflow_alu.sv) selects operands and intermediate results through continuous assignments. Both expose a 16-bit result and zero and negative flags.

## Operation map

| Opcode | Operation in the behavioral model |
| --- | --- |
| `000` | Add M, N and carry-in |
| `001` | Add M to N shifted right arithmetically by one |
| `010` | Select the larger signed operand |
| `011` | Add M to its one-bit left shift |
| `100` | Bitwise AND |
| `101` | Bitwise OR |
| `110` | Bitwise complement of M |
| `111` | Return zero |

## From RTL to gates

The two archived Yosys netlists use the [same cell models](synthesis/mycells.v). The counts below come from the instances present in those files. They describe those snapshots only. Functional equivalence, silicon area and timing have not been established.

| Netlist | NAND | NOR | NOT | Total | Stimulus |
| --- | ---: | ---: | ---: | ---: | --- |
| [Behavioral](netlists/behavioral_mapped.sv) | 226 | 486 | 143 | 855 | [RTL](tb/behavioral_alu_tb.sv) · [Mapped](tb/behavioral_mapped_tb.sv) |
| [Dataflow](netlists/dataflow_mapped.sv) | 146 | 358 | 113 | 617 | [RTL](tb/dataflow_alu_tb.sv) · [Mapped](tb/dataflow_mapped_tb.sv) |

One detail matters when reading the dataflow version. The declaration uses `wl` (lowercase L), while the maximum-selection expression assigns to `w1` (digit one). The original identifiers are preserved. The mapped modules use the names `MyAlu2` and `MyAlup22` expected by their testbenches.

The [synthesis example](synthesis/simple.ys) demonstrates the mapping flow on [a separate Boolean expression](synthesis/simple.v). It uses a [Liberty library](synthesis/mycells.lib) and includes the [mapped example](synthesis/synth.v). Its top module is `simple`.
