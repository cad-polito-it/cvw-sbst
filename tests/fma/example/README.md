# fma/example

**Target:** the fused multiply-add unit (`\fpu.fpu .fma`). **Runs on:** configurations that provide `f`; the task is on `f`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: fmadd, fmsub, fnmadd, fnmsub, and fadd, fsub, fmul with one operand fixed; multiplier, alignment, adder, leading-zero anticipation.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `f` | 277 | `faults/fma.sff`, 19366 prime faults (33112 in all) | 18.32 %, alone (`TESTS=fma/example`, whole program 1260 cycles) |

Numbers measured on the reference netlist of `f`; the baselines of the task are in its issue.
