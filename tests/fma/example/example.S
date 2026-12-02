/* Fused multiply-add unit (fma in the FPU): how a test reaches it. Not a test:
 * every function is used once, with fixed operands and no loop.
 *
 * The unit computes x * y + z with one rounding: the four fused forms (fmadd,
 * fmsub, fnmadd, fnmsub) and, with one operand fixed by the FPU, fadd, fsub
 * (y = 1) and fmul (z = 0). Its result is rounded by the post-processing unit.
 * Needs F (test.mk). */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    SBST_FPU_BEGIN
    li       a1, 0x3fc00000     /* 1.5 */
    li       a2, 0xc0200000     /* -2.5 */
    li       a3, 0x40800000     /* 4.0 */
    fmv.w.x  fa1, a1
    fmv.w.x  fa2, a2
    fmv.w.x  fa3, a3
    fadd.s   fa4, fa1, fa2      /* -1.0 */
    fmv.x.w  a4, fa4
    SBST_SIG a4
    fsub.s   fa4, fa1, fa2      /* 4.0 */
    fmv.x.w  a4, fa4
    SBST_SIG a4
    fmul.s   fa4, fa1, fa2      /* -3.75 */
    fmv.x.w  a4, fa4
    SBST_SIG a4
    fmadd.s  fa4, fa1, fa2, fa3 /* 1.5 * -2.5 + 4 = 0.25 */
    fmv.x.w  a4, fa4
    SBST_SIG a4
    fmsub.s  fa4, fa1, fa2, fa3 /* -7.75 */
    fmv.x.w  a4, fa4
    SBST_SIG a4
    fnmadd.s fa4, fa1, fa2, fa3 /* -0.25 */
    fmv.x.w  a4, fa4
    SBST_SIG a4
    fnmsub.s fa4, fa1, fa2, fa3 /* 7.75 */
    fmv.x.w  a4, fa4
    SBST_SIG a4
    SBST_FPU_END
    ret
SBST_END
