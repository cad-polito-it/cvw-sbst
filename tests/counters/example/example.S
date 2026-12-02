/* Counters (csr.counters: Zicntr and Zihpm): how a test reaches them. Not a test:
 * every function is used once, with fixed values and no loop.
 *
 * cycle and instret count clock cycles and retired instructions; the hardware
 * performance counters 3-6 count branches, jumps, returns and wrong branch
 * predictions, each only while its mhpmevent register is not zero; mcountinhibit
 * stops a counter. A counter's value depends on when the test runs: sign
 * differences between two reads, never a value read once. mhpmevent3-6 and
 * mcountinhibit are saved first and restored at the end. Needs Zicntr and Zihpm
 * (test.mk). */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    addi   sp, sp, -32
    sw     ra, 0(sp)
    csrr   t0, mhpmevent3
    sw     t0, 4(sp)
    csrr   t0, mhpmevent4
    sw     t0, 8(sp)
    csrr   t0, mhpmevent5
    sw     t0, 12(sp)
    csrr   t0, mhpmevent6
    sw     t0, 16(sp)
    csrr   t0, mcountinhibit
    sw     t0, 20(sp)

    li     t0, 1                /* enable counters 3-6 and clear them */
    csrw   mhpmevent3, t0
    csrw   mhpmevent4, t0
    csrw   mhpmevent5, t0
    csrw   mhpmevent6, t0
    csrw   mhpmcounter3, zero
    csrw   mhpmcounter4, zero
    csrw   mhpmcounter5, zero
    csrw   mhpmcounter6, zero
    csrr   a1, cycle
    csrr   a2, instret
    beq    zero, zero, 1f       /* one branch */
1:  jal    t1, 2f               /* one jump */
2:  call   3f                   /* one call... */
    j      4f
3:  ret                         /* ...and one return */
4:  csrr   a3, instret
    sub    a3, a3, a2           /* instructions retired since the first read */
    SBST_SIG a3
    csrr   a3, cycle
    sub    a3, a3, a1           /* cycles since the first read */
    SBST_SIG a3
    csrr   a3, hpmcounter3
    SBST_SIG a3
    csrr   a3, hpmcounter4
    SBST_SIG a3
    csrr   a3, hpmcounter5
    SBST_SIG a3
    csrr   a3, hpmcounter6
    SBST_SIG a3
    csrr   a3, cycleh           /* the upper halves: 0 in a short program */
    SBST_SIG a3
    csrr   a3, instreth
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

    lw     t0, 20(sp)
    csrw   mcountinhibit, t0
    lw     t0, 16(sp)
    csrw   mhpmevent6, t0
    lw     t0, 12(sp)
    csrw   mhpmevent5, t0
    lw     t0, 8(sp)
    csrw   mhpmevent4, t0
    lw     t0, 4(sp)
    csrw   mhpmevent3, t0
    lw     ra, 0(sp)
    addi   sp, sp, 32
    ret
SBST_END
