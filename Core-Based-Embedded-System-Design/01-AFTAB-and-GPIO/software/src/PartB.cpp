#include <stdint.h>
#include <stdio.h>


#define CONTROL_REG       (*(volatile uint8_t*)((uint32_t)0x10000000))
#define STATUS_REG        (*(volatile uint8_t*)((uint32_t)0x10000001))
#define OUTPUT_PORT0      ((volatile uint32_t*)((uint32_t)0x10000004))
#define INPUT_PORT0       (*(volatile uint8_t*)((uint32_t)0x10000008))
#define INPUT_PORT_NUM  0

#define CONTROL_REG_EN_PORT0     (1 << INPUT_PORT_NUM)

#define STATUS_REG_INTERRUPT_PORT0      (1 << 0)
#define STATUS_REG_INTERRUPT        (1 << 4)

int main() {
    uint8_t n;
    uint32_t fact;

    CONTROL_REG = CONTROL_REG_EN_PORT0;

    while (1) {
        while ((STATUS_REG & STATUS_REG_INTERRUPT) == 0);

        if (STATUS_REG & STATUS_REG_INTERRUPT_PORT0) {
            n = INPUT_PORT0;

            fact = 1;

            for (uint32_t i = 1; i <= n; i++) {
                fact *= i;
            }

            *OUTPUT_PORT0 = fact;

            STATUS_REG = STATUS_REG_INTERRUPT_PORT0 | STATUS_REG_INTERRUPT;
        }
    }
}
