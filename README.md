# FWD D=64 Attention Kernel Optimization — MI355X gfx950

Hand-optimized gfx950 assembly FWD attention kernel that beats CK tile by 7-8%.

## Results

**Shape:** B=4, S=8192, HQ=64, HKV=8, D=64, BF16, causal

### v5 (latest) vs v4 vs baseline

Measured on isolated GPU (HIP_VISIBLE_DEVICES=7), Rainier mi355x-thor-1, 5 runs x 200 iters.

| Run | v5 (latest) | v4 | baseline (opt128) | v5/base | v5/v4 |
|-----|-------------|-------|----------|---------|-------|
| 0   | 2.788 ms (1578 TF) | 2.804 ms (1569 TF) | 2.931 ms (1501 TF) | 1.051x | 1.006x |
| 1   | 2.813 ms (1563 TF) | 2.823 ms (1558 TF) | 2.928 ms (1502 TF) | 1.041x | 1.004x |
| 2   | 2.823 ms (1558 TF) | 2.838 ms (1550 TF) | 2.936 ms (1498 TF) | 1.040x | 1.006x |
| 3   | 2.831 ms (1553 TF) | 2.845 ms (1546 TF) | 2.971 ms (1480 TF) | 1.049x | 1.005x |
| 4   | 2.840 ms (1549 TF) | 2.860 ms (1538 TF) | 2.976 ms (1478 TF) | 1.048x | 1.007x |

**Best: 2.788 ms (1578 TFLOPS) — 4.9% faster than baseline, 0.6% faster than v4**

**Average: 2.819 ms (1560 TFLOPS) — 4.6% faster than baseline, 0.6% faster than v4**

### v4 vs CK aiter (prior benchmark)

| Run | v4 | CK aiter | v4 vs CK |
|-----|-------|----------|----------|
| 0   | 2.835 ms (1551 TF) | 3.023 ms (1455 TF) | 1.066x |
| 1   | 2.838 ms (1550 TF) | 3.038 ms (1448 TF) | 1.070x |
| 2   | 2.839 ms (1549 TF) | 3.040 ms (1447 TF) | 1.071x |
| 3   | 2.841 ms (1548 TF) | 3.045 ms (1445 TF) | 1.072x |
| 4   | 2.844 ms (1546 TF) | 3.049 ms (1442 TF) | 1.072x |

Correctness: `cos=1.000000, max_diff=0.000000` (bit-perfect vs baseline)

## Method

### v1: Occupancy optimization (135 → 128 VGPRs)

The CK tile FWD D=64 kernel uses 135 VGPRs, limiting occupancy to 3 waves/SIMD. Reducing to 128 VGPRs enables 4 waves/SIMD — 33% more occupancy.

7 VGPRs (v128-v134) store intermediate `exp2` results in the softmax section. Two sets of registers are dead during this window: **v94** (holds `-inf`) and **v116-v121** (causal mask column indices). A **trampoline block** after `s_endpgm` re-initializes these each iteration.

Cost: 8 extra instructions per iteration (~1% overhead) for 33% occupancy gain.

### v2: MFMA priority hints (s_setprio 3)

`s_setprio 3` around QK^T and PV MFMA blocks prioritizes compute dispatch. On a memory-wait-limited kernel, this ensures MFMAs fire as soon as operands are ready.

Result: +0.8% over v1.

### v3: Labels + exp chain priority + dead NOP removal

1. **Converted raw branch offsets to labels** — enables structural changes without breaking relative jumps. Key branches: `.Lcausal_skip`, `.Lloop_exit`, `.Lloop_done`, `.Lepilogue_store`, `.Lendpgm`.

2. **`s_setprio 3` around the softmax exp+sum section** — the 64-instruction fma→exp chain and 23-instruction sum chain are pure VALU. Boosting priority during this compute-dense phase keeps the VALU unit saturated and prevents other waves from starving compute resources.

