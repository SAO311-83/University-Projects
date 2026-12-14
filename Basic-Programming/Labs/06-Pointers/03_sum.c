#include <stdio.h>

#define SIZE 4

int main() {
    int sum = 0;
    int num[SIZE];
    printf("Enter %d numbers:\n", SIZE);
    for (int i = 0; i < SIZE; i++)
        scanf("%d", num + i);
    for (int i = 0; i < SIZE; i++)
        sum += *(num + i);
    printf("sum: %d", sum);
    return 0;
}
