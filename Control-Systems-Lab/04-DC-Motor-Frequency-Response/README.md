[University Projects](../../README.md) / [Control Systems Lab](../) / Lab 04

# DC motor frequency response

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

Niaz Malekbarmi and Arman Ouraie

We measured when a DC motor starts turning, used encoder pulses to estimate speed and compared its response with and without a load. The motor started turning at about 3.12 V in both directions.

With a 6 V offset, the motor kept turning through the low half of the cycle. At 3 V it stopped during that part of the cycle.

## Frequency sweep

| Measurement | MATLAB calculation | Saved plot |
| --- | --- | --- |
| Magnitude | [Convert the output-to-input voltage ratio to decibels](matlab/magnitude.m) | [Magnitude](plots/magnitude.png) |
| Phase | [Convert the measured delay to degrees](matlab/phase.m) | [Phase](plots/phase.png) |

The magnitude plot covers 0.1 to 2 Hz. The phase plot uses readings up to 6 Hz. The delay was hard to measure at 20 Hz and could not be measured at 45 Hz.

The report estimates a cutoff frequency of 0.8 Hz and compares the time constants from the step response (0.16 s) and frequency response (0.199 s).
