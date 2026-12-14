[University Projects](../../README.md) / [Advanced Programming](../) / Project 01

# Task tracker

A command-line tracker for work shared across employees. A new task begins in `TODO`, its first assignment moves it to `ONGOING`, and `finish_task` sets it to `DONE`.

## Example session

```text
add_task layout 2
add_task review 1
add_employee Riley
add_employee Morgan
assign_employee layout Riley
assign_employee layout Morgan
assign_employee review Riley
report ongoing
finish_task review
report employee Riley
report all
```

The three reports answer different questions. The ongoing report lists tasks by ascending priority number and then by name. The employee report separates completed work from active assignments. The overall report counts tasks in each state.

## Data model

[main.cpp](main.cpp) keeps three maps in memory. One stores priority and state for each task. The other two index the same assignments by employee and by task, so either report can look up the relevant names directly.

The [parser prototype](prototype/command_parser.cpp) shows an earlier experiment with individual commands.
