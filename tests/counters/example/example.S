/* Counters (csr.counters: Zicntr and Zihpm): how a test reaches them. Not a test:
 * every function is used once, with fixed values and no loop.
 *
 * cycle and instret count clock cycles and retired instructions; the hardware
 * performance counters 3-6 count branches, jumps, returns and wrong branch
 * predictions, each only while its mhpmevent register is not zero; mcountinhibit
 * stops a counter. A counter's value depends on when the test runs: sign
 * differences between two reads, never a value read once. cycle and instret have
 * 64 bits, read in two halves: the upper half is read before and after the lower
 * one, again if it changed in between, and the difference is computed on 64 bits,
 * with the borrow of the lower half. Every CSR the example writes is saved first
 * and restored at the end: mcountinhibit, mhpmevent3-6 and the counters
 * mhpmcounter3-6 with their upper halves (mhpmcounter3h-6h), written back while
 * they are stopped. mcountinhibit is cleared for the counters used, so that what
 * the caller left in it does not change the signature. Needs Zicntr and Zihpm
 * (test.mk). */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    addi   sp, sp, -64
    sw     ra, 0(sp)
    csrr   t0, mcountinhibit    /* save mcountinhibit, then stop counters 3-6 */
    sw     t0, 20(sp)
    li     t1, 0x78
    csrs   mcountinhibit, t1
    csrr   t0, mhpmevent3
    sw     t0, 4(sp)
    csrr   t0, mhpmevent4
    sw     t0, 8(sp)
    csrr   t0, mhpmevent5
    sw     t0, 12(sp)
    csrr   t0, mhpmevent6
    sw     t0, 16(sp)
    csrr   t0, mhpmcounter3     /* save the counters, both halves */
    sw     t0, 24(sp)
    csrr   t0, mhpmcounter3h
    sw     t0, 28(sp)
    csrr   t0, mhpmcounter4
    sw     t0, 32(sp)
    csrr   t0, mhpmcounter4h
    sw     t0, 36(sp)
    csrr   t0, mhpmcounter5
    sw     t0, 40(sp)
    csrr   t0, mhpmcounter5h
    sw     t0, 44(sp)
    csrr   t0, mhpmcounter6
    sw     t0, 48(sp)
    csrr   t0, mhpmcounter6h
    sw     t0, 52(sp)

    li     t1, 0x7d             /* cycle, instret and counters 3-6 running */
    csrc   mcountinhibit, t1
    li     t0, 1                /* enable counters 3-6 and clear them */
    csrw   mhpmevent3, t0
    csrw   mhpmevent4, t0
    csrw   mhpmevent5, t0
    csrw   mhpmevent6, t0
    csrw   mhpmcounter3, zero
    csrw   mhpmcounter4, zero
    csrw   mhpmcounter5, zero
    csrw   mhpmcounter6, zero
5:  csrr   a4, cycleh           /* cycle, 64 bits: a4 (upper), a1 (lower) */
    csrr   a1, cycle
    csrr   t2, cycleh
    bne    a4, t2, 5b           /* the lower half carried into the upper one: again */
6:  csrr   a5, instreth         /* instret, 64 bits: a5, a2 */
    csrr   a2, instret
    csrr   t2, instreth
    bne    a5, t2, 6b
    beq    zero, zero, 1f       /* one branch */
1:  jal    t1, 2f               /* one jump */
2:  call   3f                   /* one call... */
    j      4f
3:  ret                         /* ...and one return */
4:  csrr   t2, instreth         /* instructions retired since the first read */
    csrr   a3, instret
    csrr   t0, instreth
    bne    t2, t0, 4b
    sub    t0, a3, a2           /* lower half of the difference */
    sltu   a3, a3, a2           /* borrow */
    sub    t2, t2, a5
    sub    t2, t2, a3           /* upper half of the difference: 0 in a short window */
    SBST_SIG t0
    SBST_SIG t2
7:  csrr   t2, cycleh           /* cycles since the first read */
    csrr   a3, cycle
    csrr   t0, cycleh
    bne    t2, t0, 7b
    sub    t0, a3, a1
    sltu   a3, a3, a1
    sub    t2, t2, a4
    sub    t2, t2, a3
    SBST_SIG t0
    SBST_SIG t2
    csrr   a3, hpmcounter3
    SBST_SIG a3
    csrr   a3, hpmcounter4
    SBST_SIG a3
    csrr   a3, hpmcounter5
    SBST_SIG a3
    csrr   a3, hpmcounter6
    SBST_SIG a3

    csrsi  mcountinhibit, 5     /* stop cycle and instret */
    csrr   a1, mcycle
    csrr   a2, minstret
    csrr   a3, mcycle
    sub    a3, a3, a1           /* 0: stopped */
    SBST_SIG a3
    csrr   a3, minstret
    sub    a3, a3, a2
    SBST_SIG a3
    li     t0, 0x12345
    csrw   mhpmcounter3, t0     /* a machine counter can be written */
    csrr   a3, mhpmcounter3
    SBST_SIG a3

    li     t1, 0x78             /* stop counters 3-6 and put them back */
    csrs   mcountinhibit, t1
    lw     t0, 24(sp)
    csrw   mhpmcounter3, t0
    lw     t0, 28(sp)
    csrw   mhpmcounter3h, t0
    lw     t0, 32(sp)
    csrw   mhpmcounter4, t0
    lw     t0, 36(sp)
    csrw   mhpmcounter4h, t0
    lw     t0, 40(sp)
    csrw   mhpmcounter5, t0
    lw     t0, 44(sp)
    csrw   mhpmcounter5h, t0
    lw     t0, 48(sp)
    csrw   mhpmcounter6, t0
    lw     t0, 52(sp)
    csrw   mhpmcounter6h, t0
    lw     t0, 16(sp)
    csrw   mhpmevent6, t0
    lw     t0, 12(sp)
    csrw   mhpmevent5, t0
    lw     t0, 8(sp)
    csrw   mhpmevent4, t0
    lw     t0, 4(sp)
    csrw   mhpmevent3, t0
    lw     t0, 20(sp)           /* last: the counters start again as found */
    csrw   mcountinhibit, t0
    lw     ra, 0(sp)
    addi   sp, sp, 64
    ret
SBST_END
