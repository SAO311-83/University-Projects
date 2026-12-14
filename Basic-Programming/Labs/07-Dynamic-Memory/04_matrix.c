#include <stdio.h>
#include <stdlib.h>
#define ZERO 0

void print_array(int **array_of_int, int size1, int size2) {
    for (int i = 0; i < size1; i++) {
        for (int j = 0; j < size2; j++)
            printf("%d ", array_of_int[i][j]);
        printf("\n");
    }
}

void initializing_the_array(int **array_of_int, int size1, int size2) {
    for (int i = 0; i < size1; i++) {
        for (int j = 0; j < size2; j++)
            array_of_int[i][j] = ZERO;
    }
}

int main() {
    int row, col, i;
    int **a;
    printf("Enter row and column: ");
    scanf("%d %d", &row, &col);
    a = (int *)malloc(row * sizeof(int));
    if (a == NULL)
        exit(EXIT_FAILURE);
    for (i = 0; i < row; i++) {
        a[i] = (int *)malloc(col * sizeof(int));
        if (a[i] == NULL)
            exit(EXIT_FAILURE);
    }
    initializing_the_array(a, row, col);
    print_array(a, row, col);
    for (int i = 0; i < row; i++)
        free(a[i]);
    free(a);
    return 0;
}
