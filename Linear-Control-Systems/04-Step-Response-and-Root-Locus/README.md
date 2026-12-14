[University Projects](../../README.md) / [Linear Control Systems](../) / Task 04

# Step response and root locus

These exercises study how a transfer function shapes a step response and how closed-loop poles move as the gain changes.

## Step responses

Each Simulink model connects a step input to a scope through one or more transfer functions.

| Model | Transfer function |
| --- | --- |
| [Question 2](simulink/Q2.slx) | `1 / (s + 2)` followed by `1 / (s + 0.5)` |
| [Question 3](simulink/Q3.slx) | `4 / (s² + 2s + 4)` |
| [Question 4](simulink/Q4.slx) | `64 / (s² + 8s + 64)` |

## Root locus

[Question 5, part 1](matlab/Task4Q5part1.m) sweeps 1,000 gain values from −10 to 10 and plots the roots of the characteristic polynomial. [Part 2](matlab/Task4Q5part2.m) uses MATLAB’s `rlocus`. The denominator ends in `0.5` in part 1 and `05` in part 2, so the two scripts describe different systems.

[Question 6](matlab/Task4Q6.m) plots the root locus of `(s − 1) / (s³ + 5s² + 15s + 18)` with a damping and natural frequency grid.
