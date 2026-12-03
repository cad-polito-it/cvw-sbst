/* Machine CSRs and trap logic (\priv.priv  without its counters): how a test
 * reaches them. Not a test: every function is used once, with fixed values and
 * no loop.
 *
 * The six CSR instructions on mscratch (saved first and restored at the end),
 * two read-only CSRs, mstatus.MIE set, cleared and put back as found, then one
 * trap of each kind a program can cause on purpose: ecall, ebreak, an illegal
 * instruction (an opcode this core does not implement), a misaligned load and a
 * misaligned store. The traps go to a handler of the test (SBST_TRAP_BEGIN,
 * sbst.inc), which adds mcause to the signature, skips the instruction and
 * returns with mret; SBST_TRAP_END puts back mtvec and the CSRs that the traps
 * overwrote (mepc, mcause, mtval, mstatus.MPP and MPIE). */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    SBST_TRAP_BEGIN csrtrap_example_handler
    csrr   a5, mscratch         /* saved, restored below */
    li     a1, 0x5a5aa5a5
    csrrw  zero, mscratch, a1   /* write */
    li     a2, 0x0f0f0000
    csrrs  a3, mscratch, a2     /* reads 0x5a5aa5a5, then sets bits: 0x5f5fa5a5 */
    SBST_SIG a3
    csrrc  a3, mscratch, a1     /* reads 0x5f5fa5a5, then clears bits: 0x05050000 */
    SBST_SIG a3
    csrrwi a3, mscratch, 21     /* reads 0x05050000, writes 21 */
    SBST_SIG a3
    csrrsi a3, mscratch, 10     /* reads 21, writes 31 */
    SBST_SIG a3
    csrrci a3, mscratch, 3      /* reads 31, writes 28 */
    SBST_SIG a3
    csrr   a3, mscratch         /* 28 */
    SBST_SIG a3
    csrw   mscratch, a5
    csrr   a3, misa             /* read-only: the extensions of the core */
    SBST_SIG a3
    csrr   a3, mhartid          /* read-only: 0 */
    SBST_SIG a3
    csrrsi a4, mstatus, 8       /* mstatus.MIE = 1 (mie is 0: no interrupt); a4 = as found */
    csrrci a3, mstatus, 8       /* MIE = 0; a3 has MIE set */
    andi   a3, a3, 8
    SBST_SIG a3
    andi   a4, a4, 8            /* MIE back as found */
    csrs   mstatus, a4

    ecall                       /* mcause 11 */
    ebreak                      /* mcause 3 */
    .word  0x0000000b           /* custom-0 opcode, not implemented: illegal, mcause 2 */
    lw     a3, 2(sp)            /* misaligned load, mcause 4; t4 = mtval */
    addi   a2, sp, 2
    sub    a3, t4, a2           /* mtval is the address: difference 0 */
    SBST_SIG a3
    sw     a1, 1(sp)            /* misaligned store, mcause 6 */
    SBST_TRAP_END
    ret

    SBST_TRAP_SKIP_HANDLER csrtrap_example_handler
SBST_END
