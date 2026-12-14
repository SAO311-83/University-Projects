#include <stdio.h>

int ch(int x, int y) {
    int a = 0;
    while (x > 0) {
        a = a * 10 + x % 10;
        x /= 10;
    }
    if (a == y)
        return 1;
    return 0;
}

int main() {
    int x, y;
    scanf("%d %d", &x, &y);

    if (ch(x, y))
        printf("YES");
    else
        printf("NO");
    return 0;
}
