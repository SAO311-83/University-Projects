[University Projects](../../README.md) / [Linear Control Systems](../) / Task 06

# Stability and controller design

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

Niaz Malekbarmi and Arman Ouraie

This project compares frequency response, root locus and step response. The last two questions use the same plant to design controllers for different targets.

## Stability analysis

| Question | MATLAB files |
| --- | --- |
| 1 | [Gain and phase margins](matlab/Task6Q1.m) and [a comparison of three plots](matlab/Task6Q1part3.m) |
| 2 | [Bode and Nyquist plots](matlab/Task6Q2.m) for a system with poles at ±j |
| 3 | [Logarithmic Nyquist plot](matlab/Task6Q3part1.m), [closed-loop step response](matlab/Task6Q3part2.m) and [side-by-side plots](matlab/Task6Q3part3.m) |

## Controller design

Both designs target a steady-state step error of at most 0.01.

- [Question 4](matlab/Task6Q4.m) uses a lag controller with an integrator and sets a 30% limit on overshoot.
- [Question 5](matlab/task6Q5.m) combines integral action and phase lead to target a phase margin of at least 55°.

The [saved MATLAB sessions](sessions) accompany the design work. The report includes the calculations and the response plots. Additional scripts cover a [Nyquist example](matlab/extraNyquist.m), [margins and step response](matlab/extraMarginAndStep.m) and an [earlier margin calculation](matlab/drafts/alternateMargin.m).

[nyqlog.m](matlab/nyqlog.m) is a logarithmic Nyquist plotting function by Trond Andresen at NTNU. Its header permits non-commercial distribution with attribution.
