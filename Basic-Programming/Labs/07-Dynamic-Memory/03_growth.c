#include <stdio.h>
#include <stdlib.h>

int main() {
    int *p = NULL;
    int i = 500000;
    for (int j = 0; j < 10; j++) {
        p = realloc(p, i * sizeof(int)); /* Set a breakpoint here to inspect the allocation. */
        i += 500000;
    }
    free(p);
    return 0;
}
