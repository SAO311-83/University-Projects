[University Projects](../../../README.md) / Basic Programming / Labs

# Lab 09 · Linked student records

Each numbered file is a separate stage in building a singly linked list. The sequence starts with one allocated record and ends with deletion by student ID.

| Source | Exercise |
| --- | --- |
| [01_record.c](01_record.c) | Declare the student structure and allocate a node. |
| [02_head.c](02_head.c) | Initialize a head node and identify the end of a list. |
| [03_insert.c](03_insert.c) | Link a new record into the list at a specified position. |
| [04_load.c](04_load.c) | Parse records from a text file and traverse the list. |
| [05_search.c](05_search.c) | Compare numeric student IDs to find a record. |
| [06_remove.c](06_remove.c) | Locate a record, update the preceding link, and release the node. |

## Data format

The [sample file](input.txt) uses fictional names, IDs, and marks. The first line gives the record count. Each record then occupies six lines in this order — first name, last name, ID, midterm mark, final mark, and homework mark.
