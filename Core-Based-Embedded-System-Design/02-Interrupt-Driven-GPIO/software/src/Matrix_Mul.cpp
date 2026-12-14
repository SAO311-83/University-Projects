#include <stdint.h>
#include <stdio.h>

#define pre_difined_mat_0   ((volatile uint32_t*)0x00001000)
#define pre_difined_mat_1   ((volatile uint32_t*)0x00001004)
#define pre_difined_mat_2   ((volatile uint32_t*)0x00001008)
#define pre_difined_mat_3   ((volatile uint32_t*)0x0000100C)
#define pre_difined_mat_4   ((volatile uint32_t*)0x00001010)
#define pre_difined_mat_5   ((volatile uint32_t*)0x00001014)
#define pre_difined_mat_6   ((volatile uint32_t*)0x00001018)
#define pre_difined_mat_7   ((volatile uint32_t*)0x0000101C)
#define pre_difined_mat_8   ((volatile uint32_t*)0x00001020)

#define mem_0 ((volatile uint32_t*)0x00001024)
#define mem_1 ((volatile uint32_t*)0x00001028)
#define mem_2 ((volatile uint32_t*)0x0000102C)
#define mem_3 ((volatile uint32_t*)0x00001030)
#define mem_4 ((volatile uint32_t*)0x00001034)
#define mem_5 ((volatile uint32_t*)0x00001038)
#define mem_6 ((volatile uint32_t*)0x0000103C)
#define mem_7 ((volatile uint32_t*)0x00001040)
#define mem_8 ((volatile uint32_t*)0x00001044)

# define GPIO_PORT_CFG_CTL	((volatile uint8_t*)0x000027f0)
# define GPIO_PORT_CFG_STS	((volatile uint8_t*)0x000027f1)
# define GPIO_0 ((volatile uint32_t*)0x00003000)
# define GPIO_1 ((volatile uint32_t*)0x00003004)
# define GPIO_2 ((volatile uint32_t*)0x00003008)
# define GPIO_3 ((volatile uint32_t*)0x0000300C)
# define GPIO_4 ((volatile uint32_t*)0x00003010)
# define GPIO_5 ((volatile uint32_t*)0x00003014)
# define GPIO_6 ((volatile uint32_t*)0x00003018)
# define GPIO_7 ((volatile uint32_t*)0x0000301C)
# define GPIO_8 ((volatile uint32_t*)0x00003020)

int main() {

	*pre_difined_mat_0 = 10;
    *pre_difined_mat_1 = 0;
    *pre_difined_mat_2 = 5;
    *pre_difined_mat_3 = 0;
    *pre_difined_mat_4 = 10;
    *pre_difined_mat_5 = 0;
    *pre_difined_mat_6 = 5;
    *pre_difined_mat_7 = 0;
    *pre_difined_mat_8 = 10;


	*GPIO_PORT_CFG_CTL = 0x01;

	while (1)
	{
while (*GPIO_PORT_CFG_STS == 0);

*mem_0 = *GPIO_0;
*mem_1 = *GPIO_1;
*mem_2 = *GPIO_2;
*mem_3 = *GPIO_3;
*mem_4 = *GPIO_4;
*mem_5 = *GPIO_5;
*mem_6 = *GPIO_6;
*mem_7 = *GPIO_7;
*mem_8 = *GPIO_8;

*GPIO_0 = *mem_0 * *pre_difined_mat_0 + *mem_1 * *pre_difined_mat_3 + *mem_2 * *pre_difined_mat_6;
*GPIO_1 = *mem_0 * *pre_difined_mat_1 + *mem_1 * *pre_difined_mat_4 + *mem_2 * *pre_difined_mat_7;
*GPIO_2 = *mem_0 * *pre_difined_mat_2 + *mem_1 * *pre_difined_mat_5 + *mem_2 * *pre_difined_mat_8;
*GPIO_3 = *mem_3 * *pre_difined_mat_0 + *mem_4 * *pre_difined_mat_3 + *mem_5 * *pre_difined_mat_6;
*GPIO_4 = *mem_3 * *pre_difined_mat_1 + *mem_4 * *pre_difined_mat_4 + *mem_5 * *pre_difined_mat_7;
*GPIO_5 = *mem_3 * *pre_difined_mat_2 + *mem_4 * *pre_difined_mat_5 + *mem_5 * *pre_difined_mat_8;
*GPIO_6 = *mem_6 * *pre_difined_mat_0 + *mem_7 * *pre_difined_mat_3 + *mem_8 * *pre_difined_mat_6;
*GPIO_7 = *mem_6 * *pre_difined_mat_1 + *mem_7 * *pre_difined_mat_4 + *mem_8 * *pre_difined_mat_7;
*GPIO_8 = *mem_6 * *pre_difined_mat_2 + *mem_7 * *pre_difined_mat_5 + *mem_8 * *pre_difined_mat_8;


*GPIO_PORT_CFG_STS = 0xff;
	}

    return 0;
}
