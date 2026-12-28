# regfile/twopass_pair

-  **Target:** the integer register file (`ieu.dp.regf`). 
-  **Runs on:** every configuration; graded on `base`.

## Method

>The test writes a known value into every register from x1 to x31, reads them all back, then repeats with the complemented values, so every bit is read as 0 and as 1.

>All the registers of a group are written before the first read, so the values come from the register file and not from the forwarding paths.

> The values are `0x5a5` and its complement. Registers whose index has an even numbe of ones get `0x5a5`, the others get the complement. If one bit of the address is wrong, the register accessed instead holds the opposite value.

>Registers are read in pairs, one on each port. The pairs form a chain (t0-t1, t1-t2, ..., s11-t0), so each register is read once per port. `twopass` reads one register at a time and needs more instructions for the same reads.

>After each pair the signature is computed as `signature = rotate_left(signature, 1) XOR (ra1 + rb1)`. The rotation keeps two errors on the same bit in consecutive reads from cancelling. It works because `0x5a5` changes when rotated. The two registers are added instead of XORed because with these values the XOR of a pair is always all zeros or all ones, and the final signature would be 0, which is also its initial value. The signature is compared with the expected one only at the end.

> The temporary and argument registers are free to use. The callee-saved ones, `ra`,`gp` and `tp` are saved on the stack and restored. `sp`, `a0`, `t5` and `t6` are needed by the test itself, so they are tested last, with `sp` and the signature moved to registers already tested.

## Results

| Test | Cycles | Coverage (prime) | Coverage (total) |
|---|---|---|---|
| `regfile/example` | 119 | 51.44 % | 55.44 % |
| random, from the issue | 6034 | 79.60 % | - |
| `regfile/twopass` | 1845 | 95.06 % | 96.20 % |
| **`regfile/twopass_pair`** | **1287** | **95.18 %** | **96.28 %** |

> Measured on the reference netlist of `base` with `faults/regfile.sff` (15444 prime faults, 22996 in all) and Z01X W-2024.09-SP2. The random baseline was measured by the maintainers with T-2022.06-SP2, which gives 52.60 % for the example.

> The signatures of `c` and `cnt` were recorded with `make golden` and `MARCH=rv32ic_zicsr` / `MARCH=rv32i_zicsr`, because our assembler does not know `zcb` and `zicntr`. The test does not use them.

>The test recovers 76 % of what the random baseline leaves: (95.18 - 79.60) / (100 - 79.60). The baseline uses 6034 cycles, ours 1287.

## What remains, and why

> 201 prime faults are not detected (ND) and 1087 are possibly detected (PD).The ND faults were grouped by looking at the netlist, so the first two counts are approximate.

| ND faults | Where | Why |
|---|---|---|
| about 75 | logic that forces x0 to 0 | redundant: no row is selected for x0, so it already reads 0 |
| about 71 | reset stuck inactive | visible only during reset, which a program cannot start |
| 31 | clock-gate latch always open | the enable is already stable, so nothing changes |
| 19 | bit latch always open | the bit happens to hold the right value when it is read |
| 5 | write decoder, one clock gate | the test does not create the condition they need |

>Only the last 24 could be detected by software. They are worth about 0.15 points of the coverage, so we did not spend cycles on them.
>992 of the PD faults are bit latches that never open. The bit is never written and stays X in simulation, and Z01X counts these faults as half. On a real chip the bit would have a fixed value, and one of the two passes should read it wrong. This is our reasoning, not a measurement.


>Three faults were followed by hand, forcing the net in the gate-level simulation:

| Net | Stuck at | Result |
|---|---|---|
| `n88` (forces port 1 bits to 0 for x0) | 0 | not detected: x0 still reads 0 |
| `n1813` (inverted reset) | 1 | not detected: it is already 1 while the program runs |
| `n88` | 1 | detected: wrong stores, then a misaligned store trap | 

## Use of AI tools

Claude Code was used as a tutor and reviewer.

- **Method:** we started from the example and extended it to more registers. The AI
  proposed the two passes, the choice of the values, the reading in pairs and the signature macros. We wrote the assembly from its outlines, and it reviewed it.
- **Mistakes found on the way:** it first suggested 0 and -1 as values, and later the XOR of the pair. Both gave a signature of 0 and were replaced.
- **Analysis:** it wrote a small fault simulator to compare versions before the real runs, grouped the undetected faults and drafted "What remains". The coverage
  numbers here come only from Z01X.
- **Scripts and text:** it wrote the scripts that run the flow on our machine (not part of this repository) and corrected this README.

>We ran every simulation and fault simulation ourselves, checked the signatures, and predicted the result of the three faults above before injecting them.