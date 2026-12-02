/* Floating-point register file (fregfile in the FPU): how a test reaches it. Not a
 * test: every function is used once, with fixed values and no loop.
 *
 * 32 registers f0-f31 with one write port and three read ports: fmadd.s reads
 * three registers at once. A value enters from an integer register (fmv.w.x) or
 * from memory (flw), and leaves to an integer register (fmv.x.w) or to memory
 * (fsw). f8-f9 and f18-f27 are callee-saved in the calling convention: this
 * example does not use them. Needs F (test.mk). */
#include "sbst.inc"

SBST_DATA
fregfile_example_word:
    .word 0x3fc00000            /* 1.5 */

SBST_BEGIN
    SBST_SIG_INIT
    SBST_FPU_BEGIN
    li       a1, 0x40000000     /* 2.0 */
    fmv.w.x  ft0, a1            /* write port, from an integer register */
    la       a2, fregfile_example_word
    flw      ft1, 0(a2)         /* write port, from memory */
    li       a1, 0x3f800000     /* 1.0 */
    fmv.w.x  ft2, a1
    fmadd.s  ft3, ft0, ft1, ft2 /* three read ports: 2.0 * 1.5 + 1.0 = 4.0 */
    fmv.x.w  a3, ft3            /* read, to an integer register */
    SBST_SIG a3
    addi     sp, sp, -16
    fsw      ft3, 0(sp)         /* read, to memory */
    lw       a3, 0(sp)
    addi     sp, sp, 16
    SBST_SIG a3
    SBST_FPU_END
    ret
SBST_END
