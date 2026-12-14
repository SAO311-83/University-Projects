#include <stdio.h>
#include <string.h>

void **arr_cpy(int **arr_c, int **arr) {
    for (int i = 0; i < strlen(arr); i++)
        for (int j = 0; j < strlen(*arr); j++)
            *(*(arr_c + j) + i) = *(*(arr + i) + j);
}
int main() {
    int arr[3][3], arr_c[3][3];
    for (int i = 0; i < 3; i++)
        for (int j = 0; j < 3; j++)
            arr[i][j] = (i + 1) * (j + 1);
    arr_cpy(arr_c, arr);
    for (int i = 0; i < 3; i++)
        for (int j = 0; j < 3; j++)
            printf("%d", arr_c[i][j]);
    return 0;
}
