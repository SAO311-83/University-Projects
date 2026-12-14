#include <stdio.h>

int main() {
    int x, y, ch = 0, s;
    printf("please enter two numbers: ");
    scanf("%d %d", &x, &y);

    if (x > y) {
        s = x;
        x = y;
        y = s;
    }
    x %= 10;
    y %= 10;
    for (int i = 2; i <= x; i++)
        if (x % i == 0 & y % i == 0)
            ch = 1;
    if (ch)
        printf("The last digits are not coprime.");
    else
        printf("The last digits are coprime.");
    return 0;
}
