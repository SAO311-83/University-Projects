[University Projects](../../../README.md) / Basic Programming / Labs

# Lab 07 · Dynamic memory

These are memory-tracing examples. Several deliberately expose questions about pointer lifetime, allocation size, and ownership. Some operations have undefined behavior.

| Source | Exercise |
| --- | --- |
| [01_resize.c](01_resize.c) | Compare allocation through malloc and realloc with a null pointer. |
| [02_lifetime.c](02_lifetime.c) | Inspect a pointer after freeing an array and identify an invalid access. |
| [03_growth.c](03_growth.c) | Grow a buffer in increments of 500,000 integers. |
| [04_matrix.c](04_matrix.c) | Study row-by-row allocation and release of a matrix. |
| [05_byte_view.c](05_byte_view.c) | View integer storage through a character pointer and track the allocation base. |
| [variants/resize.c](variants/resize.c) | Alternative allocation example with a final release. |
| [variants/lifetime.c](variants/lifetime.c) | Compare an access after free at a different index. |
