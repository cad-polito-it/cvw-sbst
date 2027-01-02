# zkn/sha512

**Target:** the six RV32 SHA-512 instructions in
`\bitmanipalu.balu .\zknh.genblk1.ZKNH32 .sha512`: `sha512sig0h`,
`sha512sig0l`, `sha512sig1h`, `sha512sig1l`, `sha512sum0r`, and `sha512sum1r`.
**Runs on:** configurations providing `zknh`; the task configuration is
`crypto` (`syn_polito_rv32ik`, reference netlist `cvw-sbst-crypto-2026-27`).

## Method

The routine is straight-line code (no loops, branches, or memory tables) that
applies five fixed `(rs1, rs2)` operand pairs to all six RV32 SHA-512
instructions and compacts every result into `a0` with `SBST_SIG`.

The previous five operand pairs used nibble-uniform `B` words (`0x0000ffff`,
`0xffff0000`, `0xf0f0f0f0`, `0x00ff00ff`, `0xffffffff`), leaving 19 `ND`
stuck-at-1 faults in `sha512_32`:
- 11 faults in the `AOI22` mux gates `U75..U85` selecting between `B[k+1]` and
  `B[k]` for `sig0l`/`sig1l`, which need both `(1, 0)` and `(0, 1)` on every
  adjacent bit pair in `B[6:0]`;
- 8 op-select mux faults (`U116`, `U119`, `U122`, `U127`, `U213`, `U218`,
  `U337`, `U341`) gated with `A[27:24]` and `A[3:2]`.

Replacing them with five structured alternating-bit pairs preserves the vector
count while exercising every required bit transition:
- `(0x55555555, 0xaaaaaaaa)`
- `(0xaaaaaaaa, 0x55555555)`
- `(0x33333333, 0xcccccccc)`
- `(0x0f0f0f0f, 0xf0f0f0f0)`
- `(0x00ff00ff, 0xff00ff01)` (the trailing `1` in `rs2` supplies
  `B[0] = 1, A[31] = 0` for `U72.B2`).

## Results

All coverage numbers are Z01X Test Coverage on prime stuck-at faults of
`faults/zkn.sff` (9061 prime faults, 17736 total) on reference netlist
`cvw-sbst-crypto-2026-27`.

| Configuration | Cycles | Fault list | Test Coverage |
|---|---|---|---|
| `crypto` | 267 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 42.46 %, alone (`TESTS=zkn/example`, whole program 1250 cycles) |
| `crypto` | 4182 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 85.67 %, random baseline `B_rand(10)` at ~same cycles (whole program 5154 cycles) |
| `crypto` | 4139 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 99.99 %, all tests (`TESTS=zkn/aes zkn/sha256 zkn/sha512`, whole program 6405 cycles) |
| `crypto` | 543 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 17.89 %, alone (`TESTS=zkn/sha512`, whole program 1515 cycles) |

Recovery over the same-cycle random baseline (`B = 85.67 %`, 4182 cycles): `(99.99 - 85.67) / (100 - 85.67) = 99.93 %` (with 43 fewer test cycles).

## What remains, and why

No `ND` or untestable faults remain under `\zknh.genblk1.ZKNH32 .sha512`

| Status (`\zknh.genblk1.ZKNH32 .sha512`) | Prime faults |
|---|---:|
| `UT` | 0 |
| `UB` | 0 |
| `ND` | 0 |
| **Total** | **0** |

## Use of AI tools
Usage of AI tools for SHA-512 is very similar to SHA-256:
Copilot AI, integrated into VSCode and using Fusion, was employed to build an initial version of the program. This version complied with the brute-force approach and was designed with the aim of exercising all byte patterns in the SHA-512 instructions, relying on a loop to achieve this goal.

Subsequently, Claude (Sonnet 5.6) was used to improve the test patterns on a manually modified version of the program. Through fault simulation on its own simplified version of the model, Claude was able to identify specific input pairs, which allow the same coverage to be retained while greatly reducing the number of cycles.
  
Antigravity AI was used for diagnosing the 19 `ND` faults in `sha512_32` from  `cvw_coverage.sff`, the CVW RTL (`src/ieu/sha/sha512_32.sv`), and the reference netlist (`wallypipelinedcore.sv`), and for proposing and verifying the five alternating-bit pairs with a Python gate-level fault simulator over `zknh32` (`0/5376` `ND` pin faults with `SBST_SIG` compaction).

All commands and tooling (`make rtl`, `make isolation`, `make gate`, and
`make fault` on `cvw-sbst-crypto-2026-27`) were run and verified by hand on the
remote simulation server.

Furthermore, ChatGPT (GPT-6) was used to improve the readability of the README, starting from a hand-written version.