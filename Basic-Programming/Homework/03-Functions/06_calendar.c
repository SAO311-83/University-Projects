#include <stdio.h>

int years(int n) { return n / 365; }
void month_day(int n) {
    int r = 1, m = 1, j = 0;
    int months[] = {31, 31, 31, 31, 31, 31, 30, 30, 30, 30, 30, 29};
    n %= 365;
    while (months[j] < n) {
        n -= months[j];
        m++;
        j++;
    }
    r += n;
    printf("%d %d ", r, m);
}

int main() {
    int r, m, s = 1300, n;
    scanf("%d", &n);
    s += years(n);
    month_day(n);
    printf("%d", s);
    return 0;
}
