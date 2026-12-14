#include <stdio.h>

int main() {
    const int n = 5;
    int a[n];
    for (int i = 0; i < n; i++)
        scanf("%d", &a[i]);
    for (int i = n - 1; i >= 0; i--)
        printf("%d ", a[i]);
    return 0;
}
