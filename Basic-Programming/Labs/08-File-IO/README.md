[University Projects](../../../README.md) / Basic Programming / Labs

# Lab 08 · File input and output

The first four exercises read [a short text sample](input.txt). Compare how each moves the file position and handles the fixed 100-byte buffer.

| Source | Exercise |
| --- | --- |
| [01_reverse_block.c](01_reverse_block.c) | Read a block with fread and reverse its bytes. |
| [02_reverse_stream.c](02_reverse_stream.c) | Read individual characters into descending positions. |
| [03_skip_bytes.c](03_skip_bytes.c) | Use fseek to skip alternate bytes before reversal. |
| [04_append.c](04_append.c) | Open a destination in append mode and write text. |
| [06_records/student_lookup.c](06_records/student_lookup.c) | Read student records into a linked list and search by numeric ID. |
| [input2.bmp](input2.bmp) | A 50 by 50 bitmap supplied with the lab materials. |

The record exercise has its own [fictional sample](06_records/input.txt). Its first line is the record count, followed by six lines per student. The two input files have different formats.
