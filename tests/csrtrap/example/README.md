# csrtrap/example

**Target:** the machine CSRs and trap logic (`\priv.priv ` without `csr.counters`). **Runs on:** every configuration; the task is on `base`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: the machine CSRs (mstatus, mtvec, mepc, mcause, mtval, mscratch...), the CSR instructions, the trap logic that enters the handler and mret that leaves it, the privileged decoder and the privilege mode.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `base` | 812 | `faults/csrtrap.sff`, 8374 prime faults (15496 in all) | 42.05 %, alone (`TESTS=csrtrap/example`, whole program 1795 cycles) |

Numbers measured on the reference netlist of `base`; the baselines of the task are in its issue.
