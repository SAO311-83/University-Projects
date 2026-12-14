[University Projects](../../README.md) / [Linear Control Systems](../) / Task 01

# MATLAB fundamentals

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

Niaz Malekbarmi and Arman Ouraie

Two short MATLAB exercises cover matrix operations and plotting.

## Matrix operations

[Question 1](matlab/task1Q1.m) reads two 4 × 3 matrices, A and B. It uses the sum of `A(2,2)` and `B(3,1)` to choose an operation.

| Sum | Result |
| --- | --- |
| Above 15 | Multiply A by the transpose of B to get a 4 × 4 matrix. |
| Below 15 | Add the smallest entry of A to the smallest entry of B. |
| Equal to 15 | Display a message asking for another input. |

## Sine plot

[Question 2](matlab/p2.m) takes a vector of x values and plots `sin(x)` with axis labels, a legend and a grid.
