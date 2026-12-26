// uart_print.c - Project 18: text output over the UART, without a C
// library. Polls TX_BUSY before every byte.
#include "soc.h"

void put_char(char c) {
    while (UART_STATUS & UART_TX_BUSY)
        ;
    UART_DATA = (uint8_t)c;
}

void uart_flush(void) {         // wait until the last byte has gone
    while (UART_STATUS & UART_TX_BUSY)
        ;
}

void put_str(const char *s) {
    while (*s) {
        if (*s == '\n') put_char('\r');
        put_char(*s++);
    }
}

void put_udec(uint32_t v) {
    char buf[11];
    int n = 0;
    do {                        // RV32I has no divide: these are calls
        buf[n++] = (char)('0' + v % 10);    // to __umodsi3 and
        v /= 10;                            // __udivsi3 in libgcc
    } while (v);
    while (n) put_char(buf[--n]);
}

void put_dec(int32_t v) {
    if (v < 0) { put_char('-'); put_udec(0u - (uint32_t)v); }
    else       put_udec((uint32_t)v);
}
