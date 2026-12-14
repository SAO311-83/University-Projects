[University Projects](../../README.md) / [Advanced Programming](../) / Project 00

# Caesar cipher

[The program](main.cpp) shifts letters around the alphabet while preserving spaces and the distinction between uppercase and lowercase letters. It reduces the shift modulo 26 before applying it.

## Example input

```text
Zebra Crossing
3
Encrypt
```

The first letter wraps from `Z` to `C`. The lowercase `e` shifts to `h`. The program reads a full line of text, then an integer shift and a direction. Use `Decrypt` to reverse the shift.

This introductory exercise assumes English letters and spaces. It illustrates character arithmetic and wraparound.
