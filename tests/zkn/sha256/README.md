# zkn/sha256

**Target:** the four RV32 SHA-256 instructions: `sha256sig0`, `sha256sig1`,
`sha256sum0`, and `sha256sum1`. Runs on configurations providing `zknh` (the
task configuration is `crypto`).

## Method

The routine applies five fixed operands to the four SHA-256
instructions with every result contributing to one rotating SBST signature. The code is straight-line: a macro expands the sequence once per operand, so there are no loops or branches. The approach is the same as for SHA-512: it exploits the structure of the operations, which combine shifted or rotated copies of the operands through XOR gates. Since XOR gates propagate any single input error, a few operands with varied mixes of ones and zeros can activate and propagate many stuck-at faults at once.

## Results

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `crypto` | 267 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 42.46 %, alone (`TESTS=zkn/example`, whole program 1250 cycles) |
| `crypto` | 4008 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 96.80 %, all tests (`TESTS=zkn/aes zkn/sha256 zkn/sha512`, whole program 6274 cycles) |
| `crypto` | 363 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 15.26 %, alone (`TESTS=zkn/sha256`, whole program 1335 cycles) |

## What remains, and why

All stuck-at faults in `\zknh.genblk1.ZKNH32 .sha256` are already detected by
the five fixed operands, leaving `0` `ND` faults in this block.

| Submodule (`faults/zkn.sff`) | `ND` prime faults | Stuck-at |
|---|---:|---|---|
| `\zknh.genblk1.ZKNH32 .sha256` (this test) | 0 | — | Fully covered |
| `\zknh.genblk1.ZKNH32 .sha512` | 19 | 19 × SA1 |
| `\zknde.genblk1.ZKN32 ` | 89 | 14 × SA0, 75 × SA1 |
| **Total (`faults/zkn.sff`)** | **108** | **14 SA0, 94 SA1**|

| Submodule (`faults/zkn.sff`) | Untestable prime faults |
|---|---:|---|---|
| `UT` | 122 |
| `UB` | 66 |
| **Total (`faults/zkn.sff`)** | **188**|

## Use of AI tools
AI was used in an ATPG-like role: it selected five fixed operands for SHA-256 by fault simulation on a simplified model of the unit, aiming to cover as many faults as possible with few patterns, and wrote the compact routine. Finding such patterns by hand would have required knowledge of the circuit structure and a lot of time, with a high risk of choosing ineffective patterns or missing useful ones. With these five operands, the cycle count dropped from 4911 to 363. Coverages of SHA-256 module alone and the overall one considering all the tests remain the same. 

