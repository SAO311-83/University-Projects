#include <stdio.h>

int is_prime(int x) {
    for (int i = 2; i < x; i++)
        if (x % i == 0)
            return 0;
    return 1;
}

int main() {
    int n;
    scanf("%d", &n);
    for (int i = 2; i <= n; i++)
        if (is_prime(i))
            printf("%d ", i);
    return 0;
}
