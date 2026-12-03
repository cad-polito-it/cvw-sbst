# Grading

The same rules hold for every group and are known from the start. There is no
single coverage threshold and no ranking on absolute coverage: modules differ too
much in size and difficulty (from about a thousand to almost fifty thousand
faults). A test is judged by how much it improves on a baseline measured on the
same netlist, for the same module.

## Baselines

Before a task starts, its issue publishes these numbers, measured by the
maintainers on the netlist of the task's configuration:

| Number | What it is | What it is for |
|---|---|---|
| N | faults of the module (prime and total) | how large the task is |
| B_example | coverage and cycles of the example of the task (`tests/<task>/example/`) | what using every function once gives |
| B_rand(16) | coverage and cycles of the data-driven loop of the lab over the instructions of the example, with 16 random operand pairs | what random operands give |

Coverage is the Test Coverage of Z01X on the prime stuck-at faults of the fault
list of the task, with the test alone (`TESTS=`), observing the outputs of the
core on the bus at every cycle (`zoix/strobe.sv` of the CVW flow).

## What a group shows

1. **Coverage against cycles** for its test, next to the random baseline **at the
   same number of cycles** (where random operands add nothing, as for fetch,
   control and the decompressor, next to the example).
2. **How much of what the baseline leaves the test recovers**:
   (FC − B) / (100 − B), with FC the coverage of the test and B the baseline. It
   does not depend on the size of the module and does not reward starting from zero.
3. **What remains, and why**: classes of undetected faults, with a few faults
   followed by hand (not excitable by software, not observable, too costly).
4. **That the numbers are reproducible**: the maintainers rerun them with the same
   scripts, from the commit of the pull request.

## Delivery

What is graded is a pull request ready for review (CONTRIBUTING.md, "What a pull
request contains"); the README of each test is the report, and there is no other
document. On the course page each group hands in, once, the link of the pull
request and the commit to grade, and optionally a zip with what cannot be public
(raw reports, discarded experiments). The maintainers rerun the fault simulation
from that commit, with the standard commands, on the reference netlist.

After the delivery, each group discusses its work in an oral discussion with the
teachers: the group explains its routines, its method and its numbers.

Dates of the 2026-27 edition: groups on the course page, with the GitHub
account of every member, by Monday 7 December 2026; tasks published as issues
in the week of 7 December and assigned at the lab of Friday 11 December, then
taken with a comment on the issue (CONTRIBUTING.md, "Get a task"); delivery by
Sunday 17 January 2027; the date of the oral discussion is announced on the
course page.

## Weights

| Item | What is looked at | Weight |
|---|---|---|
| Correctness and reproducibility | builds, passes on RTL and gate level, follows the rules for routines, numbers reproduced | prerequisite: without it nothing else is evaluated |
| Gain over the baseline | points 1 and 2 | 35 % |
| Efficiency | cycles and memory per point of coverage | 15 % |
| Analysis | point 3 | 30 % |
| Work in the repository | issue kept up to date, readable pull request, README of the test (with the use of AI tools, if any) | 20 % |

Tasks of different difficulty are balanced by their breadth, written in the issue:
for a small module, two blocks or also the transition faults.

Grades and individual feedback are never written in this repository.
