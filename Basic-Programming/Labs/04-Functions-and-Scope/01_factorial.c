#include <stdio.h>

int main() {
    int x;
    scanf("%d", &x);
    int result;
    for (int i = x; i > 0; i--)
        result *= i;
    printf("%d", result);
    return 0;
}
