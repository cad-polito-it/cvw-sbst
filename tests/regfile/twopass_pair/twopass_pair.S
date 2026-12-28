/* The test writes known values into the registers, reads them back through
both read ports, and compacts the responses into a signature. Registers are
read in pairs by SIG_PAIR, one on each port:
signature = rotate_left(signature, 1) XOR (ra1 + rb1).
The pairs form a chain, so that every register is read once on each port.
The test runs in two passes, the first with the chosen values and the second
with their bitwise complements, so that every bit of the tested registers
holds both 0 and 1. */

#include "sbst.inc"

/* Folds two registers into sig: ra1 is read on port 1, rb1 on port 2. */
.macro SIG_PAIR ra1, rb1, sig, t1, t2
    slli \t1, \sig, 1
    srli \t2, \sig, 31
    or   \sig, \t1, \t2         /* sig rotated left by one */
    add  \t1, \ra1, \rb1        /* both registers under test */
    xor  \sig, \sig, \t1
.endm

/* Reads every register under test on both ports. */
.macro READ_ALL
    SIG_PAIR t0, t1, a0, t5, t6
    SIG_PAIR t1, t2, a0, t5, t6
    SIG_PAIR t2, t3, a0, t5, t6
    SIG_PAIR t3, t4, a0, t5, t6
    SIG_PAIR t4, a1, a0, t5, t6
    SIG_PAIR a1, a2, a0, t5, t6
    SIG_PAIR a2, a3, a0, t5, t6
    SIG_PAIR a3, a4, a0, t5, t6
    SIG_PAIR a4, a5, a0, t5, t6
    SIG_PAIR a5, a6, a0, t5, t6
    SIG_PAIR a6, a7, a0, t5, t6
    SIG_PAIR a7, ra, a0, t5, t6
    SIG_PAIR ra, gp, a0, t5, t6
    SIG_PAIR gp, tp, a0, t5, t6
    SIG_PAIR tp, s0, a0, t5, t6
    SIG_PAIR s0, s1, a0, t5, t6
    SIG_PAIR s1, s2, a0, t5, t6
    SIG_PAIR s2, s3, a0, t5, t6
    SIG_PAIR s3, s4, a0, t5, t6
    SIG_PAIR s4, s5, a0, t5, t6
    SIG_PAIR s5, s6, a0, t5, t6
    SIG_PAIR s6, s7, a0, t5, t6
    SIG_PAIR s7, s8, a0, t5, t6
    SIG_PAIR s8, s9, a0, t5, t6
    SIG_PAIR s9, s10, a0, t5, t6
    SIG_PAIR s10, s11, a0, t5, t6
    SIG_PAIR s11, t0, a0, t5, t6    /* closes the chain */
.endm

