# fmisc/example

**Target:** the rest of the FPU (`\fpu.fpu ` without fdivsqrt, fregfile, fma, postprocess). **Runs on:** configurations that provide `f`; the task is on `f`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: decoder, unpacking, conversions, comparisons, sign injection, classification, hazards, operand multiplexers and pipeline registers.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `f` | 374 | `faults/fmisc.sff`, 13084 prime faults (23865 in all) | 31.07 %, alone (`TESTS=fmisc/example`, whole program 1357 cycles) |

Numbers measured on the reference netlist of `f`; the baselines of the task are in its issue.
