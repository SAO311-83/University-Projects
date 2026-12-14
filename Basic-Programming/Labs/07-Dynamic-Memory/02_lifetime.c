#include <stdio.h>
#include <stdlib.h>

int main() {
    int *p = (int *)malloc(10 * sizeof(int));

    printf("P = 0x%p\n", p);

    for (int i = 0; i < 10; i++) {
        p[i] = i;
    }

    free(p);
    printf("P = 0x%p\n", p);
    printf("P[15] =%d", p[15]);

    return 0;
}
