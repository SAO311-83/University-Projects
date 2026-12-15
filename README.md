# University Projects

**Arman Ouraie** · College of Engineering, University of Tehran

My engineering coursework at the University of Tehran covers artificial intelligence, embedded systems, communication systems, control systems, analog electronics, digital logic and software development. Each project includes a guide to the design and its source files.

## [Hardware Design for Artificial Intelligence Applications](Hardware-for-AI) · PyTorch, ONNX, Verilog and cocotb

| Assignment | Focus |
| --- | --- |
| [07 · Pruning and embedded inference](Hardware-for-AI/07-Pruning-and-Embedded-Inference) | Compare pruning during and after training, then explore exported ONNX models and C inference. |
| [09 · Calibrated quantization](Hardware-for-AI/09-Calibrated-Quantization) | Measure how the number of calibration batches changes activation ranges and quantization steps. |
| [10 · Bit-serial and zero-skip accelerators](Hardware-for-AI/10-Bit-Serial-and-Zero-Skip-Accelerators) | Compare three accelerator architectures on the same linear layer using RTL simulation. |

## [Artificial Intelligence](Artificial-Intelligence) · Python and PyTorch

| Project | Focus |
| --- | --- |
| [01 · Snake with portals](Artificial-Intelligence/01-Snake-Search) | Compare five search strategies across ten maps with portals and walls. |
| [02A · Melody reconstruction](Artificial-Intelligence/02A-Genetic-Melody-Reconstruction) | Evolve a sequence of pitches and listen to two synthesized versions. |
| [02B · Checkers](Artificial-Intelligence/02B-Checkers-Minimax) | Measure how alpha-beta pruning changes the time needed to choose moves. |
| [03 · MountainCar](Artificial-Intelligence/03-MountainCar-Q-Learning) | Train a Q-learning agent and compare exploration schedules, grid sizes and rewards. |
| [04 · Classification](Artificial-Intelligence/04-Classification) | Predict message loss, spam, burnout, route safety and music preferences. |
| [05 · XOR with PyTorch](Artificial-Intelligence/05-PyTorch-XOR) | Train a small neural network and visualize its decision boundary. |

## [Core-Based Embedded System Design](Core-Based-Embedded-System-Design) · RISC-V, Verilog, SystemVerilog and C++

| Assignment | Focus |
| --- | --- |
| [01 · AFTAB, memory and GPIO polling](Core-Based-Embedded-System-Design/01-AFTAB-and-GPIO) | Connect a RISC-V processor to memory and use GPIO polling for factorials and 2 × 2 matrix products. |
| [02 · CV32E40P and interrupt-driven GPIO](Core-Based-Embedded-System-Design/02-Interrupt-Driven-GPIO) | Handle input interrupts and stream a 3 × 3 matrix through GPIO. |
| [03 · Matrix multiplication accelerator](Core-Based-Embedded-System-Design/03-Matrix-Multiplication-Accelerator) | Compare a software product with the output of a memory-mapped 4 × 4 accelerator. |

## [Object-Oriented Modeling of Digital Systems](Object-Oriented-Modeling-of-Digital-Systems) · C++, Verilog and SystemC

| Assignment | Focus |
| --- | --- |
| [01 · Gate-level simulator](Object-Oriented-Modeling-of-Digital-Systems/01-Gate-Level-Simulator) | Read a Verilog netlist in C++ and trace output changes as gate delays expire. |
| [02 · Four-input logic circuit](Object-Oriented-Modeling-of-Digital-Systems/02-Four-Input-Logic-Circuit) | Model a Boolean function with five gate objects and evaluate it until the wires settle. |
| [03 · Approximate multiplier](Object-Oriented-Modeling-of-Digital-Systems/03-Approximate-Multiplier) | Model a 16-bit multiplier in SystemC using an 8-bit radix-2 core and a behavioral alternative. |

## [Principles of Communication Systems](Communication-Systems) · MATLAB

| Assignment | Focus |
| --- | --- |
| [01 · Analog modulation and signal recovery](Communication-Systems/01-Analog-Modulation) | Compare six modulation schemes using four recordings and a 400 Hz tone. |
| [02 · Channel noise and uniform quantization](Communication-Systems/02-Noise-and-Quantization) | Compare signal recovery at four noise levels and measure quantization error. |

