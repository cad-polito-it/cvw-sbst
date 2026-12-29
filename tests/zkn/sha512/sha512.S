/* RV32 SHA-512 (Zknh) self-test: sha512sig0h/l, sha512sig1h/l, sha512sum0r/1r.
 *
 * Straight-line routine applying five structured (rs1, rs2) operand pairs to
 * all six RV32 SHA-512 instructions and compacting every result into a0 with
 * SBST_SIG. Alternating bit patterns cover every adjacent-bit pair in the
 * sig0l/sig1l B[6:0] mask muxes and every op-select mux path in sha512_32.
 */
#include "sbst.inc"

.macro SHA512_ALL
    sha512sig0h a3, a1, a2
    SBST_SIG a3
    sha512sig0l a3, a1, a2
    SBST_SIG a3
    sha512sig1h a3, a1, a2
    SBST_SIG a3
    sha512sig1l a3, a1, a2
    SBST_SIG a3
    sha512sum0r a3, a1, a2
    SBST_SIG a3
    sha512sum1r a3, a1, a2
    SBST_SIG a3
.endm

.macro SHA512_VEC x, y
    li   a1, \x
    li   a2, \y
    SHA512_ALL
.endm

SBST_BEGIN
    SBST_SIG_INIT
    SHA512_VEC 0x55555555, 0xaaaaaaaa
    SHA512_VEC 0xaaaaaaaa, 0x55555555
    SHA512_VEC 0x33333333, 0xcccccccc
    SHA512_VEC 0x0f0f0f0f, 0xf0f0f0f0
    SHA512_VEC 0x00ff00ff, 0xff00ff01
    ret
SBST_END
