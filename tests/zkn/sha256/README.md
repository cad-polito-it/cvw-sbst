# zkn/sha256

**Target:** the four RV32 SHA-256 instructions in
`\bitmanipalu.balu .\zknh.genblk1.ZKNH32 .sha256`: `sha256sig0`, `sha256sig1`,
`sha256sum0`, and `sha256sum1`. **Runs on:** configurations providing `zknh`;
the task configuration is `crypto` (`syn_polito_rv32ik`, reference netlist
`cvw-sbst-crypto-2026-27`).

## Method

The routine is straight-line code (no loops, branches, or memory tables) that
applies five fixed operands (`0xf0f0f0f0`, `0x0f0f0f0f`, `0xd739543b`,
`0x431162a4`, `0xf9495568`) to all four RV32 SHA-256 instructions, compacting
every result into `a0` with `SBST_SIG`. Because each SHA-256 operation XORs
shifted and rotated copies of the operand, single-bit errors propagate directly
to the output, so five varied patterns suffice to activate and observe every
stuck-at fault in the block.

## Results

All coverage numbers are Z01X Test Coverage on prime stuck-at faults of
`faults/zkn.sff` (9061 prime faults, 17736 total) on reference netlist
`cvw-sbst-crypto-2026-27`.

| Configuration | Cycles | Fault list | Test Coverage |
|---|---|---|---|
| `crypto` | 267 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 42.46 %, alone (`TESTS=zkn/example`, whole program 1250 cycles) |
| `crypto` | 4182 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 85.67 %, random baseline `B_rand(10)` at ~same cycles (whole program 5154 cycles) |
| `crypto` | 4139 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 99.99 %, all tests (`TESTS=zkn/aes zkn/sha256 zkn/sha512`, whole program 6405 cycles) |
| `crypto` | 363 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 15.57 %, alone (`TESTS=zkn/sha256`, whole program 1335 cycles) |

Recovery over the same-cycle random baseline (`B = 85.67 %`, 4182 cycles): `(99.99 - 85.67) / (100 - 85.67) = 99.93 %` (with 43 fewer test cycles).


## What remains, and why

No `ND` or untestable faults remain under `\zknh.genblk1.ZKNH32 .sha256`

| Status (`\zknh.genblk1.ZKNH32 .sha256`) | Prime faults |
|---|---:|
| `UT` | 0 |
| `UB` | 0 |
| `ND` | 0 |
| **Total** | **0** |

## Use of AI tools
Copilot AI, integrated into VSCode and using Fusion, was employed to build an initial version of the program. This version complied with the brute-force approach and was designed with the aim of exercising all byte patterns in the SHA-256 instructions, relying on a loop to achieve this goal.

Subsequently, Claude (Sonnet 5.6) was used to improve the test patterns on a manually modified version of the program. Through fault simulation on its own simplified version of the model, Claude was able to identify five fixed operands, which allow the same coverage to be retained while greatly reducing the number of cycles.
  
Antigravity AI was used to verify with a Python gate-level fault simulator over `zknh32` that the five operands leave zero `ND` pin faults in `sha256` and `resultmux` alongside the updated `zkn/sha512` vectors.

All commands and tooling (`make rtl`, `make isolation`, `make gate`, and
`make fault` on `cvw-sbst-crypto-2026-27`) were run and verified by hand on the
remote simulation server.

Furthermore, ChatGPT (GPT-6) was used to improve the readability of the README, starting from a hand-written version.