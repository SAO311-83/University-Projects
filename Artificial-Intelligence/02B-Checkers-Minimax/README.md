# Checkers with minimax and alpha-beta pruning

[University Projects](../../README.md) · Artificial Intelligence · CA2B

[Main notebook](checkers.ipynb) · [Alternative experiments](comparison.ipynb)

The player searches possible moves and replies, then scores the board from White’s perspective. The score accounts for pieces, kings, advancement, board position, mobility and captures. Alpha-beta pruning skips branches that cannot change the decision.

## How much time did pruning save?

The main notebook records games at search depths 1 through 6. At depth 6, both games reached the 150-move limit and ended in a draw. The saved run took **2,454.47 seconds** with plain minimax and **295.89 seconds** with pruning. There was one game per method at that depth.

![Time per game by search depth for minimax with and without pruning](search-time.png)

The alternative notebook separates the opening move from full games and counts visited nodes. Both notebooks use Python, Pygame and Matplotlib. Open them from this folder so Pygame can find the [king marker](assets/crown.png). Interactive play needs a graphical display.
