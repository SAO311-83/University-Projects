[University Projects](../../README.md) / [Control Systems Lab](../) / Lab 03

# Time response measurements

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

Niaz Malekbarmi and Arman Ouraie

We built circuits with resistors, capacitors and operational amplifiers and measured the input and output on an oscilloscope. For the first-order circuit, we measured a time constant of 90 ms and a gain of about −1.98. The calculated values were 100 ms and −2.

## Second-order response

The [MATLAB script](matlab/part1.m) plots the step response and root locus for the undamped case. The four saved plots show how the response changes with damping.

[Plot 1](plots/response-1.png) · [Plot 2](plots/response-2.png) · [Plot 3](plots/response-3.png) · [Plot 4](plots/response-4.png)

We used a square wave to measure rise time, settling time and overshoot at three gains. A triangular wave let us compare the steady-state error at two gains. The last circuit used two integrators in a negative feedback loop.

## Lab records

The [measurement notes](notes/measurement-notes.pdf) include the English translation and the original notes. They record 53% overshoot for the last square wave test. The final report lists 54%.

The original cover says Lab 2, while the summary and experiment files identify Lab 3. The script retains the trailing text `yyy` after `rlocus(G);`.
