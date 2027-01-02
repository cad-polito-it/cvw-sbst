# zkn/aes

**Target:** the four RV32 AES instructions in `\bitmanipalu.balu .\zknde.genblk1.ZKN32 `:
`aes32esi`, `aes32esmi`, `aes32dsi`, and `aes32dsmi` (forward/inverse S-box,
with/without MixColumns). **Runs on:** configurations providing `zknd` and
`zkne`; the task configuration is `crypto` (`syn_polito_rv32ik`, reference
netlist `cvw-sbst-crypto-2026-27`).

## Method

The routine exercises all 256 byte values with dynamic pattern generation (no
memory table) and targets the remaining gate-level `ND` faults discovered in
the synthesized `ZKN32` block while keeping cycle overhead small:

1. **Two 32-iteration dynamic loops (`aes32esmi` and `aes32dsmi`).** The word
   `a2` starts at `0x03020100` and increments by `0x04040404` per iteration,
   covering bytes `0x00..0x7f` in the first half (stopping at `0x83828180`) and
   `0x80..0xff` in the second half (stopping at `0x04030200`). Each iteration
   executes all four byte selectors (`bs = 0..3`) for both `aes32esmi` and
   `aes32dsmi`, folding `a3` once per iteration with `SBST_SIG`. Starting each
   group from `zero` (`ROUND_START`) avoids stale-accumulator aliasing across
   iterations.
2. **Standalone `aes32esmi` (`bs = 0`) between the two halves.** Because the
   `ROUND` sequence XORs all four rotations of `aes32esmi` into `a3` before
   calling `SBST_SIG`, three `aes32e.mb` stuck-at-0 faults (`U5.B`, `U21.ZN`,
   `U22.ZN`) flipped an even number of matching bit positions per byte and
   cancelled out. Executing one standalone `aes32esmi a3, zero, a2, 0` followed
   immediately by `SBST_SIG a3` breaks that 4-way cancellation and shifts the
   second half (`0x80..0xff`) by 33 `SBST_SIG` rotations relative to the first
   (`0x00..0x7f`), eliminating 32-step signature aliasing for S-box gates that
   are independent of `a[7]`.
3. **Minimal `FINAL` patterns for `aes32esi` and `aes32dsi` `rmux`.** Previously,
   `FINAL` tested only `SboxOut = 0x00` and `0xff`, leaving 13 `ND` faults in
   `aes32e.rmux` and 21 `ND` faults in `aes32d.rmux`. Two packed words supply
   minimal S-box / InvS-box output sets across the four lanes:
   - `aes32esi` with `0x0047eda3` (`SboxOut`: `0x0a`, `0x55`, `0xa0`, `0x63`);
   - `aes32dsi` with `0x00117182` (`InvSboxOut`: `0x11`, `0x2c`, `0xe3`, `0x52`).
4. **Complementary byte-lane patterns (`FINAL_BOTH`).** Because the main loop
   words share identical bits `[7:2]` across all four byte lanes, all 51 `ND`
   faults in `ZKN32`'s `bs` 2-to-4 decoder and 4:1 `SboxIn` input mux stayed
   undetected. Four words (`0x00ff00ff`, `0xff00ff00`, `0x0000ffff`,
   `0xffff0000`) run on both `aes32esi` and `aes32dsi` so every ordered pair of
   lanes `(i, j)` sees `(1, 0)` on every bit position.

## Results
All coverage numbers are Z01X Test Coverage on prime stuck-at faults of
`faults/zkn.sff` (9061 prime faults, 17736 total) on reference netlist
`cvw-sbst-crypto-2026-27`.

| Configuration | Cycles | Fault list | Test Coverage |
|---|---|---|---|
| `crypto` | 267 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 42.46 %, alone (`TESTS=zkn/example`, whole program 1250 cycles) |
| `crypto` | 4182 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 85.67 %, random baseline `B_rand(10)` at ~same cycles (whole program 5154 cycles) |
| `crypto` | 4139 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 99.99 %, all tests (`TESTS=zkn/aes zkn/sha256 zkn/sha512`, whole program 6405 cycles) |
| `crypto` | 3233 | `faults/zkn.sff`, 9061 prime faults (17736 in all) | 67.26 %, alone (`TESTS=zkn/aes`, whole program 4205 cycles) |

Recovery over the same-cycle random baseline (`B = 85.67 %`, 4182 cycles): `(99.99 - 85.67) / (100 - 85.67) = 99.93 %` (with 43 fewer test cycles).

## What remains, and why
Only one fault remains undetected under `\zknde.genblk1.ZKN32 .\genblk2.aes32e `; after following it by hand it was demonstrated to be redundant and therefore not detectable. 
The interested path comes from the sbox module, while the RTL is not particularly useful, the synthesized netlist is easy enough to follow and break it down. 
The undetected fault is `\zknde.genblk1.ZKN32 .\genblk2.aes32e .sbox.U215.A2` stuck-at-1. In particular, this is a NAND gate fed directly by the input operand's bits 6 and 7 (`a[6]` and `a[7]`). The affected input is `A2` (`a[7]`), and its output (`U215.ZN`) feeds only `U357.B2` (`AOI221`). Two paths are related to this fault: 
`Path 1`: NAND2(a[6], a[7] {SA1}) -> U357.B2 (AOI221) 
`Path 2`: [not(a[6]) AND not(a[7])] NOR [a[6] AND not(a[7])] -> U357.B1 (AOI221)
Exciting `U215.A2` SA1 requires `a[7] = 0` (and `a[6] = 1`). The second path is always 0 when `a[7]` is 0. Therefore `(B1 & B2)` is always 0 regardless of the value of the first path. 

| Status (`\zknde.genblk1.ZKN32 `) | Prime faults |
|---|---:|
| `UT` | 122 |
| `UB` | 66 |
| `ND` | 1 |
| **Total** | **189** |

These `UT` and `UB` faults come from hardwired `1'b0` inputs in the RV32 AES blocks (`aes32e`, `aes32d`, and `aesinvmixcolumns8`) and are excluded from Test Coverage.

## Use of AI tools
Copilot AI (integrated with VSCode, using Fusion) was used to draft an initial version of the tests, by resorting to a loop that aimed to exercise all bytes patterns in each AES instruction. 
Claude (Sonnet 5.5) was then used to recommend suggestions on how to improve the cycle count. The implementation was done by hand (Instead of exercising each instruction with all the vectors, each vector went through a full AES encryption/decryption round).
Antigravity AI was then used to classify and cover all the remaining ND faults. The only remaining ND fault was then proved undetectable (redundant logic) by hand. 
Moreover, AI was generally used to improve readability of the READMEs and find any missing requirements.
All the commands and tooling were run by hand on the remote environment, the AI never interacted with the remote server. 
