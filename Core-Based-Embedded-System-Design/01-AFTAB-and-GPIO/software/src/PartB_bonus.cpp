#include <stdint.h>
#include <stdio.h>


#define CONTROL_REGISTER        (*(volatile uint8_t*)((uint32_t)0x10000000))

#define INPUT_PORT0       (*(volatile uint8_t*)((uint32_t)0x10000008))

int main() {
    CONTROL_REGISTER = 0x02;
    INPUT_PORT0 = 5;

    while (1);
}
