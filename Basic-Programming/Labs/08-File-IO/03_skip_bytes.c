#include <stdio.h>
#include <stdlib.h>

#define ZERO 0
#define ONE 1
#define MAX_S 100
#define READ_CHAR_SIZE 100
#define WRITE_CHAR_SIZE 100
#define INPUT_TXT_ADDRESS "input.txt"
#define OUTPUT_FILE_ADDRESS "out.txt"

char *read_input_file() {
    char *in_order_array = (char *)malloc(READ_CHAR_SIZE * sizeof(char));
    FILE *input = fopen(INPUT_TXT_ADDRESS, "r");
    int c = getc(input), counter = 0;
    while (c != EOF) {
        in_order_array[counter] = (char)c;
        counter++;
        fseek(input, 1, SEEK_CUR);
        c = getc(input);
    }
    fclose(input);
    return in_order_array;
}

char *reverse_array(char *in_order_array) {
    char *reversed_array = (char *)malloc(READ_CHAR_SIZE * sizeof(char));
    for (int i = ZERO; i < READ_CHAR_SIZE; i++)
        reversed_array[i] = in_order_array[READ_CHAR_SIZE - i - 1];
    return reversed_array;
}

void write_reversed_array_in_file(char *in_order_array) {
    char *reversed_array = reverse_array(in_order_array);
    FILE *out = fopen(OUTPUT_FILE_ADDRESS, "w");
    fwrite(reversed_array, sizeof(char), READ_CHAR_SIZE, out);
    fclose(out);
}

int main() {
    char *in_order_array = read_input_file();
    write_reversed_array_in_file(in_order_array);
    return 0;
}
