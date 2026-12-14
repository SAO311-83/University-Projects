[University Projects](../../README.md) / [Advanced Programming](../) / Project 02

# Table reservations

A C++ seating simulation that ranks tables using their locations, the student's social preferences, and available seats. Students can request a specific table or let the program select one. Full tables have waiting lists.

## How tables are ranked

[The scoring function](main.cpp) uses Manhattan distance on the seating grid. It adds the distance to the student's designated rival, subtracts the distance to their friend, then adds a location bonus. An unseated person's distance contributes zero.

| Location | Bonus |
| --- | ---: |
| Window | 6 |
| Door | 4 |
| Middle | 2 |

For example, a window table two steps from a friend and five steps from a rival scores `5 - 2 + 6 = 9`.

## Inputs and commands

The first file argument describes [tables](examples/tables.csv) by ID, coordinates, capacity, and type. The second describes [fictional students](examples/students.csv) by ID, name, friend ID, and rival ID.

```text
enter 1
reserve_table 1 1
reserve_table 2
show_table_info 1
switch 1
exit 2
```

The optional second number in `reserve_table` selects a specific table. The [alternate implementation](alternate/reservations.cpp) preserves a different approach to handling departures and queue updates.
