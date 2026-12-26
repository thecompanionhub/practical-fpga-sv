// riscv_test.h - Project 18: the "environment" that the official
// riscv-tests ISA tests expect, for a core with no CSRs or traps. Each
// test starts at address 0 and ends by writing GPIO EXIT: 0 for a pass,
// or the number of the failing test case.
#ifndef RISCV_TEST_H
#define RISCV_TEST_H

#define RVTEST_RV32U .macro init; .endm
#define RVTEST_RV64U RVTEST_RV32U
#define TESTNUM gp

#define RVTEST_CODE_BEGIN       \
        .section .text.start;   \
        .align 2;               \
        .globl _start;          \
_start:                         \
        li TESTNUM, 0;

#define RVTEST_CODE_END unimp

#define RVTEST_PASS             \
        fence;                  \
        li t0, 0x30000008;      \
        sw zero, 0(t0);         \
1:      j 1b;

#define RVTEST_FAIL             \
        fence;                  \
        li t0, 0x30000008;      \
        sw TESTNUM, 0(t0);      \
1:      j 1b;

#define EXTRA_DATA
#define RVTEST_DATA_BEGIN EXTRA_DATA .align 4; .global begin_signature; \
        begin_signature:
#define RVTEST_DATA_END .align 4; .global end_signature; end_signature:

#endif
