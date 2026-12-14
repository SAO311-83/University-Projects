#include <stdint.h>
#include <stdio.h>



#define CONTROL_REG        (*(volatile uint8_t*)((uint32_t)0x10000000))
#define STATUS_REG        (*(volatile uint8_t*)((uint32_t)0x10000001))

#define OUTPUT_PORT0      ((volatile uint32_t*)((uint32_t)0x10000004))

#define INPUT_PORT0       (*(volatile uint8_t*)((uint32_t)0x10000008))
#define INPUT_PORT1       (*(volatile uint8_t*)((uint32_t)0x10000009))
#define INPUT_PORT2       (*(volatile uint8_t*)((uint32_t)0x1000000A))
#define INPUT_PORT3       (*(volatile uint8_t*)((uint32_t)0x1000000B))
#define INPUT_PORT4       (*(volatile uint8_t*)((uint32_t)0x1000000C))
#define INPUT_PORT5       (*(volatile uint8_t*)((uint32_t)0x1000000D))
#define INPUT_PORT6       (*(volatile uint8_t*)((uint32_t)0x1000000E))
#define INPUT_PORT7       (*(volatile uint8_t*)((uint32_t)0x1000000F))

#define INPUTS_ENABLE  0xFF

#define STATUS_REG_INTERRUPT     (1 << 4)
#define INTERRUPT_PORT0          (1 << 0)
#define INTERRUPT_PORT1          (1 << 1)
#define INTERRUPT_PORT2          (1 << 2)
#define INTERRUPT_PORT3          (1 << 3)

int main() {
    uint8_t a0, a1, a2 , a3;
    uint8_t b0, b1, b2, b3;

    uint16_t c0, c1, c2, c3;

    CONTROL_REG = INPUTS_ENABLE;

    while (1) {
        while ((STATUS_REG & STATUS_REG_INTERRUPT) == 0);

        a0 = INPUT_PORT0;
        a1 = INPUT_PORT1;
        a2 = INPUT_PORT2;
        a3 = INPUT_PORT3;

        b0 = INPUT_PORT4;
        b1 = INPUT_PORT5;
        b2 = INPUT_PORT6;
        b3 = INPUT_PORT7;

        c0 = (uint16_t)a0 * b0 + (uint16_t)a1 * b2;
        c1 = (uint16_t)a0 * b1 + (uint16_t)a1 * b3;
        c2 = (uint16_t)a2 * b0 + (uint16_t)a3 * b2;
        c3 = (uint16_t)a2 * b1 + (uint16_t)a3 * b3;


	*OUTPUT_PORT0 =
	    ((uint32_t)(uint8_t)c0) |
	    ((uint32_t)(uint8_t)c1 << 8) |
	    ((uint32_t)(uint8_t)c2 << 16) |
	    ((uint32_t)(uint8_t)c3 << 24);

        STATUS_REG = STATUS_REG_INTERRUPT |
                   INTERRUPT_PORT0 |
                   INTERRUPT_PORT1 |
                   INTERRUPT_PORT2 |
                   INTERRUPT_PORT3;
    }
}
