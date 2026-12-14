[University Projects](../../README.md) / [Logic Circuits](../) / CA4

# Registers and shift chains

This assignment explores how sequential logic stores a four-bit word and moves it across clock edges. The three descriptions differ in how they hold state and expose intermediate values.

| Design | Behavior | Stimulus |
| --- | --- | --- |
| [Four-bit register](rtl/register4.sv) | Active-high asynchronous reset and rising-edge capture when `cen` is high | [Register bench](tb/register4_tb.sv) |
| [Eight-stage chain](rtl/shift_chain.sv) | A generate loop connects eight instances of the register to a common clock, reset and enable | [Chain bench](tb/shift_chain_tb.sv) |
| [Array-based version](rtl/array_shifter.sv) | A clocked loop updates the nine visible entries of `so[0:8]` | [Array bench](tb/array_shifter_tb.sv) |

## Following a word through the chain

The input drives `stages[0]`. At each enabled rising edge, every register samples the previous value of its input. A word reaches `stages[8]` on the eighth enabled edge. Deasserting `shn` pauses the chain.

The array version uses blocking assignments in ascending index order. Each iteration can read the value just written by the preceding iteration, allowing a new sample to propagate through the entire array in one clock event. This makes assignment order important when comparing the two descriptions.

The testbenches use a 10 ns clock period and exercise changes to data and enable. The structural chain also depends on the four-bit register module.
