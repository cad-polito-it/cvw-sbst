#This test try every mask to apply to every zbs operation:
#using all 32 combinations of a1 for the first 5 bits, a2 is set, cleared,
#inverted... in every of its 32 bits. a2 is used as all 0s for setting and as
#all 1s for clearing, beacuse otherwise the fault is not arised. 
#for the immediate forms it is used a directive of gnu assembler, so that it
#is possible to do a cycle with immediates.

#include "sbst.inc"

SBST_BEGIN
    	SBST_SIG_INIT
    	li     a1, 0x0
	li     a4, 32 #counter for a1
cycle1: li     a2, 0x0
        bset   a3, a2, a1
    	SBST_SIG a3
	binv   a3, a2, a1
	SBST_SIG a3
	bext   a3, a2, a1
	SBST_SIG a3
	li     a2, -1
    	bclr   a3, a2, a1
    	SBST_SIG a3
    	bext   a3, a2, a1
    	SBST_SIG a3
	addi   a1, a1, 1
	bne    a4, a1, cycle1
	SBST_SIG a4 #shift the signature so that the two halves do not cancel


.irp i, 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31 #indefinite repeat, it is a directive of gnu assembler, that works as a for cycle
        li     a2, 0x0     
        bseti  a3, a2, \i
        SBST_SIG a3
        binvi  a3, a2, \i
        SBST_SIG a3  
        bexti  a3, a2, \i
        SBST_SIG a3  
        li     a2, -1    
        bclri  a3, a2, \i
        SBST_SIG a3
        bexti  a3, a2, \i
        SBST_SIG a3
.endr
    	ret
SBST_END
