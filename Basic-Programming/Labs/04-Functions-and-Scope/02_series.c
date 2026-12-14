#include <stdio.h>
#include <math.h>

int fact(int x) {
    if (x == 0)
        return 1;
    int result;
    for (int i = x; i > 0; i--)
        result *= i;
    return result;
}
int series(int n) {
    int result = 0;
    for (int i = 0; i <= n; i++)
        result += pow(-1, i) * fact(i);
    return result;
}
int main() {
    int n;
    scanf("%d", &n);
    printf("%d", series(n));
    return 0;
}
