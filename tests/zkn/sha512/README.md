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

| Run | Configuration | Tests | Cycles | Fault list | Coverage (prime faults) | Note |
|---|---|---|---|---|---|---|
| Example baseline | `crypto` | `zkn/example` | 267 | `faults/zkn.sff` | 42.46 % | whole program 1250 cycles |

## What remains, and why

| Submodule (`faults/zkn.sff`) | Untestable prime faults |
|---|---:|---|---|
| `UT` | 122 |
| `UB` | 66 |
| **Total (`faults/zkn.sff`)** | **188**|

## Use of AI tools

AI assistance was used for:
- initially selecting compact operand pairs using a simplified model of the
  unit to reduce cycles;
- diagnosing the 19 `ND` faults in `sha512_32` from `cvw_coverage.sff`, the CVW
  RTL (`src/ieu/sha/sha512_32.sv`), and the reference netlist
  (`wallypipelinedcore.sv`);
- proposing and verifying the five alternating-bit pairs with a Python
  gate-level fault simulator over `zknh32` (`0/5376` `ND` pin faults with
  `SBST_SIG` compaction).