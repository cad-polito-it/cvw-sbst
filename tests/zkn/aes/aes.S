/* RV32 AES (Zkne/Zknd) self-test: aes32esi, aes32esmi, aes32dsi, aes32dsmi.
 *
 * Covers all 256 byte values in two 32-iteration halves (0x00..0x7f and
 * 0x80..0xff) using aes32esmi and aes32dsmi across all four byte selectors
 * (bs = 0..3). Starting each group from zero prevents stale-accumulator
 * aliasing across iterations. A standalone aes32esmi + SBST_SIG between the
 * two halves detects aes32e.mb SA0 faults without 4-way ROUND XOR cancellation
 * and shifts the second half to 33 SBST_SIG rotations from the first (avoiding
 * 32-step aliasing for S-box gates independent of a[7]). Post-loop FINAL and
 * FINAL_BOTH blocks cover all aes32esi/aes32dsi rmux paths and separate all
 * four byte lanes in ZKN32's bs input mux.
 */
#include "sbst.inc"

.macro ROUND_START op
    \op a3, zero, a2, 0
    \op a3, a3, a2, 1
    \op a3, a3, a2, 2
    \op a3, a3, a2, 3
.endm

.macro ROUND op
    \op a3, a3, a2, 0
    \op a3, a3, a2, 1
    \op a3, a3, a2, 2
    \op a3, a3, a2, 3
.endm

.macro FINAL op, word
    li   a2, \word
    ROUND_START \op
    SBST_SIG a3
.endm

.macro FINAL_BOTH word
    li   a2, \word
    ROUND_START aes32esi
    ROUND aes32dsi
    SBST_SIG a3
.endm

SBST_BEGIN
    SBST_SIG_INIT
    li   a2, 0x03020100        /* bytes 0x00..0x03 */
    li   t0, 0x04040404        /* step to the next four bytes */
    li   t1, 0x83828180        /* end of first half (after 0x7f7e7d7c) */
1:
    ROUND_START aes32esmi
    ROUND aes32dsmi
    SBST_SIG a3
    add  a2, a2, t0
    bne  a2, t1, 1b

    /* Standalone aes32esmi (bs = 0): catches aes32e.mb SA0 faults without
     * 4-way ROUND XOR cancellation and offsets the second half by 33 steps. */
    aes32esmi a3, zero, a2, 0
    SBST_SIG a3

    li   t1, 0x04030200        /* end of second half (after 0xfffefdfc) */
2:
    ROUND_START aes32esmi
    ROUND aes32dsmi
    SBST_SIG a3
    add  a2, a2, t0
    bne  a2, t1, 2b

    /* Final-round rmux coverage: minimal S-box / InvS-box output sets */
    FINAL aes32esi, 0x0047eda3 /* SboxOut: 0x0a, 0x55, 0xa0, 0x63 */
    FINAL aes32dsi, 0x00117182 /* InvSboxOut: 0x11, 0x2c, 0xe3, 0x52 */

    /* Distinct byte-lane patterns on both aes32esi and aes32dsi to cover all
     * 4:1 bs input mux and bs decoder faults in ZKN32 */
    FINAL_BOTH 0x00ff00ff
    FINAL_BOTH 0xff00ff00
    FINAL_BOTH 0x0000ffff
    FINAL_BOTH 0xffff0000
    ret
SBST_END
