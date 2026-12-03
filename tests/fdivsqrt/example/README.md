# fdivsqrt/example

**Target:** the floating-point divider and square root (`\fpu.fpu .fdivsqrt`). **Runs on:** configurations that provide `f`; the task is on `f`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: fdiv.s and fsqrt.s, computed iteratively several bits per cycle.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `f` | 205 | `faults/fdivsqrt.sff`, 24814 prime faults (47469 in all) | 31.39 %, alone (`TESTS=fdivsqrt/example`, whole program 1188 cycles) |

Numbers measured on the reference netlist of `f`; the baselines of the task are in its issue.
