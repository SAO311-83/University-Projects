#include <stdio.h>
#include <stdlib.h>

#define ZERO 0
#define ONE 1
#define MAX_S 100
#define READ_CHAR_SIZE 100
#define WRITE_CHAR_SIZE 100
#define INPUT_TXT_ADDRESS "input.txt"
#define OUTPUT_FILE_ADDRESS "output.txt"

char *read_input_file() {
    char *in_order_array = (char *)malloc(READ_CHAR_SIZE * sizeof(char));
    FILE *input = fopen(INPUT_TXT_ADDRESS, "r");
    fread(in_order_array, sizeof(char), READ_CHAR_SIZE, input);
    fclose(input);
    return in_order_array;
}

char *reverse_array(char *in_order_array) {
    char *reversed_array = (char *)malloc(READ_CHAR_SIZE * sizeof(char));

    FILE *input = fopen(INPUT_TXT_ADDRESS, "r");
    int c = getc(input), counter = 0;
    while (c != EOF) {
        reversed_array[READ_CHAR_SIZE - 1 - counter] = (char)c;
        counter++;
        c = getc(input);
    }
    fclose(input);
    return reversed_array;
}

void write_reversed_array_in_file(char *in_order_array) {
    char *reversed_array = reverse_array(in_order_array);
    FILE *output = fopen(OUTPUT_FILE_ADDRESS, "w");
    fwrite(reversed_array, sizeof(char), READ_CHAR_SIZE, output);
    fclose(output);
}

int main() {
    char *in_order_array = read_input_file();
    write_reversed_array_in_file(in_order_array);
    return 0;
}
