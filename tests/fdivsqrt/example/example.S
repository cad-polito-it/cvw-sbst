/* Floating-point divider and square root (fdivsqrt in the FPU): how a test reaches
 * it. Not a test: every function is used once, with fixed operands and no loop.
 *
 * The unit computes fdiv.s and fsqrt.s iteratively, several bits per cycle; the
 * pipeline waits for it. Operands come from integer registers (fmv.w.x) and
 * results go back (fmv.x.w) to enter the signature, with the accrued exception
 * flags. The FPU is off after reset: SBST_FPU_BEGIN turns it on and SBST_FPU_END
 * restores mstatus.FS and fcsr. Needs F (test.mk). */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    SBST_FPU_BEGIN
    li       a1, 0x40490fdb     /* 3.14159274 */
    li       a2, 0x40000000     /* 2.0 */
    fmv.w.x  fa1, a1
    fmv.w.x  fa2, a2
    fdiv.s   fa3, fa1, fa2      /* pi / 2 */
    fmv.x.w  a3, fa3
    SBST_SIG a3
    fsqrt.s  fa3, fa1           /* sqrt(pi) */
    fmv.x.w  a3, fa3
    SBST_SIG a3
    frflags  a3                 /* inexact */
    SBST_SIG a3
    SBST_FPU_END
    ret
SBST_END
