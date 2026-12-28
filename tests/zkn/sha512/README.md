# zkn/sha512

**Target:** the six RV32 SHA-512 instructions: high and low result halves of
`sha512sig0` and `sha512sig1`, plus `sha512sum0r` and `sha512sum1r`. Runs on
configurations providing `zknh` (the task configuration is `crypto`).

## Method

The routine applies five fixed operand pairs to all six instructions, with each result contributing to one rotating SBST signature. 
The code is straight-line: macros expand the sequence once per pair, avoiding loops, branches and memory tables. The aim was to exploit the XOR and shift structure of the operations to minimize cycles while keeping comparable fault coverage, based on the idea that dense bit patterns can activate many faults at once.

## Results

| Configuration | Cycles | Fault list | Coverage (prime faults) |
|---|---|---|---|
| `crypto` | 267 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 42.46 %, alone (`TESTS=zkn/example`, whole program 1250 cycles) |
| `crypto` | 4008 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 96.80 %, all tests (`TESTS=zkn/aes zkn/sha256 zkn/sha512`, whole program 6274 cycles) |
| `crypto` | 531 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 17.32%, alone (`TESTS=zkn/sha512`, whole program 1503 cycles) |

## What remains, and why

Multiple stuck-at faults in `\zknh.genblk1.ZKNH32 .sha512` are still marked as `ND`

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
AI was used in an ATPG-like role: it selected five fixed operand pairs by fault simulation on a simplified model of the unit, aiming to cover as many faults as possible with few patterns. Finding such patterns by hand would have required knowledge of the circuit structure and a lot of time, with a high risk of choosing ineffective patterns or missing useful ones. With these five pairs, the cycle count dropped from 14000 to 1500. Coverage of the SHA-512 module alone decreased very slightly, while the overall coverage across all tests increased, although by a small amount.
 
