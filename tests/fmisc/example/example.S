/* The rest of the FPU (conversions, comparisons, sign injection, classification,
 * unpacking, control and pipeline): how a test reaches it. Not a test: every
 * function is used once, with fixed operands and no loop.
 *
 * Conversions between integer and float (fcvt), comparisons (feq, flt, fle),
 * minimum and maximum, the three sign injections (fsgnj, fsgnjn, fsgnjx: also
 * fmv.s, fneg.s, fabs.s) and fclass. Every instruction goes through the decoder of
 * the FPU (fctrl) and the unpacking of its operands. Needs F (test.mk). */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    SBST_FPU_BEGIN
    li        a1, -7
    fcvt.s.w  fa1, a1           /* -7.0 */
    fmv.x.w   a3, fa1
    SBST_SIG a3
    fcvt.s.wu fa2, a1           /* 4294967289 as a float: inexact */
    fmv.x.w   a3, fa2
    SBST_SIG a3
    li        a2, 0x40b80000    /* 5.75 */
    fmv.w.x   fa3, a2
    fcvt.w.s  a3, fa3, rtz      /* 5 */
    SBST_SIG a3
    fcvt.wu.s a3, fa3           /* 6, rounded to nearest */
    SBST_SIG a3
    feq.s     a3, fa1, fa3      /* 0 */
    SBST_SIG a3
    flt.s     a3, fa1, fa3      /* 1 */
    SBST_SIG a3
    fle.s     a3, fa3, fa1      /* 0 */
    SBST_SIG a3
    fmin.s    fa4, fa1, fa3     /* -7.0 */
    fmv.x.w   a3, fa4
    SBST_SIG a3
    fmax.s    fa4, fa1, fa3     /* 5.75 */
    fmv.x.w   a3, fa4
    SBST_SIG a3
    fsgnj.s   fa4, fa3, fa1     /* -5.75 */
    fmv.x.w   a3, fa4
    SBST_SIG a3
    fsgnjn.s  fa4, fa3, fa1     /* 5.75 */
    fmv.x.w   a3, fa4
    SBST_SIG a3
    fsgnjx.s  fa4, fa1, fa1     /* 7.0 */
    fmv.x.w   a3, fa4
    SBST_SIG a3
    fclass.s  a3, fa1           /* negative normal number: bit 1 */
    SBST_SIG a3
    frflags   a3
    SBST_SIG a3
    SBST_FPU_END
    ret
SBST_END
