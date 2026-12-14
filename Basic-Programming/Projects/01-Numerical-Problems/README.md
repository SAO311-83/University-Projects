[University Projects](../../../README.md) / Basic Programming / Projects

# Numerical problems in C

Four small programs explore how a mathematical model translates into a loop, a lookup table, or a formula. Each source file has its own entry point.

| Problem | Inputs | Approach |
| --- | --- | --- |
| [Trampoline placement](trampoline.c) | Office number and initial jump height | Decode the floor and room, group rooms in blocks of four, then count height increments. |
| [Calorie balance](calorie_balance.c) | Number of days and one meal code per day | Accumulate values for ten meal codes and compare the sum with a fixed expenditure of 100 units per day. |
| [Cubic root scan](cubic_scan.c) | Three coefficients and a positive step size | Look for changes of sign between adjacent samples of a monic cubic. |
| [Cubic formula](cubic_formula.c) | Four coefficients, with a nonzero leading coefficient | Use a discriminant to select a real or complex root calculation. |

## Comparing the cubic methods

For the polynomial $x^3 - 6x^2 + 11x - 6$, the scan takes `-6 11 -6` followed by a step size. The formula version takes `1 -6 11 -6`, including the leading coefficient.

The scan reports the left endpoint of an interval when the product of its endpoint values is negative. A root exactly on the sampling grid can therefore go undetected. A repeated root can also touch zero without changing sign. These limitations make the two approaches useful to compare.
