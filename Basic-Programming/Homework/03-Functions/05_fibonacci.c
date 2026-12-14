#include <stdio.h>

long int fibo1(long int n) {
    long int a1 = 0, a2 = 1, a3;
    if (n == 1)
        return 0;
    if (n == 2)
        return 1;
    for (int i = 3; i <= n; i++) {
        a3 = a1 + a2;
        a1 = a2;
        a2 = a3;
    }
    return a3;
}

long int fibo2(long int n) {
    if (n == 1)
        return 0;
    if (n == 2)
        return 1;
    return fibo2(n - 1) + fibo2(n - 2);
}

int main() {
    long int n;
    scanf("%ld", &n);
    printf("%ld", fibo1(n));
    return 0;
}
