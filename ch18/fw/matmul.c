// matmul.c - Project 18: the same 8 x 8 int8 matrix multiply, in software
// and on the accelerator.
#include "matmul.h"
#include "soc.h"

void matmul_sw(const int8_t a[N][N], const int8_t b[N][N],
               int32_t c[N][N]) {
    for (int i = 0; i < N; i++)
        for (int j = 0; j < N; j++) {
            int32_t s = 0;
            for (int k = 0; k < N; k++)
                s += a[i][k] * b[k][j];   // RV32I: a call to __mulsi3
            c[i][j] = s;
        }
}

// Four int8 elements go in each 32-bit word, so a row of 8 is two words.
static uint32_t pack4(const int8_t *p) {
    return (uint32_t)(uint8_t)p[0]         | (uint32_t)(uint8_t)p[1] << 8 |
           (uint32_t)(uint8_t)p[2] << 16   | (uint32_t)(uint8_t)p[3] << 24;
}

void matmul_hw(const int8_t a[N][N], const int8_t b[N][N],
               int32_t c[N][N], struct hw_times *t) {
    uint64_t t0 = cycles();
    for (int r = 0; r < N; r++) {
        ACC_A[2 * r]     = pack4(&a[r][0]);
        ACC_A[2 * r + 1] = pack4(&a[r][4]);
        ACC_B[2 * r]     = pack4(&b[r][0]);
        ACC_B[2 * r + 1] = pack4(&b[r][4]);
    }
    uint64_t t1 = cycles();
    ACC_CTRL = 1;                          // start
    while (ACC_CTRL & ACC_BUSY)
        ;
    uint64_t t2 = cycles();
    for (int i = 0; i < N * N; i++)
        c[i / N][i % N] = ACC_C[i];
    uint64_t t3 = cycles();
    if (t) {
        t->load    = (uint32_t)(t1 - t0);
        t->compute = (uint32_t)(t2 - t1);
        t->unload  = (uint32_t)(t3 - t2);
    }
}
