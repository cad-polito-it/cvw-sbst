/* Mask decoder of Zbs: bset on all zeros writes the whole mask to the result,
 * for each of the 32 positions. The other Zbs instructions and the immediate
 * forms use the same decoder: once each. Also added tests for the mux selection after the decoder (li a1, -32 and sh1add) */

#include "sbst.inc"

SBST_BEGIN
    	SBST_SIG_INIT
    	li     a1, 0x0
	li     a4, 32 /* counter for a1 */
cycle1: li     a2, 0x0
        bset   a3, a2, a1 /* a3 = a2 | (1 << a1)       (using only the lower 5 bits of a1, because the max shift is 31) */
        sh1add a5, a2, a1      /* a5 = a1: the mask must not appear here */
        xor    a3, a3, a5    /* just to avoid to use two SBST_SIG first on a3 and then on a5, in this way we have less cycles*/
    	SBST_SIG a3
	addi   a1, a1, 1
	bne    a4, a1, cycle1
        bseti  a3, a2, 0b101
        SBST_SIG a3
        binvi  a3, a2, 0b1010
        SBST_SIG a3
        li a2, -1
        li a1, -32   /* putting all bits at 1 except for lower 5, so that it can also be tested if it is taking the wrong bit ranges */
        binv   a3, a2, a1 /* a3 = a2 ^ (1 << a1)       (toggling a bit of a2 in position indicated by a1, still using only lower 5 bits) */
        SBST_SIG a3
        bext   a3, a2, a1 /* extract a bit of a2 in position a1, and putting it into position 0 of a3, clearing all the other bits  */       
        SBST_SIG a3
        bclr   a3, a2, a1 /* a3 = a2 & ~(1 << a1) */  
        SBST_SIG a3
        binvi  a3, a2, 0b00001010
        SBST_SIG a3
        bexti  a3, a2, 0b00011111
        SBST_SIG a3
        bclri a3, a2, 0b00010101
        SBST_SIG a3
    	ret
SBST_END
