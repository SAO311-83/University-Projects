#include <stdio.h>

int main() {
    int x, z, n, m;
    do {
        scanf("%d", &x);
        switch (x) {
        case 1:
            printf("Please enter two numbers: ");
            scanf("%d %d", &n, &m);
            for (int i = 1; i <= n; i++) {
                for (int j = 1; j <= m; j++) {
                    printf("%d ", i * j);
                }
                printf("\n");
            }
            break;

        case 2:
            printf("please enter an odd number: ");
            scanf("%d", &z);
            for (int j = 1; j <= z; j += 2) {
                for (int i1 = 0; i1 < (z - j) / 2; i1++)
                    printf("-");
                for (int i2 = 0; i2 < j; i2++)
                    printf("*");
                for (int i3 = 0; i3 < (z - j) / 2; i3++)
                    printf("-");
                printf("\n");
            }
            break;
        case 0:
            break;

        default:
            printf("Enter 1 for the table, 2 for the pyramid, or 0 to stop. \n");
        }
    } while (x != 0);
    return 0;
}
