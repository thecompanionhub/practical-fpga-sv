// soc.h - Project 18: the addresses of the system's registers, and a
// few helpers. Every register is 32 bits; "volatile" makes the compiler
// do each access exactly as written.
#ifndef SOC_H
#define SOC_H
#include <stdint.h>

#define REG(addr) (*(volatile uint32_t *)(addr))

#define UART_DATA    REG(0x10000000)
#define UART_STATUS  REG(0x10000004)
#define UART_TX_BUSY 0x1u
#define UART_RX_FULL 0x2u

#define TIMER_LO     REG(0x20000000)
#define TIMER_HI     REG(0x20000004)

#define GPIO_LED     REG(0x30000000)
#define GPIO_BTN     REG(0x30000004)
#define GPIO_EXIT    REG(0x30000008)

#define ACC_BASE     0x40000000u
#define ACC_A        ((volatile uint32_t *)(ACC_BASE + 0x000))
#define ACC_B        ((volatile uint32_t *)(ACC_BASE + 0x040))
#define ACC_C        ((volatile int32_t  *)(ACC_BASE + 0x080))
#define ACC_CTRL     REG(ACC_BASE + 0x180)
#define ACC_BUSY     0x1u

static inline uint64_t cycles(void) {
    uint32_t hi, lo;
    do {                        // the low word may carry into the high
        hi = TIMER_HI;          // word between the two reads: read the
        lo = TIMER_LO;          // high word again and retry if it moved
    } while (hi != TIMER_HI);
    return ((uint64_t)hi << 32) | lo;
}

void put_char(char c);
void uart_flush(void);
void put_str(const char *s);
void put_dec(int32_t v);
void put_udec(uint32_t v);

#endif
