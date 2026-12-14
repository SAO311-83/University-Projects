[University Projects](../../README.md) / [Control Systems Lab](../) / Lab 01

# Poles, zeros and feedback

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

Niaz Malekbarmi and Arman Ouraie

We compared systems with different poles and zeros. In one example, a sine wave at 4 rad/s makes the response grow, while a sine wave at 5 rad/s gives a bounded response. The Simulink models show how feedback changes response speed and why an error in cancelling an unstable pole matters.

## MATLAB studies

| Script | Comparison |
| --- | --- |
| [Sine wave input](matlab/az1Q1.m) | Response of `2/(s² + 16)` to `3 sin(5t)`. The script calls this system G1 and the report calls it G3. |
| [Pole locations](matlab/az1Q2P1.m) | Step responses of four systems with different time constants and orders. |
| [Zeros](matlab/az1Q2P2.m) | Undershoot with and without a right-half-plane zero. |
| [Dominant poles](matlab/az1Q2P3.m) | Separate plots of G15, G16 and G17. |
| [Overlaid responses](matlab/az1Q2P4.m) | The same three systems on one set of axes. |
| [Step and impulse](matlab/az1Q2P5.m) | Two responses of G18 over ten seconds. |

## Simulink models

- [Feedback](simulink/p1Q3.slx) compares open and closed loops as the time constant changes.
- [Pole cancellation](simulink/p1Q4.slx) compares the effect of changing the controller for stable and unstable plants.
