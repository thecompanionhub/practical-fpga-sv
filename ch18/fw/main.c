// main.c - Project 18: measure the accelerator's speed-up. Multiply two
// random 8 x 8 int8 matrices in software and on the accelerator, check
// that the results agree, and print the cycle counts over the UART.
// Returns 0 when every check passes; the value ends up in GPIO EXIT.
#include "matmul.h"
#include "soc.h"

static int8_t  a[N][N], b[N][N];
static int32_t c_sw[N][N], c_hw[N][N];

static uint32_t seed = 12345;
static int8_t rand8(void) {                // a small LCG: same numbers on
    seed = seed * 1103515245u + 12345u;    // every run, so the results
    return (int8_t)(seed >> 16);           // can be checked
}

static void fill(int round) {
    for (int i = 0; i < N; i++)
        for (int j = 0; j < N; j++) {
            a[i][j] = rand8();
            b[i][j] = rand8();
        }
    if (round == 1)                        // the worst case: -128 * -128
        for (int i = 0; i < N; i++)        // in every product
            for (int j = 0; j < N; j++) { a[i][j] = -128; b[i][j] = -128; }
}

int main(void) {
    int errors = 0;
    put_str("\nProject 18: 8 x 8 int8 matrix multiply\n");
    for (int round = 0; round < 3; round++) {
        fill(round);
        GPIO_LED = 1u << round;

        uint64_t t0 = cycles();
        matmul_sw(a, b, c_sw);
        uint32_t sw = (uint32_t)(cycles() - t0);

        struct hw_times t;
        t0 = cycles();
        matmul_hw(a, b, c_hw, &t);
        uint32_t hw = (uint32_t)(cycles() - t0);

        int bad = 0;
        for (int i = 0; i < N; i++)
            for (int j = 0; j < N; j++)
                bad += c_sw[i][j] != c_hw[i][j];
        errors += bad;

        put_str("round "); put_udec((uint32_t)round);
        put_str(": software "); put_udec(sw);
        put_str(" cycles, accelerator "); put_udec(hw);
        put_str(" (load "); put_udec(t.load);
        put_str(", compute "); put_udec(t.compute);
        put_str(", read "); put_udec(t.unload);
        put_str("), speed-up x"); put_udec(sw / hw);
        put_str(bad ? ", MISMATCH\n" : ", results agree\n");
    }
    put_str(errors ? "FAIL\n" : "PASS\n");
    GPIO_LED = errors ? 0xF0 : 0xFF;
    uart_flush();
    return errors;
}
