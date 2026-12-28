# regfile/twopass

- **Target:** the integer register file (`ieu.dp.regf`).
- **Runs on:** every configuration; graded on `base`.

## Method

>The first version of `regfile/twopass_pair`, kept for comparison. The values and the two passes are the same, but registers are read one at a time: each one updates the signature twice, first from port 1 and then from port 2, with `signature = rotate_left(signature, 1) XOR register`.

>The value must change when rotated. With all ones, the errors of the two consecutive reads of a register that is never written would cancel.

## Results

| Version | Cycles | Coverage (prime) | Coverage (total) |
|---|---|---|---|
| `regfile/example` | 119 | 51.44 % | 55.44 % |
| 12 registers | 681 | 73.72 % | 76.55 % |
| 27 registers | 1617 | 90.04 % | 91.96 % |
| all 31 registers | 1845 | 95.06 % | 96.20 % |

>Measured on the reference netlist of `base` with `faults/regfile.sff` and Z01X W-2024.09-SP2. `regfile/twopass_pair` reaches 95.18 % in 1287 cycles. The baselines and the note on the signatures of `c` and `cnt` are in its README.

## What remains, and why

> 220 prime faults are not detected and 1087 are possibly detected. The classes are explained in the README of `regfile/twopass_pair`.

## Use of AI tools

>As described in the README of `regfile/twopass_pair`.