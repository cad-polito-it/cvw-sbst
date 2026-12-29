/* Result selection mux: testing if the output of the 0010 (ZBB results) and 0011 (ZBC results) selection is correctly selected; 0000 (normal instructions) and 0001 (ZBA/ZBS instructions) are not
tested since they are already tested in the other tests inside the folder /tests/zbazbs, it would only add cycles without increasing coverage */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
.irp v, 0xAAAAAAAA, 0x55555555    
    li a1, 0x1
    li a2, \v /*testing alternated values for a2 (101010101...)*/
    max a3, a2, a2 /*testing the 0010 selection (ZBB) */
    SBST_SIG a3
    clmul a3, a1, a2 /*testing the 0011 selection (ZBC)*/
    SBST_SIG a3  
    clmulr a3, a1, a2 /*testing again the 0011 because the clmulr goes through different stages respect to clmul, so it finds different faults*/
    SBST_SIG a3
    clmulr a3, a2, a2 /*alternating values through the bit reversal*/
    SBST_SIG a3
.endr
    ret
SBST_END
