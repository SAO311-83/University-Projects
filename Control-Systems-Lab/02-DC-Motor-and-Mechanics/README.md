[University Projects](../../README.md) / [Control Systems Lab](../) / Lab 02

# DC motor and mechanical models

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

Niaz Malekbarmi and Arman Ouraie

We applied a 1 V step to a DC motor model and compared armature current, shaft speed and position across four methods. We then used mechanical models to study motion under gravity, friction and spring forces.

## DC motor

| Method | Files |
| --- | --- |
| Gains and integrators | [Motor parameters](matlab/motor.m) and [Simulink model](simulink/motor/Motor.slx) |
| Transfer functions | [Current, speed and position](matlab/az2Q3P1.m) |
| Numerical integration | [Motor equations with ode45](matlab/azQ3P2.m) |
| Physical components | [Simscape circuit](simulink/motor/az2Q4.slx) and [second model](simulink/motor/Part4.slx) |

The original scripts use slightly different values for the damping coefficient `B`. The parameter and transfer function files use `3.05077e-6`. The numerical model uses `3.5077e-6`.

## Mechanical systems

The [first](simulink/mechanics/part3.slx) and [second](simulink/mechanics/part5.slx) models use prismatic joints. The [joint model](simulink/mechanics/jointModels.slx) also includes a revolute joint.

The report compares the free motion of a pendulum with its response to target angles of 30° and 150°. Both versions of the controller model are included in [az2Q5P4.slx](simulink/mechanics/az2Q5P4.slx) and [az2Q5P4-alt.slx](simulink/mechanics/az2Q5P4-alt.slx).
