# fpost/example

**Target:** the floating-point post-processing (`\fpu.fpu .postprocess`). **Runs on:** configurations that provide `f`; the task is on `f`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: normalization, rounding in the five modes, special results and exception flags of every floating-point unit.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `f` | 441 | `faults/fpost.sff`, 9190 prime faults (17083 in all) | 18.45 %, alone (`TESTS=fpost/example`, whole program 1424 cycles) |

Numbers measured on the reference netlist of `f`; the baselines of the task are in its issue.
