# Finding a path through Snake portals

[University Projects](../../README.md) · Artificial Intelligence · CA1

[Search notebook](snake.ipynb) · [Game rules](game.py) · [Browser interface](index.html) · [Ten maps](maps)

A path to the next apple can leave the snake trapped behind its own tail. The solver keeps the entire body and the remaining apples in each search state. It also accounts for walls, portals and moves that wrap around the board.

## Search strategies

The notebook compares breadth-first search, depth-limited depth-first search, iterative deepening, A* and weighted A*. The heuristics use the remaining apple count or distances on a board with wrapping edges.

The saved results for [map 01](maps/map01.txt) show how the search order changes the work needed to find a path.

| Search | Moves | Visited nodes |
| --- | ---: | ---: |
| Breadth-first | 25 | 195 |
| Depth-first | 43 | 102 |
| Iterative deepening | 25 | 2,375 |
| A* with Manhattan distance | 25 | 25 |
| Weighted A* with Manhattan distance and weight 1.5 | 27 | 27 |

## Local setup

Open the notebook in Jupyter with Python, IPython and `websockets`. Keep this folder as the working directory. The last cell starts a local server on port 8765 and opens the English interface in a browser. The interface supports manual play, automated search and batch comparisons.
