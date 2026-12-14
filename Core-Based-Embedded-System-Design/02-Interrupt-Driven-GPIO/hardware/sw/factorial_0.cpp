#include <stdint.h>
#include <stdio.h>

# define WRITE_ADR ((volatile uint32_t*)0x00001000)

int main() {

	uint32_t n = 10;

    uint32_t factorial = 1;
        for (uint32_t i = 1; i <= n; ++i) {
            factorial *= i;
        }

	*WRITE_ADR = factorial;

    return 0;
}
