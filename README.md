# cvw-sbst

Software-based self-test (SBST) programs for [CORE-V Wally](https://github.com/openhwgroup/cvw)
(CVW), a RISC-V core, with the flow to grade them by fault simulation.

Each test is a short assembly routine that exercises one module of the core (the
ALU, the multiplier, the CSRs...) and compacts what it computes into a 32-bit
signature. A small scheduler, `main.c`, runs every test, saves each signature and
compares it with the expected one. A fault in the module that changes a signature,
or what the core puts on its bus, is detected. Fault coverage is measured with
Z01X on the synthesized netlist of the core.

The suite is developed in the *Testing and Fault Tolerance* course at Politecnico
di Torino: work is organized as tasks, one issue each (a module of the core, on
one configuration), and arrives as pull requests. See [`CONTRIBUTING.md`](CONTRIBUTING.md) for how to work on a task and
[`GRADING.md`](GRADING.md) for how contributions are evaluated.

> **Draft.** The structure of this repository is still being defined.

## Requirements

- The CVW fork [`cad-polito-it/cvw`](https://github.com/cad-polito-it/cvw), branch
  `tft_sbst`: synthesis, simulation and fault simulation of the course
  configurations (see its `README_tft_lab.md`).
- Questa, Design Compiler and Z01X on `PATH`; a RISC-V GCC with the `rv32` multilib
  (the CVW flow finds the course toolchain); Python 3.6 or later; GNU make.
- The **reference netlist** of the configuration you work on: a zip per
  configuration, from the course page (not in this repository). It holds the
  synthesized core and its cell models.
- Only to synthesize the core yourself: the Nangate45 Open Cell Library, which is
  not redistributed (`NangateOpenCellLibrary_typical.db` and
  `NangateOpenCellLibrary.v` in `lib/` of CVW).

## Why a reference netlist

Two versions of Design Compiler map the same RTL to different netlists, with a
different number of faults. Fault counts, baselines and your results are
comparable only on the same netlist: the maintainers synthesize each
configuration once and everybody installs that netlist. Synthesize locally
(`make synth`) only if your task changes the core; the report then says that
the run did not use the reference netlist.

## First steps

The suite lives inside a CVW checkout, which it finds as its parent folder
(override with `CVW=<path>`).

```bash
git clone --branch tft_sbst https://github.com/cad-polito-it/cvw.git
cd cvw
git clone https://github.com/cad-polito-it/cvw-sbst.git
cd cvw-sbst
git config core.hooksPath scripts/hooks     # checks every commit (CONTRIBUTING.md)
```

Then, for the base configuration (the core of the lab: RV32I + Zicsr) and the
register file task:

```bash
make install-gate CONFIG=base REF=<zip of the base netlist>   # once: gate/syn_polito_rv32e/
make list CONFIG=base     # which tests exist and which run on this configuration
make rtl CONFIG=base      # build the program and simulate it on the RTL
make gate CONFIG=base     # the same on the netlist; also records the trace for Z01X
make gate CONFIG=base TESTS=regfile/example   # the example of the task alone...
make fault CONFIG=base TESTS=regfile/example  # ...graded by Z01X on faults/regfile.sff
```

`make rtl` and `make gate` end with a report of every test:

```console
Configuration base (syn_polito_rv32e), gate run: .../run/syn_polito_rv32e/questa/gate/<time>
Netlist: reference netlist cvw-sbst-base-2026-27
test                         signature   expected     cycles     max  result
alu/adder                    0x64a24347  0x64a24347      660     800  ok
alu/shifter                  0x854330cc  0x854330cc     1140    1400  ok
...
Whole program: CVW PASS cycles=.... Cycles of a test: between its start and end marks (sbst_call.S).
```

Grade a task always with its own tests (`TESTS=`) and its own fault list: the
whole program on a large module takes far longer in Z01X. Other configurations
work the same way (`CONFIG=m`, with its own reference netlist).

## Configurations and tasks

| `CONFIG` | Core | Name in CVW | Tasks (`tests/<task>/`, `faults/<task>.sff`) |
|---|---|---|---|
| `base` | RV32I + Zicsr, user mode, no caches, no PMP | `syn_polito_rv32e` | `regfile`, `control`, `fetch`, `loadstore`, `csrtrap` |
| `m` | `base` + M (multiply and divide) | `syn_polito_rv32im` | `mul`, `div` |
| `c` | `base` + Zca, Zcb (compressed instructions) | `syn_polito_rv32ic` | `compressed` |
| `b` | `base` + Zba, Zbb, Zbc, Zbs (bit manipulation) | `syn_polito_rv32ib` | `zbbzbc`, `zbazbs` |
| `crypto` | `base` + Zknd, Zkne, Zknh (scalar cryptography) | `syn_polito_rv32ik` | `zkn` |
| `f` | `base` + F (single-precision floating point) | `syn_polito_rv32if` | `fdivsqrt`, `fregfile`, `fma`, `fpost`, `fmisc` |
| `cnt` | `base` + Zicntr, Zihpm (counters) | `syn_polito_rv32icnt` | `counters` |

The `alu/` tests are the model tests of the lab (adder and shifter); they run on
every configuration.

Each configuration is a file `configs/<config>.mk` with one line: the name of the
derivative in CVW's `config/derivlist_polito.txt`. Everything else comes from
that derivative, through the CVW flow, into `build/<config>/config/`:

- `cvw_config.mk`: the `-march` and `-mabi` of the compiler, and the extensions
  the configuration provides (`make list` prints them);
- `cvw_config.h`: every integer parameter of the core as `CVW_<NAME>` (for example
  `CVW_PMP_ENTRIES`, `CVW_M_SUPPORTED`), included in every test by `sbst.inc`, so
  that a test can adapt to the core with `#if`.

A test declares the extensions it `REQUIRES` in its `test.mk`; the Makefile
builds, for a configuration, only the tests whose requirements it provides. A
configuration never changes once released: another choice of parameters is a new
configuration, with its own name and its own reference netlist.

## Layout

```text
cvw-sbst/
├── main.c                     scheduler: runs the tests, saves and checks the signatures
├── common/                    startup, trap handler, linker script, macros (sbst.inc)
├── configs/<config>.mk        one file per configuration: its name in CVW
├── faults/<task>.sff          fault list of each task (Z01X)
├── tests/<task>/<test>/
│   ├── <test>.S               the routine
│   ├── test.mk                REQUIRES and MAX_CYCLES
│   ├── golden_<config>.inc    expected signature, written by `make golden`
│   └── README.md              idea of the test and its results
├── docs/                      help: debugging, coverage, method, reading
└── scripts/                   sbst.py (reports, expected signatures), check.sh and git hooks
```

Every task has an `example`: each function of the module used once, with fixed
operands and no loop. It shows how a routine reaches the module; it is not a
test, and its coverage is one of the baselines of the task.

Results stay in the CVW checkout, in `run/<CVW name>/` (simulations, Z01X runs,
syntheses), and in `build/<config>/` of the suite (program, `results_rtl.json`,
`results_gate.json`). Neither is versioned.

## How a test is written

```asm
#include "sbst.inc"
#include "vectors.inc"          /* the operands, in SBST_RODATA */

SBST_BEGIN                      /* registers the test: no list to edit */
    la   t0, add_vectors
    la   t1, add_vectors_end
    SBST_SIG_INIT               /* signature in a0 */
1:  beq  t0, t1, 2f
    lw   a1, 0(t0)
    lw   a2, 4(t0)
    add  a3, a1, a2
    SBST_SIG a3                 /* a0 = rotate_left(a0, 1) XOR a3 */
    addi t0, t0, 8
    j    1b
2:  ret
SBST_END
```

The rules a routine must follow (registers, CSRs, memory, duration) and how to add
a test are in [`CONTRIBUTING.md`](CONTRIBUTING.md).

## Help

- [`docs/debugging.md`](docs/debugging.md): when a test does not pass, the checks in order;
- [`docs/coverage.md`](docs/coverage.md): reading the coverage, following a fault by hand, faults no program can detect;
- [`docs/method.md`](docs/method.md): working in steps, ideas and optional tools;
- [`docs/reading.md`](docs/reading.md): papers on software-based self-test.

## License

[Apache License 2.0](LICENSE). Contributions are accepted under the same license.
