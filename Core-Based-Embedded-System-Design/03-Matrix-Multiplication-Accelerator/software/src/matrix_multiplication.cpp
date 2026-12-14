#include <stdint.h>

#define PORT_CFG_CTL	((volatile uint8_t*)0x00004F00)
#define PORT_CFG_STS	((volatile uint8_t*)0x00004F01)
#define PORT_CFG_M_MAX	((volatile uint8_t*)0x00004F02)
#define PORT_CFG_K_MAX	((volatile uint8_t*)0x00004F03)
#define PORT_CFG_N_MAX	((volatile uint8_t*)0x00004F04)

#define PORT_DATA_IA0	((volatile uint8_t*)0x00004000)
#define PORT_DATA_IA1	((volatile uint8_t*)0x00004040)
#define PORT_DATA_IA2	((volatile uint8_t*)0x00004080)
#define PORT_DATA_IA3	((volatile uint8_t*)0x000040C0)

#define PORT_DATA_W00	((volatile uint8_t*)0x00004100)
#define PORT_DATA_W01	((volatile uint8_t*)0x00004110)
#define PORT_DATA_W02	((volatile uint8_t*)0x00004120)
#define PORT_DATA_W03	((volatile uint8_t*)0x00004130)
#define PORT_DATA_W10	((volatile uint8_t*)0x00004140)
#define PORT_DATA_W11	((volatile uint8_t*)0x00004150)
#define PORT_DATA_W12	((volatile uint8_t*)0x00004160)
#define PORT_DATA_W13	((volatile uint8_t*)0x00004170)
#define PORT_DATA_W20	((volatile uint8_t*)0x00004180)
#define PORT_DATA_W21	((volatile uint8_t*)0x00004190)
#define PORT_DATA_W22	((volatile uint8_t*)0x000041A0)
#define PORT_DATA_W23	((volatile uint8_t*)0x000041B0)
#define PORT_DATA_W30	((volatile uint8_t*)0x000041C0)
#define PORT_DATA_W31	((volatile uint8_t*)0x000041D0)
#define PORT_DATA_W32	((volatile uint8_t*)0x000041E0)
#define PORT_DATA_W33	((volatile uint8_t*)0x000041F0)

#define PORT_DATA_OA0	((volatile uint32_t*)0x00004200)
#define PORT_DATA_OA1	((volatile uint32_t*)0x00004240)
#define PORT_DATA_OA2	((volatile uint32_t*)0x00004280)
#define PORT_DATA_OA3	((volatile uint32_t*)0x000042C0)

#define MEM_DATA_IA     ((volatile uint8_t*)0x00002000)
#define MEM_DATA_W      ((volatile uint8_t*)0x00002100)
#define MEM_DATA_OA_G   ((volatile uint32_t*)0x00002200)
#define MEM_DATA_OA     ((volatile uint32_t*)0x00002300)

#define RESULT_FLAG     ((volatile uint32_t*)0x00001111)

volatile uint8_t accelerator_done = 0;

// Interrupt Service Routine
void __attribute__((interrupt, section(".isr_vector"))) accelerator_ISR(void) {
    accelerator_done = 1;
    // Clear interrupt status
    *PORT_CFG_STS = 0xFF;
}

// Setup interrupts for AFTAB core
// void setup_interrupts(void) {
//     // Set mtvec to 0xF01 (ISR at 0xF00, direct mode)
//     asm volatile ("li t0, 0xF01");
//     asm volatile ("csrw mtvec, t0");

//     // Enable machine external interrupts (MEIE = bit 11 = 0x800)
//     asm volatile ("li t0, 0x800");
//     asm volatile ("csrs mie, t0");

//     // Enable global interrupts (MIE = bit 3 = 0x8)
//     asm volatile ("li t0, 0x8");
//     asm volatile ("csrs mstatus, t0");
// }