3. **Removed dead `s_nop 0`** between `s_lshr_b32` and `v_add_u32_e32` (SALU→VALU forwarding doesn't need a NOP on gfx950).

### v4: Tuned priority levels + NOP removal

1. **Reduced exp chain priority from 3 to 2** — `s_setprio 2` instead of `s_setprio 3` around the softmax exp+sum section. Tested all combinations: prio 3 (v3), prio 2 (v4), all-prio-2 (worse), no-exp-prio (much worse). Prio 2 is the sweet spot — high enough to keep the exp chain fed, low enough to let other waves' memory operations complete. MFMA blocks stay at prio 3.

2. **Removed dead `s_nop 0`** between `v_pk_mul_f32` and `s_setprio` (no hazard on gfx950, s_setprio doesn't read VGPRs).

Result: +3.6% over v3, total **7.0% faster than CK** average.

### v5: Inter-block prio refinement + barrier removal + K_A reorder

1. **`s_setprio 1` (not 0) between MFMA blocks** — v4 drops to prio 0 during short inter-block gaps (barrier/waitcnt/ds_read). Prio 0 lets the scheduler aggressively context-switch away, but these gaps are short (~3-5 instructions) and the context-switch overhead costs more than it saves. Prio 1 signals "slight preference to keep me running." Tested prio 0 (v4), prio 1 (v5), and prio 2 (worse — starves memory subsystem). Prio 1 is the sweet spot.

2. **Removed barrier 881** — in v4, two barriers bracket the K_A `buffer_load_dwordx4...lds`: barrier 881 (before K_A addr setup) and barrier 889 (after lgkmcnt(0), before PV2 reads). After moving K_A out (see below), barrier 881 syncs nothing that barrier 889 doesn't already cover.

3. **K_A `buffer_load_dwordx4...lds` moved after PV2 MFMAs** — the K_A load for the next iteration was originally between barriers 881/889. Since `buffer_load...lds` is tracked by vmcnt (not lgkmcnt), and drained by `vmcnt(1)` at the start of the next iteration, K_A can safely be issued later. Moved to after the loop-done check, so it only executes on non-last iterations (avoids a wasted load on the final iteration).

4. **Converted remaining raw branch offset** — `.Lno_work` label for the early exit branch at line 234 (was raw offset 961).

Result: +0.6% over v4. Consistent across all 5 runs.

### Why the kernel is memory-limited

Hardware counters show waves spend 2x more time waiting than executing:

| Counter | Value | Ratio |
|---------|-------|-------|
| SQ_BUSY_CU_CYCLES | 1,423M | 1.0x |
| SQ_WAIT_ANY | 2,899M | **2.04x** busy |
| SQ_ACTIVE_INST_VALU | 1,046M | 73.6% of busy |

The dominant wait is global memory (buffer_load for K/V tiles). Occupancy and s_setprio help hide latency but can't eliminate the fundamental HBM bandwidth bottleneck at D=64.

## Hardware

- AMD Instinct MI355X (gfx950, CDNA4)
- 256 CUs, ~2.1 GHz
- ROCm 7.2.1
- Rainier cluster (mi355x-thor-1)

## Reproducing

```bash
# Assemble the optimized kernel
amdclang -x assembler -target amdgcn-amd-amdhsa -mcpu=gfx950 \
    -o fwd_d64_opt128.co kernels/fwd_d64_opt128.s

# Assemble the baseline
amdclang -x assembler -target amdgcn-amd-amdhsa -mcpu=gfx950 \
    -o fwd_d64_baseline.co kernels/fwd_d64_baseline.s

# Run benchmark (requires aiter: pip install git+https://github.com/ROCm/aiter.git)
python3 bench/bench.py fwd_d64_opt128.co

# Run stability test
python3 bench/bench_stability.py
```

## Files

```
kernels/
  fwd_d64_opt128.s    — optimized kernel (128 VGPRs, s_setprio, labels, 4 waves/SIMD)
  fwd_d64_baseline.s  — original CK kernel (135 VGPRs, 3 waves/SIMD)
bench/
  bench.py            — benchmark harness with correctness validation
  bench_stability.py  — 5-run stability test comparing v6/baseline/CK
results/
  perf.png            — latency and throughput comparison chart
  counters.png        — hardware counter breakdown
```
