#include <stdint.h>
#include <stdio.h>

# define WRITE_ADR			((volatile uint32_t*)0x00001000)
# define GPIO_PORT_CFG_CTL	((volatile uint8_t*)0x10000000)
# define GPIO_PORT_CFG_STS	((volatile uint8_t*)0x10000001)
# define GPIO_PORT_OUT_0 	((volatile uint32_t*)0x10000004)
# define GPIO_PORT_IN_0 	((volatile uint32_t*)0x10000008)

__attribute__((section(".isr_vector"), interrupt("machine")))
void m_mode_external_interrupt_handler(void) {
	// disable interrupt
	*GPIO_PORT_CFG_CTL = 0x01;

	uint8_t cfg_status;
	cfg_status = *GPIO_PORT_CFG_STS;
	// checking status (CFG_STS)
	if (cfg_status){	// CFG_STS[0]: interrupt	// cfg_status & 0x1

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

	// Enable machine timer/software/external interrupt in the mie register
    asm volatile("csrs mstatus, %0" : : "r"(0x8)); // Set the MIE (Machine Interrupt Enable) bit in mstatus
    asm volatile("csrs mie, %0" : : "r"(0x800)); // Enable external interrupts in mie (Machine Interrupt Enable)

	uintptr_t handler_addr = (uintptr_t)&m_mode_external_interrupt_handler;
	handler_addr &= ~0x3;
	uintptr_t mtvec_value = handler_addr; // mode=0
	asm volatile("csrw mtvec, %0" :: "r"(mtvec_value));

	// enabling port_0 (CFG_CTL)
	*GPIO_PORT_CFG_CTL = 0x03;

	uint32_t n;

	while (1)
	{
		// *GPIO_PORT_CFG_CTL = 0x03;

		// uint8_t cfg_status;
		// cfg_status = *GPIO_PORT_CFG_STS;
		// // checking status (CFG_STS)
		// if (cfg_status){	// CFG_STS[0]: interrupt	// cfg_status & 0x1


			// n = *GPIO_PORT_IN_0;

			// uint32_t factorial = 1;
			// for (uint32_t i = 1; i <= n; ++i) {
				// factorial *= i;
			// }
			// *GPIO_PORT_OUT_0 = factorial;
			// *WRITE_ADR = factorial;
		// }
		// //*GPIO_PORT_CFG_STS = 0xFF;
		// *GPIO_PORT_CFG_CTL = 0x03;
	}

    return 0;
}