## [Control Systems Lab](Control-Systems-Lab) · MATLAB, Simulink and Simscape

| Lab | Focus |
| --- | --- |
| [01 · Poles, zeros and feedback](Control-Systems-Lab/01-Poles-Zeros-and-Feedback) | Compare step, impulse and sine wave responses and study pole cancellation. |
| [02 · DC motor and mechanical models](Control-Systems-Lab/02-DC-Motor-and-Mechanics) | Model a motor in four ways and control the angle of a pendulum. |
| [03 · Time response measurements](Control-Systems-Lab/03-Time-Response-Measurements) | Compare oscilloscope readings with calculated rise time, settling time and overshoot. |
| [04 · DC motor frequency response](Control-Systems-Lab/04-DC-Motor-Frequency-Response) | Use encoder signals and a frequency sweep to estimate motor speed and bandwidth. |
| [05 · Curve fitting](Control-Systems-Lab/05-Curve-Fitting) | Load nine data points into the MATLAB Curve Fitting app. |

## [Linear Control Systems](Linear-Control-Systems) · MATLAB and Simulink

| Task | Focus |
| --- | --- |
| [01 · MATLAB fundamentals](Linear-Control-Systems/01-MATLAB-Fundamentals) | Work with matrices and plot a sine wave. |
| [04 · Step response and root locus](Linear-Control-Systems/04-Step-Response-and-Root-Locus) | Compare three Simulink models and trace poles as gain changes. |
| [05 · Bode plots](Linear-Control-Systems/05-Bode-Plots) | Compare a frequency sweep with MATLAB’s Bode plot. |
| [06 · Stability and controller design](Linear-Control-Systems/06-Stability-and-Controller-Design) | Use Nyquist plots and design controllers for error, overshoot and phase margin targets. |

## [FPGA Lab](FPGA-Lab) · Verilog, SystemVerilog and MATLAB

| Lab | Focus |
| --- | --- |
| [01 · UART audio link](FPGA-Lab/01-UART-FIR-Audio) | Trace audio samples from a serial connection through a 64-tap FIR filter. |
| [02 · DE2 Media Computer](FPGA-Lab/02-DE2-Media-Computer) | Explore the course reference design for a Nios II system and its peripherals. |
| [03 · FIR architectures](FPGA-Lab/03-FIR-Architectures) | Compare throughput and FPGA resource use in serial and parallel filters. |
| [04 · Avalon audio accelerator](FPGA-Lab/04-Avalon-Audio-Accelerator) | Study a partial hardware design for averaging audio samples and a C routine for VGA output. |

## [Digital Electronics](Digital-Electronics) · HSPICE, S-Edit and L-Edit

| Project | Design question |
| --- | --- |
| [01 · MOSFETs and CMOS gates](Digital-Electronics/01-MOSFET-and-CMOS-Gates) | How does PMOS width shift an inverter’s switching point? |
| [02 · OAI21 gate](Digital-Electronics/02-OAI21-Gate) | How do input transitions and temperature affect delay? |
| [03 · CMOS logic styles](Digital-Electronics/03-CMOS-Logic-Styles) | How do static CMOS and DCVSL compare, and why does a dynamic NAND lose charge? |
| [04 · 101 sequence detector](Digital-Electronics/04-Sequence-Detector) | How fast can a register and its next-state logic detect overlapping matches? |
| [05 · NAND and counter layouts](Digital-Electronics/05-IC-Layout) | How do a NAND gate and a four-bit counter translate into physical layouts? |

## [Electronics I](Electronics-I) · OrCAD and PSpice

The final project builds a three-stage transistor amplifier from the load back to the source. The [English report](Electronics-I/reports/electronics-i-en.pdf) and [Persian submission](Electronics-I/reports/electronics-i-fa.pdf) cover all three designs.

| Design | What to explore |
| --- | --- |
| [01 · Output stage](Electronics-I/01-Output-Stage) | Set the DC operating point and choose the load for a 50 kΩ input resistance. |
| [02 · Two-stage amplifier](Electronics-I/02-Two-Stage-Amplifier) | Balance the swing limits and compare waveforms as the input amplitude increases. |
| [03 · Three-stage amplifier](Electronics-I/03-Three-Stage-Amplifier) | Trace the source resistance and individual stage gains through the complete circuit. |

