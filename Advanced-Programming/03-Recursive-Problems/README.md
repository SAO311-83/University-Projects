[University Projects](../../README.md) / [Advanced Programming](../) / Project 03

# Three recursive problems

Each exercise has an independent C++ entry point. The three programs use recursion to construct an expression, split a range, and search a set of possible purchases.

## 01 · Nested fractions

[Source](01_nested_fractions.cpp) · [Loop-based variant](variants/fractions_with_loops.cpp)

The input is the depth of an expression. At the deepest level, the program pairs consecutive integers into LaTeX fractions. As the calls return, each level combines the smaller expressions into the numerator and denominator of a larger fraction.

## 02 · Gift distribution

[Source](02_gift_distribution.cpp) · [Alternative version](variants/gift_distribution.cpp)

The input consists of a family size, a row of ages, and a row of gift amounts. The algorithm starts with the oldest person, divides the family into smaller ranges, and accumulates the money each person receives. The output follows the original family order.

## 03 · Menu selection

[Source](03_menu_selection.cpp) · [First search](variants/menu_search.cpp) · [Alternative search](variants/menu_alternative.cpp)

The first line gives the item count, discount percentage, minimum spend, and discount cap. Each subsequent line contains an item name and price. The search explores taking or skipping each item. After exploring a selection, it removes the last item and restores the previous total before taking the other branch.