SBST_BEGIN
    
    addi sp, sp, -64            /* 15 registers = 60 bytes, sp stays 16-byte aligned */
    sw   ra, 0(sp)
    sw   gp, 4(sp)
    sw   tp, 8(sp)
    sw   s0, 12(sp)
    sw   s1, 16(sp)
    sw   s2, 20(sp)
    sw   s3, 24(sp)
    sw   s4, 28(sp)
    sw   s5, 32(sp)
    sw   s6, 36(sp)
    sw   s7, 40(sp)
    sw   s8, 44(sp)
    sw   s9, 48(sp)
    sw   s10, 52(sp)
    sw   s11, 56(sp)

    SBST_SIG_INIT                   /* Initialize the signature to 0 in a0 */
    /* Pass 1: write all, then read all. */
    li   t0, 0x5a5                  /* x5 = 00101: even parity  */
    li   t1, 0x5a5                  /* x6 = 00110: even parity  */
    li   t2, ~0x5a5                 /* x7 = 00111: odd parity   */

    li   t3, ~0x5a5                 /* x28 = 11100: odd parity  */
    li   t4, 0x5a5                  /* x29 = 11101: even parity */

    li   a1, ~0x5a5                 /* x11 = 01011: odd parity  */
    li   a2, 0x5a5                  /* x12 = 01100: even parity */
    li   a3, ~0x5a5                 /* x13 = 01101: odd parity  */
    li   a4, ~0x5a5                 /* x14 = 01110: odd parity  */
    li   a5, 0x5a5                  /* x15 = 01111: even parity */
    li   a6, ~0x5a5                 /* x16 = 10000: odd parity  */
    li   a7, 0x5a5                  /* x17 = 10001: even parity */

    li   ra, ~0x5a5                 /* x1 = 00001: odd parity   */
    li   gp, 0x5a5                  /* x3 = 00011: even parity  */
    li   tp, ~0x5a5                 /* x4 = 00100: odd parity   */

    li   s0, ~0x5a5                 /* x8 = 01000: odd parity  */
    li   s1, 0x5a5                  /* x9 = 01001: even parity */

    li   s2, 0x5a5                  /* x18 = 10010: even parity  */
    li   s3, ~0x5a5                 /* x19 = 10011: odd parity  */
    li   s4, 0x5a5                  /* x20 = 10100: even parity */
    li   s5, ~0x5a5                 /* x21 = 10101: odd parity  */
    li   s6, ~0x5a5                 /* x22 = 10110: odd parity */    
    li   s7, 0x5a5                  /* x23 = 10111: even parity  */
    li   s8, 0x5a5                  /* x24 = 11000: even parity  */
    li   s9, ~0x5a5                 /* x25 = 11001: odd parity */
    li   s10, ~0x5a5                /* x26 = 11010: odd parity  */
    li   s11, 0x5a5                 /* x27 = 11011: even parity */  

    READ_ALL

    /* Pass 2: the complements. */
    /* The parity is the opposite and so the value for each register */

    li   t0, ~0x5a5
    li   t1, ~0x5a5
    li   t2, 0x5a5
    li   t3, 0x5a5    
    li   t4, ~0x5a5    
    li   a1, 0x5a5    
    li   a2, ~0x5a5    
    li   a3, 0x5a5    
    li   a4, 0x5a5    
    li   a5, ~0x5a5    
    li   a6, 0x5a5    
    li   a7, ~0x5a5

    li   ra, 0x5a5                 
    li   gp, ~0x5a5                  
    li   tp, 0x5a5                 

    li   s0, 0x5a5                 
    li   s1, ~0x5a5                  

    li   s2, ~0x5a5                  
    li   s3, 0x5a5                 
    li   s4, ~0x5a5                  
    li   s5, 0x5a5                 
    li   s6, 0x5a5                     
    li   s7, ~0x5a5                  
    li   s8, ~0x5a5                  
    li   s9, 0x5a5                 
    li   s10, 0x5a5                
    li   s11, ~0x5a5                 

    READ_ALL

    mv   s2, sp     /* Stack pointer */
    mv   s3, a0     /* Signature */

    li   sp, ~0x5a5                 /* x2 = 00010: odd parity */ 
    li   a0, 0x5a5                  /* x10 = 01010: even parity */
    li   t5, 0x5a5                  /* x30 = 11110: even parity */
    li   t6, ~0x5a5                 /* x31 = 11111: odd parity */

    SIG_PAIR sp, a0, s3, s0, s1
    SIG_PAIR a0, t5, s3, s0, s1
    SIG_PAIR t5, t6, s3, s0, s1
    SIG_PAIR t6, sp, s3, s0, s1

    li   sp, 0x5a5                
    li   a0, ~0x5a5                
    li   t5, ~0x5a5                
    li   t6, 0x5a5                 

    SIG_PAIR sp, a0, s3, s0, s1
    SIG_PAIR a0, t5, s3, s0, s1
    SIG_PAIR t5, t6, s3, s0, s1
    SIG_PAIR t6, sp, s3, s0, s1

    mv   sp, s2     /* Stack pointer restored */
    mv   a0, s3     /* Signature restored*/

    lw   ra, 0(sp)
    lw   gp, 4(sp)
    lw   tp, 8(sp)
    lw   s0, 12(sp)
    lw   s1, 16(sp)
    lw   s2, 20(sp)
    lw   s3, 24(sp)
    lw   s4, 28(sp)
    lw   s5, 32(sp)
    lw   s6, 36(sp)
    lw   s7, 40(sp)
    lw   s8, 44(sp)
    lw   s9, 48(sp)
    lw   s10, 52(sp)
    lw   s11, 56(sp)
    addi sp, sp, 64

    ret                     /* Gives signature stored in a0*/
SBST_END
