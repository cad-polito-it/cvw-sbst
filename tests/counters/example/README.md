# counters/example

**Target:** the counters (`\priv.priv .csr.counters`). **Runs on:** configurations that provide `zicntr` and `zihpm`; the task is on `cnt`.

The example of the task, not a test: every function of the module used once, with
fixed operands and no loop. It shows how a routine reaches the module: mcycle, minstret and four hardware performance counters (branches, jumps, returns, wrong predictions) with their event selection and inhibition.
Start from here, run it, grade it, then vary it.

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `cnt` | 738 | `faults/counters.sff`, 15536 prime faults (28926 in all) | 32.81 %, alone (`TESTS=counters/example`, whole program 1721 cycles) |

Numbers measured on the reference netlist of `cnt`; the baselines of the task are in its issue.
