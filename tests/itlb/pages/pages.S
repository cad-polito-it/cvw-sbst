#include "sbst.inc"

SBST_DATA
    .balign 4096
itlb_pages_root: .space 4096
itlb_pages_l0:   .space 4096
itlb_pages_l0p:  .space 4096

SBST_RODATA
itlb_pages_vpn1:
    .half 0x001, 0x002, 0x004, 0x008, 0x010, 0x020, 0x040, 0x080, 0x100, 0x155, 0x2aa, 0x3ff
itlb_pages_vpn1_end:
itlb_pages_vpn0:
    .half 0x000, 0x001, 0x002, 0x004, 0x008, 0x010, 0x020, 0x040, 0x080, 0x100, 0x200, 0x155, 0x2aa, 0x3ff
itlb_pages_vpn0_end:

SBST_BEGIN
    SBST_SIG_INIT
    SBST_TRAP_BEGIN itlb_pages_handler
    la   a3, itlb_pages_root
    li   a2, 0x200000cf
    li   t0, 0x800
    add  a4, a3, t0
    sw   a2, 0(a4)
    la   a5, itlb_pages_l0
    srli a2, a5, 12
    slli a2, a2, 10
    ori  a2, a2, 0x01
    la   t0, itlb_pages_vpn1
    la   t1, itlb_pages_vpn1_end
1:  lhu  t2, 0(t0)
    slli t2, t2, 2
    add  t2, t2, a3
    sw   a2, 0(t2)
    addi t0, t0, 2
    bne  t0, t1, 1b
    la   a7, itlb_pages_snippet
    srli a2, a7, 12
    slli a2, a2, 10
    ori  a2, a2, 0x4b
    la   t0, itlb_pages_vpn0
    la   t1, itlb_pages_vpn0_end
2:  lhu  t2, 0(t0)
    slli t2, t2, 2
    add  t2, t2, a5
    sw   a2, 0(t2)
    addi t0, t0, 2
    bne  t0, t1, 2b
    la   a5, itlb_pages_l0p
    srli t2, a5, 12
    slli t2, t2, 10
    ori  t2, t2, 0x01
    sw   t2, 12(a3)
    srli a2, a7, 12
    slli a2, a2, 10
    ori  t2, a2, 0xc7
    sw   t2, 0(a5)
    ori  t2, a2, 0x59
    sw   t2, 4(a5)
    ori  t2, a2, 0x09
    sw   t2, 8(a5)
    ori  t2, a2, 0x4d
    sw   t2, 16(a5)
    slli a7, a7, 20
    srli a7, a7, 20
    csrr a6, satp
    srli a2, a3, 12
    li   t0, 0x80000000
    or   a2, a2, t0
    csrw satp, a2
    sfence.vma
    li   a1, 0
    la   a4, itlb_pages_vpn1
    la   a5, itlb_pages_vpn1_end

    SBST_PRIV_ENTER 1
3:  lhu  a2, 0(a4)
    slli a2, a2, 22
    or   a2, a2, a7
    la   t1, itlb_pages_vpn0
    la   t2, itlb_pages_vpn0_end
    lhu  a3, 0(t1)
    slli a3, a3, 12
    add  a3, a3, a2
4:  lhu  t3, 0(t1)
    slli t3, t3, 12
    add  t3, t3, a2
    jalr t0, 0(t3)
    jalr t0, 0(a3)
    addi t1, t1, 2
    bne  t1, t2, 4b
    addi a4, a4, 2
    bne  a4, a5, 3b
    li   a2, 0x00c00000
    or   a2, a2, a7
    li   t1, 0x1000
    jalr t0, 0(a2)
    add  a2, a2, t1
    jalr t0, 0(a2)
    add  a2, a2, t1
    jalr t0, 0(a2)
    add  a2, a2, t1
    jalr t0, 0(a2)
    add  a2, a2, t1
    jalr t0, 0(a2)
    li   a2, 0x00400000
    or   a2, a2, a7
    jalr t0, 0(a2)
    sfence.vma a2, zero
    jalr t0, 0(a2)
    SBST_PRIV_EXIT
    SBST_SIG a1

    la   a3, itlb_pages_root
    li   t0, 0x800
    add  a4, a3, t0
    li   a2, 0x200000df
    sw   a2, 0(a4)
    sfence.vma
    SBST_PRIV_ENTER 0
    li   a2, 0x00c01000
    or   a2, a2, a7
    jalr t0, 0(a2)
    li   a2, 0x00400000
    or   a2, a2, a7
    jalr t0, 0(a2)
    SBST_PRIV_EXIT
    SBST_SIG a1

    csrw satp, a6
    sfence.vma
    SBST_TRAP_END
    ret

    .balign 8
itlb_pages_snippet:
    addi a1, a1, 1
    jr   t0

    .balign 4
itlb_pages_handler:
    csrr t3, mcause
    li   t4, 12
    bne  t3, t4, itlb_pages_kit
    SBST_SIG t3
    csrw mepc, t0
    mret
    SBST_PRIV_HANDLER itlb_pages_kit
SBST_END
