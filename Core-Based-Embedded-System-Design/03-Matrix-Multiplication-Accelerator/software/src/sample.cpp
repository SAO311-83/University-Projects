#include <stdint.h>
#include <stdio.h>

# define PORT0_8	((volatile uint8_t*) 0x00001001)
# define PORT1_8	((volatile uint8_t*) 0x00001002)
# define PORT2_32	((volatile uint32_t*)0x00001004)

int main() {

	uint32_t factorial_of_10 = 3628800;
	*PORT2_32= factorial_of_10;

	uint8_t n = 10;
	*PORT0_8 = n;

	n = 5;
	uint8_t m = *PORT0_8;
	uint8_t mp1 = m + 1;
	*PORT1_8 = mp1;



    return 0;
}
