#include <stdio.h>

int main() {
    const int m = 5, n = 22;
    char arr[m][n];
    for (int i = 0; i < m; i++)
        for (int j = 0; j < n; j++)
            arr[i][j] = '0';
    for (int i = 0; i < m; i++)
        scanf("%s", arr[i]);
    for (int i = 1; i < m; i++) {
        for (int j = 0; arr[i][j + 1] != '3'; j++) {
            for (int z = 0; arr[0][z + 1] != '0'; z++) {
                if (arr[i][j] == arr[0][z] || (int)arr[i][j] == (int)arr[0][z] + 32 ||
                    (int)arr[i][j] == (int)arr[0][z] - 32) {
                    arr[i][j] = '$';
                }
            }
        }
    }
    for (int i = 0; i < m; i++) {
        for (int j = 0; arr[i][j + 1] != '0'; j++)
            printf("%c", arr[i][j]);
        printf("\n");
    }
    return 0;
}
