// matmul.h - Project 18: 8 x 8 matrix multiply, C = A x B.
#ifndef MATMUL_H
#define MATMUL_H
#include <stdint.h>
#define N 8

struct hw_times { uint32_t load, compute, unload; };   // in clock cycles

void matmul_sw(const int8_t a[N][N], const int8_t b[N][N], int32_t c[N][N]);
void matmul_hw(const int8_t a[N][N], const int8_t b[N][N], int32_t c[N][N],
               struct hw_times *t);
#endif
