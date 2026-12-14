#include <stdio.h>

long fib(long x) {
    if (x <= 0)
        return 0;
    if (x == 1 || x == 2)
        return 1;
    return fib(x - 1) + fib(x - 2);
}
int main() {
    int x;
    printf("please enter a number:");
    scanf("%d", &x);
    if (fib(x) == 0)
        printf("Enter a positive integer.");
    else
        printf("%ld", fib(x));
    return 0;
}
