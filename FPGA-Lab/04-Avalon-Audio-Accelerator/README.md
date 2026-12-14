[University Projects](../../README.md) / [FPGA Lab](../) / Lab 04

# Avalon audio averaging accelerator

**Design in progress** · Verilog and C

The goal is to compute a mean for each block of audio samples and display the results as bars on a VGA screen. The [C routine](software/plot_audio.c) divides the input buffer into 25 groups, scales the means against the largest value and draws the bars.

## Hardware design

| Component | Role |
| --- | --- |
| [Avalon-MM slave](rtl/avalon_MM_slave.v) | Holds the start flag, block count, block size, base address and completion flag |
| [Controller](rtl/ACC_CU_MAIN.v) | Sequences memory reads, accumulation and output writes |
| [Datapath](rtl/ACC_DP.v) | Tracks the address and counters, adds samples and divides the sum by the block size |
| [Interface wrapper](rtl/accelerator.v) | Defines the control, memory and streaming ports |

The [memory master](rtl/avalon_MM_master.v) and [streaming source](rtl/avalon_ST_source.v) still contain unfinished logic. The [drafts](drafts) include an alternate controller and a separate top-level sketch. The C routine depends on the lab application's audio buffer and timestamp functions.
