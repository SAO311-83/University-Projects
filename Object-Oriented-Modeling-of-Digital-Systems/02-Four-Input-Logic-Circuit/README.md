[University Projects](../../README.md) / [Object-Oriented Modeling of Digital Systems](../) / CA02

# Four-input logic circuit

Arman Ouraie

This C++ model implements a four-input Boolean function using two AND gates, one XOR gate and two OR gates. The [handwritten Karnaugh map and circuit](design/karnaugh-map.jpg) show how the three terms connect to the output.

```text
W = (A AND C) OR (C XOR D) OR (B AND D)
```

## Signal path

```mermaid
flowchart LR
    A --> AC["AND"]
    C --> AC
    C --> CD["XOR"]
    D --> CD
    B --> BD["AND"]
    D --> BD
    AC --> O1["OR"]
    CD --> O1
    O1 --> O2["OR"]
    BD --> O2
    O2 --> W
```

[CA02.cpp](src/CA02.cpp) reads the first four characters of [input.txt](src/input.txt) in the order `A B C D`. The supplied value `1000` sets A high and the other three inputs low. The program looks for the file in the current directory.

Each gate records whether its output changed. The circuit evaluates the gates repeatedly until a full pass leaves all outputs unchanged, then prints W. The wire model also represents an unknown value with `x`.

## SystemC example

The main circuit uses standard C++. A separate [hello.cpp](examples/systemc/hello.cpp) and [Makefile](examples/systemc/Makefile) demonstrate a minimal SystemC program. The Makefile reads the include and library paths from `SYSTEMC_HOME`.
