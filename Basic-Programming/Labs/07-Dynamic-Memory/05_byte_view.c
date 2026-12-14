#include <stdio.h>
#include <stdlib.h>

void main() {
    int i;
    char *s;
    int *p = (int *)malloc(10 * sizeof(int));
    for (int i = 0; i < 10; i++)
        p[i] = i + 48;
    s = (char *)p;
    printf("%d\n", (int)s[4]);

    for (int i = 0; i < 41; i++)
        printf("%c ", s[i]);
    printf("\n");
    p++;
    printf("p[1] is %d\n", *p);
    free(p);
}
