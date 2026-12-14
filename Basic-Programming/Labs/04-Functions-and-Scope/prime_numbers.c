#include <stdio.h>

int main() {
    int x, check;
    printf("please enter a number: ");
    scanf("%d", &x);

    for (int i = 3; i <= x; i++) {
        check = 1;
        for (int j = 2; j <= i / 2; j++)
            if (i % j == 0) {
                check = 0;
                continue;
            }
        if (check == 1)
            printf("%d ", i);
    }
    return 0;
}
