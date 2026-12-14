#include <stdio.h>

int main() {
    const int m = 6, n = 22;
    char arr[m][n];
    for (int i = 0; i < m; i++)
        for (int j = 0; j < n; j++)
            arr[i][j] = '0';
    for (int i = 0; i < m - 1; i++)
        scanf("%s", &arr[i]);
    for (int i = 1; i < m - 1; i++) {
        for (int j = 0; arr[i][j + 1] != '0'; j++) {

            for (int z = 0; arr[0][z + 1] != '0'; z++) {

                if (arr[i][j] == arr[0][z]) {
                    arr[i][j] = '$';
                }
            }
        }
    }
    for (int i = 0; i < m - 1; i++) {
        for (int j = 0; arr[i][j] != '0'; j++)
            printf("%c", arr[i][j]);
        printf("\n");
    }
    return 0;
}
