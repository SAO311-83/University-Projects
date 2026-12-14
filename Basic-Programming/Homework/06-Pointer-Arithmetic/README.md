[University Projects](../../../README.md) / Basic Programming / Homework

# Homework 06 · Pointer arithmetic

[Pointer offsets](pointer_offsets.c) explores the difference between an address and the integer stored there. The exercise allocates space for 100 integers and fills element `i` with `3 * i + 1`.

| Expression | Meaning |
| --- | --- |
| `a` | Base address of the allocated array |
| `a + 4` | Address of the fifth element |
| `*(a + 4)` | Value at that position, 13 |
| `a[99]` | Last element, 298 |

The final offset goes beyond the permitted one-past-the-end pointer. The listing is a pointer-tracing exercise and includes invalid address operations.
