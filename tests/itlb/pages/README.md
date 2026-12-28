# itlb/pages

**Target:** the instruction TLB of Sv32 (`ifu.\immu.immu .\tlb.tlb `). **Runs on:** configurations with Sv32 and supervisor mode (`REQUIRES = s sv32`); the task is on `sv`.

## Method

The example uses 9 pages and goes through them once, in order. This test starts from the example and uses many more pages, so the TLB must miss, walk the page table and replace entries many times.

- 12 values of VPN1 and 14 values of VPN0 give 168 virtual pages. All of them map to the same physical page, where a small snippet adds 1 to a counter and jumps back.
- VPN1 takes the walking ones from 0x001 to 0x100, plus 0x155, 0x2aa and 0x3ff (0x200 is left out: it is the megapage of the program). VPN0 takes 0x000, the walking ones from 0x001 to 0x200, plus 0x155, 0x2aa and 0x3ff. So every VPN bit takes both 0 and 1 values.
- After each new page (a miss), the test jumps back to the first page with the same VPN1 (usually a hit). This changes the state of the replacement logic many times.
- Then it keeps the checks of the example: fetches that give an instruction page fault (no X, a U page from supervisor mode, A = 0, an invalid entry), and one more case: W = 1 with R = 0 (reserved encoding). The test has its own handler: it adds mcause to the signature and returns to the caller.
- Then it flushes one page with `sfence.vma` and fetches from it again, and it fetches from user mode (a U page runs, a page without U faults).
- The signature holds only the counter and mcause, never an address. A wrong translation also shows on the bus as a fetch from a wrong physical address.

For the other points of the curve, the VPN1 list was cut to its first 1, 2, 4 or 8 entries.

## Results

Reference netlist `cvw-sbst-sv-2026-27`, fault list `faults/itlb.sff` (9964 prime faults), test alone (`TESTS=itlb/pages`). Coverage is the Test Coverage on the prime faults. Both versions pass on RTL and gate level, alone and with all the tests (`make isolation`).

| Version | VPN1 rows | Pages | Cycles | Coverage | (FC − B) / (100 − B) |
|---|---|---|---|---|---|
| 1: pages only (`a05e261`) | 1 | 14 | 1853 | 41.30 % | −3.4 % |
| 1 | 2 | 28 | 2845 | 44.76 % | 2.7 % |
| 1 | 4 | 56 | 4829 | 47.47 % | 7.5 % |
| 1 | 8 | 112 | 8797 | 50.70 % | 13.2 % |
| 1 | 12 | 168 | 12765 | 52.07 % | 15.6 % |
| 2: pages + faults + user mode (`fb9ce10`) | 1 | 14 | 2652 | 47.14 % | 6.9 % |
| 2 (this version) | 12 | 168 | 13564 | 53.97 % | 18.9 % |

Baseline: the example, 1318 cycles, 43.21 % (B). There is no random baseline for this task, so the test is compared with the example.

- More pages give more coverage, but the gain per cycle gets smaller: from 8 to 12 rows version 1 costs about 4000 cycles for 1.4 points.
- Version 1 with 1 row is below the example, because it has no page faults and no user mode.
- Version 2 adds the checks of the example. It costs about 800 cycles and gives about 2 points with 12 rows, and about 6 points with 1 row. Now even 1 row is above the example.