int main() {
    uint8_t M_MAX = 2;
    uint8_t K_MAX = 8;
    uint8_t N_MAX = 8;
    uint8_t i, j, k;
    uint32_t sum;
    uint8_t match;

    // Setup interrupts first
    // setup_interrupts();

    // IA initialization
    for (i = 0; i < M_MAX; i++) {
        for (j = 0; j < K_MAX; j++) {
            MEM_DATA_IA[i * K_MAX + j] = (i * K_MAX + j) % 8;
        }
    }

    // W initialization
    for (i = 0; i < K_MAX; i++) {
        for (j = 0; j < N_MAX; j++) {
            MEM_DATA_W[i * N_MAX + j] = (i * N_MAX + j) % 8;
        }
    }

    // Software multiplication
    for (i = 0; i < M_MAX; i++) {
        for (j = 0; j < N_MAX; j++) {
            sum = 0;
            for (k = 0; k < K_MAX; k++) {
                sum += MEM_DATA_IA[i * K_MAX + k] * MEM_DATA_W[k * N_MAX + j];
            }
            MEM_DATA_OA_G[i * N_MAX + j] = sum;
        }
    }

    // IA to accelerator
    for (i = 0; i < M_MAX; i++) {
        for (j = 0; j < K_MAX/4; j++) {
            PORT_DATA_IA0[i * K_MAX/4 + j] = MEM_DATA_IA[i * K_MAX + j];
            PORT_DATA_IA1[i * K_MAX/4 + j] = MEM_DATA_IA[i * K_MAX + (j+K_MAX/4)];
            PORT_DATA_IA2[i * K_MAX/4 + j] = MEM_DATA_IA[i * K_MAX + (j+K_MAX/2)];
            PORT_DATA_IA3[i * K_MAX/4 + j] = MEM_DATA_IA[i * K_MAX + (j+3*K_MAX/4)];
        }
    }

    // W to accelerator
    for (i = 0; i < N_MAX/4; i++) {
        for (j = 0; j < K_MAX/4; j++) {
            PORT_DATA_W00[j * N_MAX/4 + i] = MEM_DATA_W[i * K_MAX + j];
            PORT_DATA_W01[j * N_MAX/4 + i] = MEM_DATA_W[i * K_MAX + j+K_MAX/4];
            PORT_DATA_W02[j * N_MAX/4 + i] = MEM_DATA_W[i * K_MAX + j+K_MAX/2];
            PORT_DATA_W03[j * N_MAX/4 + i] = MEM_DATA_W[i * K_MAX + j+3*K_MAX/4];
            PORT_DATA_W10[j * N_MAX/4 + i] = MEM_DATA_W[(i+2) * K_MAX + j];
            PORT_DATA_W11[j * N_MAX/4 + i] = MEM_DATA_W[(i+2) * K_MAX + j+K_MAX/4];
            PORT_DATA_W12[j * N_MAX/4 + i] = MEM_DATA_W[(i+2) * K_MAX + j+K_MAX/2];
            PORT_DATA_W13[j * N_MAX/4 + i] = MEM_DATA_W[(i+2) * K_MAX + j+3*K_MAX/4];
            PORT_DATA_W20[j * N_MAX/4 + i] = MEM_DATA_W[(i+4) * K_MAX + j];
            PORT_DATA_W21[j * N_MAX/4 + i] = MEM_DATA_W[(i+4) * K_MAX + j+K_MAX/4];
            PORT_DATA_W22[j * N_MAX/4 + i] = MEM_DATA_W[(i+4) * K_MAX + j+K_MAX/2];
            PORT_DATA_W23[j * N_MAX/4 + i] = MEM_DATA_W[(i+4) * K_MAX + j+3*K_MAX/4];
            PORT_DATA_W30[j * N_MAX/4 + i] = MEM_DATA_W[(i+6) * K_MAX + j];
            PORT_DATA_W31[j * N_MAX/4 + i] = MEM_DATA_W[(i+6) * K_MAX + j+K_MAX/4];
            PORT_DATA_W32[j * N_MAX/4 + i] = MEM_DATA_W[(i+6) * K_MAX + j+K_MAX/2];
            PORT_DATA_W33[j * N_MAX/4 + i] = MEM_DATA_W[(i+6) * K_MAX + j+3*K_MAX/4];
        }
    }

    // Configure and start accelerator with interrupt enabled
    *PORT_CFG_M_MAX = M_MAX;
    *PORT_CFG_K_MAX = K_MAX;
    *PORT_CFG_N_MAX = N_MAX;
    accelerator_done = 0;
    *PORT_CFG_CTL = 0x03;  // Start + Interrupt Enable

    // Wait for interrupt
    while (!accelerator_done) {
        asm volatile ("wfi");
    }

    // Read results back
    for (i = 0; i < M_MAX; i++) {
        for (j = 0; j < N_MAX/4; j++) {
            MEM_DATA_OA[i * N_MAX + j] = PORT_DATA_OA0[i * N_MAX/4 + j];
            MEM_DATA_OA[i * N_MAX + (j+N_MAX/4)] = PORT_DATA_OA1[i * N_MAX/4 + j];
            MEM_DATA_OA[i * N_MAX + (j+N_MAX/2)] = PORT_DATA_OA2[i * N_MAX/4 + j];
            MEM_DATA_OA[i * N_MAX + (j+3*N_MAX/4)] = PORT_DATA_OA3[i * N_MAX/4 + j];
        }
    }

    // Compare results
    match = 1;
    for (i = 0; i < M_MAX; i++) {
        for (j = 0; j < N_MAX; j++) {
            if (MEM_DATA_OA_G[i * N_MAX + j] != MEM_DATA_OA[i * N_MAX + j]) {
                match = 0;
                break;
            }
        }
    }

    // Write result flag
    if (match) {
        *RESULT_FLAG = 0xAAAAAAAA;
    } else {
        *RESULT_FLAG = 0xFFFFFFFF;
    }

    return 0;
}
