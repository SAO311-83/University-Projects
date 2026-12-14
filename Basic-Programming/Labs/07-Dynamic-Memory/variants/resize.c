#include <stdio.h>
#include <stdlib.h>
#define INITIAL_ARRAY_SIZE 4
#define FINAL_ARRAY_SIZE 5
#define ZERO 0
#define ONE 1
#define FIVE 5

void print_array(int *array_of_int, int size) {
    for (int i = 0; i < size; i++)
        printf("%d ", array_of_int[i]);
    printf("\n");
}

void initializing_the_array(int *array_of_int, int size) {
    for (int i = 0; i < size; i++)
        array_of_int[i] = ZERO;
}

int main() {
    int *array_of_int = (int *)malloc(INITIAL_ARRAY_SIZE * sizeof(int));
    initializing_the_array(array_of_int, INITIAL_ARRAY_SIZE);
    print_array(array_of_int, INITIAL_ARRAY_SIZE);
    array_of_int = (int *)realloc(NULL, FINAL_ARRAY_SIZE * sizeof(int));
    initializing_the_array(array_of_int, FINAL_ARRAY_SIZE);
    array_of_int[FINAL_ARRAY_SIZE - ONE] = 5;
    print_array(array_of_int, FINAL_ARRAY_SIZE);
    free(array_of_int);
}
