# fregfile/example

**Target:** the floating-point register file (`\fpu.fpu .fregfile`). **Runs on:** configurations that provide `f`; the task is on `f`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: 32 registers of 32 bits, one write port and three read ports (fmadd reads three).
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `f` | 187 | `faults/fregfile.sff`, 26336 prime faults (39348 in all) | 4.06 %, alone (`TESTS=fregfile/example`, whole program 1170 cycles) |

Numbers measured on the reference netlist of `f`; the baselines of the task are in its issue.
