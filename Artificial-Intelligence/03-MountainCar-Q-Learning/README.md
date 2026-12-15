# Q-learning for MountainCar

[University Projects](../../README.md) · Artificial Intelligence · CA3

[Main notebook](mountaincar.ipynb) · [Alternative implementation](mountaincar-alternative.ipynb) · [English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

The car cannot climb the right hill directly. It first has to build momentum by moving back and forth. The agent divides position and velocity into bins and learns a value for each action in each bin.

## What the agent learned

In the main notebook’s saved 100-episode evaluation, the mean return was **−130.02**. The best episode scored −108 and the worst scored −170. The surface below shows the highest action value at each position and velocity.

![Learned state value over position and velocity](state-values.png)

## Experiments

- Compare constant exploration with linear, exponential and logarithmic decay.
- Change the grid resolution to see how it affects learning.
- Compare reward functions and examine how an agent can earn extra reward without reaching the flag.

The main notebook uses Gym, NumPy and Matplotlib. Pygame provides the interactive display. The alternative version supports Gymnasium, Gym and a local implementation of the environment. Its written explanations and ten answers are available in both reports.
