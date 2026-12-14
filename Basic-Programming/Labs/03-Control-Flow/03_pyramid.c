#include <stdio.h>

int main() {
    int m;
    do {
        printf("please enter an odd number :");
        scanf("%d", &m);
    } while (m % 2 == 0);
    for (int j = 1; j <= m; j += 2) {

        for (int i1 = 0; i1 < (m - j) / 2; i1++)
            printf("-");
        for (int i2 = 0; i2 < j; i2++)
            printf("*");
        for (int i3 = 0; i3 < (m - j) / 2; i3++)
            printf("-");
        printf("\n");
    }
    return 0;
}