## [Logic Circuits](Logic-Circuits) · SystemVerilog

| Project | What to explore |
| --- | --- |
| [01 · CMOS gates and multiplexers](Logic-Circuits/01-CMOS-and-Multiplexers) | Compare four ways to select one of four inputs, from transistor switches to a mux tree. |
| [02 · Two-bit adders](Logic-Circuits/02-Two-Bit-Adders) | Follow carry propagation through NOR and multiplexer designs under the same input transitions. |
| [03 · 16-bit ALU](Logic-Circuits/03-16-Bit-ALU) | Compare behavioral and dataflow descriptions with their archived Yosys gate counts. |
| [04 · Registers and shift chains](Logic-Circuits/04-Registers-and-Shifters) | See how assignment order affects the movement of data through clocked stages. |
| [05 · Restoring divider](Logic-Circuits/05-Restoring-Divider) | Trace an 8-bit division through its datapath and controller in the [illustrated report](Logic-Circuits/05-Restoring-Divider/reports/divider-design.pdf). |

## [Advanced Programming](Advanced-Programming) · C++

| Project | What to explore |
| --- | --- |
| [00 · Caesar cipher](Advanced-Programming/00-Caesar-Cipher) | Shift letters with wraparound while preserving case and spaces. |
| [01 · Task tracker](Advanced-Programming/01-Task-Tracker) | Index tasks by employee and employees by task to generate three reports. |
| [02 · Table reservations](Advanced-Programming/02-Table-Reservations) | Rank seats by distance and location, then manage capacity and waiting lists. |
| [03 · Recursive problems](Advanced-Programming/03-Recursive-Problems) | Build nested fractions, distribute gifts, and search for a menu within a budget. |
| [04 · Exam generator](Advanced-Programming/04-Exam-Generator) | Turn answer history into a personalized practice test. |
| [05 · Balloon Defense](Advanced-Programming/05-Balloon-Defense) | Explore an SFML team game with a tile map, timed waves, and three tower types. |
| [06 · UTrello](Advanced-Programming/06-UTrello) | Follow a calendar from a command-line prototype to a web application with shared invitations. |

## [Basic Programming](Basic-Programming) · C

### Projects

| Project | What to explore |
| --- | --- |
| [01 · Numerical problems](Basic-Programming/Projects/01-Numerical-Problems) | Compare a sign-change scan with a formula for cubic roots, then explore two small arithmetic models. |
| [02 · Hokm](Basic-Programming/Projects/02-Hokm) | Follow a trick from the opening lead to the winning card in a four-player terminal game with three bots. |
| [03 · Command-line microblog](Basic-Programming/Projects/03-Microblog) | Trace a command from text input to an update in a linked list of users or posts. |

### Homework

[03 · Functions and sequences](Basic-Programming/Homework/03-Functions) &nbsp; / &nbsp;
[04 · Sorting and counting](Basic-Programming/Homework/04-Arrays) &nbsp; / &nbsp;
[06 · Pointer arithmetic](Basic-Programming/Homework/06-Pointer-Arithmetic)

### Labs

| Lab | Topics |
| --- | --- |
| [03 · Control flow](Basic-Programming/Labs/03-Control-Flow) | Loops, menus, and a number guessing game |
| [04 · Functions and scope](Basic-Programming/Labs/04-Functions-and-Scope) | Recursion, shared headers, and local variables |
| [05 · Arrays and strings](Basic-Programming/Labs/05-Arrays-and-Strings) | Matrix transposition, backward searches, and character masking |
| [06 · Pointers](Basic-Programming/Labs/06-Pointers) | Indirection, array traversal, and string comparison |
| [07 · Dynamic memory](Basic-Programming/Labs/07-Dynamic-Memory) | Allocation, resizing, and object lifetime |
| [08 · File input and output](Basic-Programming/Labs/08-File-IO) | Block reads, stream positions, and record parsing |
| [09 · Linked lists](Basic-Programming/Labs/09-Linked-Lists) | Insertion, lookup, and deletion of student records |

## Reading the code

The numbering follows the original coursework. Many exercises have their own entry points, and some are incomplete drafts or debugging examples. The code has been organized and translated into English for this collection. Student records use fictional data.
