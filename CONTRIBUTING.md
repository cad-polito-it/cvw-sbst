# Contributing to cvw-sbst

Everything in this repository is in English: code, comments, issues, pull requests,
commit messages and reviews. The repository is public, with its whole history:
whatever you write here can be read by anyone, for good.

## Workflow

1. **Get a task.** Every task is an issue, opened by the maintainers from the
   *Task* template: target module, configuration and its reference netlist, fault
   list, example program, baseline numbers and what "done" means. Each task has
   its folder `tests/<task>/` and its fault list `faults/<task>.sff`. The
   maintainers assign the tasks to the groups, on the course page, where each
   group lists the GitHub account of every member. To receive your task, one
   member of the group comments on its issue with the number of the group, for
   example `Group 07`, from one of those accounts; the maintainers then assign
   the issue to you (GitHub lets them assign an issue only to somebody who wrote
   in it). Never write your names here.
2. **Start from the example.** Install the reference netlist of the
   configuration (`make install-gate`), run `tests/<task>/example/` on RTL and gate
   level, and grade it with Z01X: you should get the numbers of the issue. Then
   vary it, and finally design a method of your own.
3. **Fork and branch.** Work in your fork, on a branch named `test/<issue>-<slug>`
   (for example `test/12-regfile-march`). Enable the checks once per clone:
   `git config core.hooksPath scripts/hooks`.
4. **Keep the issue alive.** Write partial results, doubts and questions in the
   issue, as they come: answers stay there for everyone. Report every attempt on
   one line (see "Reporting results"), including those that did not improve the
   coverage, with the reason: a negative result is a result.
5. **Open a pull request** from your branch, as a draft, with `Closes #<issue>`.
   Mark it ready when the checklist of the template is complete.
6. **Review.** The maintainers rebuild and rerun your tests on the reference
   netlist, then comment. Answer on the same branch, with a fix or a reason in the
   thread. Comments are about the code and the numbers only.
7. **Merge.** Only maintainers merge, with a squash: one commit per pull request.

A pull request adds files only inside the test folders of your task
(`tests/<task>/<test>/`). If you need anything else (a fault list, a
configuration, a change to `common/` or to the flow), ask in the issue first: it
will be a separate pull request.

## Adding a test

1. Create `tests/<task>/<test>/`: `<task>` is the folder of your task (lower case
   letters and digits: `regfile`, `mul`, `zkn`); `<test>` is lower case letters,
   digits and `_`. The program calls the test `<task>_<test>`.
2. Write `<test>.S` (start from the example of your task, or from
   `tests/alu/adder/adder.S` for a data-driven loop), its data files if any, and
   `test.mk`:

   ```make
   # Extensions the test needs besides RV32I (make list shows those of each configuration).
   REQUIRES = m
   # Maximum duration declared by the test, in clock cycles (checked by make report).
   MAX_CYCLES = 4000
   ```

   If a script generates the routine or its data (a table of operands, a
   sequence of instructions), the script goes into the same folder, and the
   README says the command that regenerates the files from it.
3. Record its expected signature on every configuration where it runs:
   `make golden CONFIG=<config> TESTS=<task>/<test>`. This writes
   `golden_<config>.inc` from an RTL simulation, then checks it with a second one.
   Never write or edit these files by hand.
   A test that depends on a parameter of the core (the number of PMP entries, a
   divider width) reads it from `cvw_config.h` (`CVW_<PARAMETER>`, included by
   `sbst.inc`) instead of writing the value in the code.
4. Check it: `make gate CONFIG=<config>` (all tests together must pass),
   `make isolation CONFIG=<config>` (each test alone must pass too), and
   `make gate` then `make fault` with `TESTS=<task>/<test>`: Z01X uses the fault
   list of your task and grades your test alone.
5. Write `README.md`. It is the report of the work: nothing else is delivered.
   - **Method:** the idea of the test, what it targets and why, how the routine
     or its data were obtained (with the command that regenerates them, if a
     script did it).
   - **Results:** the table of cycles, coverage and the baselines at the same
     cycles (see "Reporting results").
   - **What remains, and why:** the classes of undetected faults, with a few
     faults followed by hand (not excitable by software, not observable, too
     costly).
   - **Use of AI tools**, if any: which tool and for which steps; how you reached
     the algorithm (prompts, a loop between the tool and the fault simulation,
     something else); what you checked yourselves. AI tools are allowed: what
     counts is that this section is honest and that you can explain every line.

## What a pull request contains

Everything needed to reproduce the result, and nothing else:

- the tests: routines, data files, expected signatures (`make golden`), `test.mk`;
- the README of each test (above);
- the scripts that generate the tests, in the folder of the test, with the
  command that regenerates them. A more general tool, useful to other tasks,
  goes to `scripts/` with a separate pull request, asked for in the issue first.

