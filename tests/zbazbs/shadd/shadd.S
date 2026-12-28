/* Zba adds a register shifted left by 1, 2 or 3 bits (address of an element of
 * an array of halfwords, words, doublewords). */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    li     a2, 0x0 #so that the result is just the shift, the adder mustn't be tested here
.irp v, 0x11111111, 0x22222222, 0x44444444, 0x88888888
    li     a1, \v
    sh1add a3, a1, a2           /* (a1 << 1) + a2 */
    SBST_SIG a3
    sh2add a3, a1, a2           /* (a1 << 2) + a2 */
    SBST_SIG a3
    sh3add a3, a1, a2           /* (a1 << 3) + a2 */
    SBST_SIG a3
.endr
    ret
SBST_END
