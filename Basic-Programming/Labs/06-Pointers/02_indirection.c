#include <stdio.h>

int main() {
    int x;
    int *prt;
    int **prt2;
    int **prt3;

    x = 25;
    prt = &x;
    prt2 = &prt;
    *prt = 2 * **prt2;
    printf("x = %d and address of x = 0x%p = 0x%p = 0x%x = 0x%p \n", x, prt, &x, &x, *prt2);
    return 0;
}
