#include <stdio.h>
#include <stdlib.h>

#define ZERO 0
#define ONE 1
#define READ_CHAR_SIZE 100
#define WRITE_CHAR_SIZE 100
#define INPUT_TXT_ADDRESS "input.txt"
#define OUTPUT_FILE_ADDRESS "out.txt"

char *read_input_file() {
    char *in_order_array = (char *)malloc(READ_CHAR_SIZE * sizeof(char));
    FILE *input = fopen(INPUT_TXT_ADDRESS, "r");
    fread(in_order_array, sizeof(char), READ_CHAR_SIZE, input);
    fclose(input);
    return in_order_array;
}

int main() {
    char *DataToAppend = read_input_file();
    FILE *out = fopen(OUTPUT_FILE_ADDRESS, "a");
    fputs(DataToAppend, out);
    fclose(out);
    return 0;
}
