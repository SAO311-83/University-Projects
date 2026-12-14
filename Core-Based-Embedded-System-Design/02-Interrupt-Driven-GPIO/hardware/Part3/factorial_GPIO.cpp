#include <stdint.h>
#include <stdio.h>

# define WRITE_ADR ((volatile uint32_t*)0x00001000)
# define GPIO_PORT_CFG_CTL	((volatile uint8_t*)0x00002000)
# define GPIO_PORT_CFG_STS	((volatile uint8_t*)0x00002001)
# define GPIO_PORT_OUT_0 ((volatile uint32_t*)0x00002004)
# define GPIO_PORT_IN_0 ((volatile uint32_t*)0x00002008)

__attribute__((section(".isr_vector"), interrupt("machine")))
void m_mode_external_interrupt_handler(void) {

	*GPIO_PORT_CFG_CTL = 0x01;

	uint8_t cfg_status;
	cfg_status = *GPIO_PORT_CFG_STS;

	if (cfg_status){

		uint32_t n;
		n = *GPIO_PORT_IN_0;

		uint32_t factorial = 1;
		for (uint32_t i = 1; i <= n; ++i) {
			factorial *= i;
		}
		*GPIO_PORT_OUT_0 = factorial;
		*WRITE_ADR = factorial;
	}
	*GPIO_PORT_CFG_STS = 0xFF;
	*GPIO_PORT_CFG_CTL = 0x03;
}
int main() {

    asm volatile("csrs mstatus, %0" : : "r"(0x8));
    asm volatile("csrs mie, %0" : : "r"(0x800));

	uintptr_t handler_addr = (uintptr_t)&m_mode_external_interrupt_handler;
	handler_addr &= ~0x3;
	uintptr_t mtvec_value = handler_addr;
	asm volatile("csrw mtvec, %0" :: "r"(mtvec_value));

	*GPIO_PORT_CFG_CTL = 0x03;

	uint32_t n;

	while (1)
	{

	}

    return 0;
}
