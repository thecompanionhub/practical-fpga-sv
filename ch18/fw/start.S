# start.S - Project 18: the first instructions after reset. Set up the
# stack and the global pointer, clear .bss, call main(), then report
# main's return value in the EXIT register and stop.
    .section .text.start
    .globl _start
_start:
    la    sp, __stack_top
    .option push
    .option norelax
    la    gp, __global_pointer$
    .option pop
    la    t0, __bss_start
    la    t1, __bss_end
1:  bgeu  t0, t1, 2f
    sw    zero, 0(t0)
    addi  t0, t0, 4
    j     1b
2:  call  main
    li    t0, 0x30000008          # GPIO EXIT
    sw    a0, 0(t0)
3:  j     3b
