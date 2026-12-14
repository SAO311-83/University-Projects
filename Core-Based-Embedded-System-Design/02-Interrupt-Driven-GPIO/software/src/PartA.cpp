#include <stdint.h>
#include <stdio.h>

#define RSLT_ADDRESS ((volatile uint32_t*)0x00001100)

int main() {
    uint32_t f = 1;

    for (uint32_t i = 1; i <= 10; i++)
        f = f * i;

    *RSLT_ADDRESS = f;

    return 0;
}
