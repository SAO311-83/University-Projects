[University Projects](../../README.md) / [Linear Control Systems](../) / Task 05

# Bode plots

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

Niaz Malekbarmi and Arman Ouraie

This exercise compares two ways to draw the Bode plot of `G(s) = (5/8)s / (s² + (5/8)s + 0.5)`.

| Method | MATLAB script | Saved plot |
| --- | --- | --- |
| Evaluate the numerator and denominator at 1,000 frequencies from 0.01 to 100 rad/s | [Part B](matlab/Task5Q1B.m) | [Magnitude and phase](plots/Q1B.jpg) |
| Create a transfer function and call `bode` | [Part C](matlab/Task5Q1C.m) | [Bode diagram](plots/Q1C.jpg) |

![Magnitude and phase calculated from the transfer function](plots/Q1B.jpg)

An [earlier example](matlab/drafts/alternateBode.m) uses the same approach for `1 / (s² + 3s + 2)`. The original report stops partway through part E.
