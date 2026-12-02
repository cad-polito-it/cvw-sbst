/* Floating-point post-processing (postprocess in the FPU): how a test reaches it.
 * Not a test: every function is used once, with fixed operands and no loop.
 *
 * The unit rounds and normalizes the results of the other units, selects the
 * special results (NaN, infinity, zero) and raises the exception flags. Here:
 * one inexact sum in each of the five rounding modes, then one result for each
 * flag (inexact, underflow, overflow, divide by zero, invalid), the flags read
 * and cleared after each. Needs F (test.mk). */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    SBST_FPU_BEGIN
    li       a1, 0x3f800001     /* 1 + 2^-23 */
    li       a2, 0x33800000     /* 2^-24: the sum is between two numbers */
    fmv.w.x  fa1, a1
    fmv.w.x  fa2, a2
    fadd.s   fa3, fa1, fa2, rne /* to nearest, ties to even */
    fmv.x.w  a3, fa3
    SBST_SIG a3
    fadd.s   fa3, fa1, fa2, rtz /* towards zero */
    fmv.x.w  a3, fa3
    SBST_SIG a3
    fadd.s   fa3, fa1, fa2, rdn /* down */
    fmv.x.w  a3, fa3
    SBST_SIG a3
    fadd.s   fa3, fa1, fa2, rup /* up */
    fmv.x.w  a3, fa3
    SBST_SIG a3
    fadd.s   fa3, fa1, fa2, rmm /* to nearest, ties away from zero */
    fmv.x.w  a3, fa3
    SBST_SIG a3
    fsflags  a3, zero           /* read and clear: inexact */
    SBST_SIG a3

    li       a1, 0x00800000     /* smallest normal number */
    fmv.w.x  fa1, a1
    li       a2, 0x3f000001     /* just above 0.5 */
    fmv.w.x  fa2, a2
    fmul.s   fa3, fa1, fa2      /* subnormal and inexact: underflow */
    fmv.x.w  a3, fa3
    SBST_SIG a3
    fsflags  a3, zero
    SBST_SIG a3
    li       a1, 0x7f000000     /* 2^127 */
    fmv.w.x  fa1, a1
    fmul.s   fa3, fa1, fa1      /* overflow: infinity */
    fmv.x.w  a3, fa3
    SBST_SIG a3
    fsflags  a3, zero
    SBST_SIG a3
    fmv.w.x  fa2, zero          /* +0.0 */
    fdiv.s   fa3, fa1, fa2      /* divide by zero: infinity */
    fmv.x.w  a3, fa3
    SBST_SIG a3
    fsflags  a3, zero
    SBST_SIG a3
    fsub.s   fa3, fa3, fa3      /* infinity - infinity: invalid, NaN */
    fmv.x.w  a3, fa3
    SBST_SIG a3
    fsflags  a3, zero
    SBST_SIG a3
    SBST_FPU_END
    ret
SBST_END
