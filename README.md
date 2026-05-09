# FWD D=64 Attention Kernel Optimization — MI355X gfx950

Hand-optimized gfx950 assembly FWD attention kernel that beats CK tile by 7-8%.

## Results

**Shape:** B=4, S=8192, HQ=64, HKV=8, D=64, BF16, causal

| Run | v5 (latest) | v4 | CK aiter | v5 vs CK | v5 vs v4 |
|-----|-------------|-------|----------|----------|----------|
| 0   | 2.824 ms (1558 TF) | 2.839 ms (1549 TF) | 3.036 ms (1449 TF) | 1.075x | 1.005x |
| 1   | 2.829 ms (1555 TF) | 2.839 ms (1549 TF) | 3.061 ms (1437 TF) | 1.082x | 1.004x |
| 2   | 2.829 ms (1555 TF) | 2.847 ms (1545 TF) | 3.072 ms (1432 TF) | 1.086x | 1.006x |
| 3   | 2.828 ms (1555 TF) | 2.840 ms (1549 TF) | 3.036 ms (1449 TF) | 1.074x | 1.004x |
| 4   | 2.830 ms (1554 TF) | 2.844 ms (1546 TF) | 3.036 ms (1449 TF) | 1.073x | 1.005x |

**Best: 2.824 ms (1558 TFLOPS) — 7.0% faster than CK**

**Average: 2.828 ms (1555 TFLOPS) — 7.4% faster than CK**

Correctness: `cos=1.000000, max_diff=0.000000` (bit-perfect vs CK reference)

10-run A/B test (300 iters each, alternating order): **v5 wins 10/10 runs** vs v4, average 0.4% faster.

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

### v5: 3-tier priority scheme

v4 uses a 2-tier priority scheme: prio 0 (default) and prio 2/3 (compute). v5 introduces **prio 1 for memory-adjacent sections** — address computation, buffer_loads, ds_writes for V-tile data, and K-tile prefetch setup.

3 changes from v4, all `s_setprio 0 → 1`:

1. **Inter-block transition (after first Q*K^T MFMA block)** — the vmcnt + s_barrier + ds_read sequence between the two Q*K^T MFMA blocks runs at prio 1 instead of 0. Gets the barrier synchronization and K-tile LDS reads issued faster.

2. **V-tile load section (at `.Lcausal_skip`)** — added `s_setprio 1` before the V-tile buffer_load_dwordx2 instructions, v_perm transposes, and ds_write2 to LDS. These memory operations issue faster than idle waves at prio 0, getting V data into the pipeline sooner.

3. **End-of-loop V perm + K-tile setup (after last P*V MFMA)** — the second V-tile perm→ds_write and next-iteration K-tile buffer_load_dwordx4 run at prio 1. The K-tile prefetch enters the memory pipeline with higher priority.

The resulting 4-level priority map:

| Priority | Sections |
|----------|----------|
| 3 | Q*K^T MFMAs, P*V MFMAs |
| 2 | Softmax exp+sum chain |
| 1 | V loads/perm/write, K-tile prefetch, inter-block sync |
| 0 | Causal mask (pure VALU), idle sections |

The key insight: memory-setup code should run at intermediate priority — high enough to win SQ issue slots over idle waves, low enough to yield to compute-dense waves. On a memory-wait-limited kernel (SQ_WAIT_ANY = 2x SQ_BUSY), getting memory requests into the pipeline faster directly reduces the critical path.

Result: +0.4% over v4, total **7.4% faster than CK** average. Consistent across 10/10 A/B runs.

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
