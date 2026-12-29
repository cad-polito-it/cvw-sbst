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

| Run | Configuration | Tests | Cycles | Fault list | Coverage (prime faults) | Note |
|---|---|---|---|---|---|---|
| Example baseline | `crypto` | `zkn/example` | 267 | `faults/zkn.sff` | 42.46 % | whole program 1250 cycles |

## What remains, and why

## Use of AI tools
Copilot AI (integrated with VSCode) was used to draft an initial version of the tests, by resorting to a loop that aimed to exercise all bytes patterns in each AES instruction. 
Claude AI was then used to recommend suggestions on how to improve the cycle count. The implementation was done by hand (Instead of exercising each instruction with all the vectors, each vector went through a full AES encryption/decryption round).