The maintainers rebuild the tests and rerun the fault simulation themselves,
from the commit of the pull request, with the standard commands (`make gate`,
`make fault`) on the reference netlist. You do not write instructions for that,
and you do not deliver your environment. What cannot be public (raw reports of
the tools, discarded experiments) is not part of the pull request: see the
course page for how to hand it in.

## Rules for test routines

A test is a function called by `main.c` with the RISC-V calling convention. The
same rules make a self-test usable in the field, next to an application.

| Rule | Checked by |
|---|---|
| Return the signature in `a0`, built with `SBST_SIG_INIT` and `SBST_SIG` (rotate and XOR); another compaction must be motivated in the issue | review |
| Leave `sp`, `gp`, `tp`, `ra` and `s0`–`s11` as found (save and restore what you use) | `sbst_call.S`: status `registers not preserved` |
| Restore any CSR you change (`mtvec`, `mstatus`, `mie`, ...); remove any trap handler you install | `sbst_call.S` for `mtvec`, `mie`, `mstatus.MIE/MPRV`: status `CSRs not restored`; review for the others |
| Write only into your own data section (`SBST_DATA`) and the stack | review |
| Do not depend on other tests or on their order: the same signature alone and with the others | `make isolation`; every test starts with `a0`–`a7` and `t0`–`t6` at zero |
| Stay within your declared `MAX_CYCLES` | `make report` |
| Do not trap unless the test installs its own handler (`SBST_TRAP_BEGIN` and `SBST_TRAP_END` in `sbst.inc`, which also restore `mepc`, `mcause`, `mtval`, `mstatus.MPP` and `MPIE`; with `SBST_TRAP_SKIP_HANDLER` or a handler of your own) | `common/trap.S` ends the program and the report names the cause |
| Turn the FPU on only between `SBST_FPU_BEGIN` and `SBST_FPU_END` (`sbst.inc`): the first starts `fcsr` at 0 (round to nearest, no flags), the second restores `mstatus.FS` and `fcsr` as found | review |
| Start and end in machine mode: run code in user or supervisor mode only between `SBST_PRIV_ENTER` and `SBST_PRIV_EXIT` (`sbst.inc`), with the handler of `SBST_PRIV_HANDLER` (or one of your own in front of it) installed by `SBST_TRAP_BEGIN` | `common/sbst_call.S` checks `mstatus.MIE` and `MPRV`; the report names a trap left unhandled |
| Leave the PMP and the MMU as found: `SBST_TRAP_END` puts back `mstatus.MPRV`, `SUM` and `MXR` (clear them after `SBST_TRAP_BEGIN` if your test depends on them); restore yourself the `pmpcfg`/`pmpaddr` and supervisor CSRs you write and `satp`, run `sfence.vma` after the last change of a page table, and never lock a PMP entry (`L` stays until reset) | `make isolation`, review |

## Reporting results

In the issue, one line per attempt:

| Commit | Configuration | Tests | Cycles | Fault list | Coverage | Note |
|---|---|---|---|---|---|---|
| `abc1234` | `base` | `alu/adder`, `alu/shifter` | 660 + 1140 | `faults/alu.sff` | 94.41 % | the model tests: 16 random pairs each |

Cycles come from `make report`; coverage from `make fault` (the `Test Coverage`
line). Both reports print a `Netlist:` line: only numbers measured on the
reference netlist of the configuration count, and they are the only ones you can
compare with the baselines of the issue. Numbers must be reproducible: the
maintainers rerun every pull request from its commit, and numbers that cannot be
reproduced do not count.

## What never goes in

- Netlists, cell libraries (Nangate45 included), simulation traces (`.vcd`,
  `.evcd`, `.wlf`), tool logs, build products: they stay in `build/` and in the
  `run/` and `gate/` folders of CVW, which are not versioned.
- Text copied from the output or the manuals of commercial tools: summarize the
  numbers instead.
- Personal data: names, student numbers, e-mail addresses, grades. Your GitHub
  username is the only identity this repository needs.

`scripts/check.sh` (run by the git hooks, and by the maintainers on every pull
request) rejects the files of the first kind.

## Commits

Messages and pull request titles follow `type(module): summary`, in the imperative
mood: `test(alu): cover the carry chain with walking ones`. Types: `test` (a test),
`fix`, `docs`, `flow` (Makefile, scripts, `common/`), `config`.

## Configurations

The official configurations are those in `configs/`, each with its reference
netlist. A configuration never changes: every choice of parameters is a
configuration with its own name. A group that needs another one (for instance
fewer PMP entries, or a larger branch predictor) asks in its issue and explains
why. If the maintainers agree, the derivative is added to CVW and the
configuration to `configs/` with their own pull requests, checked with the whole
flow; the maintainers publish its reference netlist, and from then on it is
official for everyone.

## License of contributions

The suite is distributed under the [Apache License 2.0](LICENSE). By opening a
pull request you agree that your contribution is licensed under the same terms
(Apache 2.0, section 5).
