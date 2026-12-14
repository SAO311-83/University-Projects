[University Projects](../../README.md) / [Object-Oriented Modeling of Digital Systems](../) / CA01

# Gate-level simulator

Niaz Malekbarmi and Arman Ouraie

We built a C++ simulator that reads a small Verilog circuit, assigns values to its input wires and prints the output wires at each time step. The example uses a three-bit adder netlist.

## Following a signal

The [netlist](src/ver.v) defines the lowest sum bit with this line.

```verilog
xor #(5) x1(c0, a0, b0);
```

The parser creates an XOR gate with a delay of five time units. Its inputs are `a0` and `b0`, and its output is `c0`. The simulator waits until the inputs have been stable for the gate delay before evaluating the gate. A change on the output updates its timestamp for the next gate.

| File | Role |
| --- | --- |
| [CA01.cpp](src/CA01.cpp) | Implements wires, AND, OR and XOR gates, the parser and the simulation loop. |
| [ver.v](src/ver.v) | Defines six inputs, four outputs and ten gates. AND, OR and XOR delays are 3, 4 and 5 time units. |
| [inputs.txt](src/inputs.txt) | Assigns a value to each input by name. The supplied example sets all six inputs to 1. |

The C++17 program reads both files from the current directory. The parser expects two-input gates with explicit delays and an output list in the module header. The sample netlist generates the second carry from `a1 AND b1` alone, so it omits carry propagation from the lowest bit at that stage.

## Event-driven example

A [separate prototype](examples/event-driven.cpp) uses a priority queue to process changes in time order. It connects two inputs to an AND gate directly in C++ and schedules the initial values at time zero. It has its own `main` function.
