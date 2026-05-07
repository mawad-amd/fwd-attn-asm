# FWD D=64 Attention Kernel Optimization — MI355X gfx950

Hand-optimized gfx950 assembly FWD attention kernel that beats CK tile by 4-5%.

## Results

**Shape:** B=4, S=8192, HQ=64, HKV=8, D=64, BF16, causal

| Run | v2 (s_setprio) | orig (128 VGPRs) | CK aiter | v2 vs CK |
|-----|----------------|-------------------|----------|----------|
| 0   | 2.939 ms (1497 TF) | 2.945 ms (1494 TF) | 3.066 ms (1434 TF) | 1.043x |
| 1   | 2.920 ms (1506 TF) | 2.946 ms (1493 TF) | 3.058 ms (1438 TF) | 1.047x |
| 2   | 2.925 ms (1504 TF) | 2.950 ms (1491 TF) | 3.065 ms (1435 TF) | 1.048x |
| 3   | 2.932 ms (1500 TF) | 2.954 ms (1489 TF) | 3.074 ms (1431 TF) | 1.048x |
| 4   | 2.953 ms (1489 TF) | 2.979 ms (1476 TF) | 3.085 ms (1425 TF) | 1.045x |
| 5   | 2.956 ms (1488 TF) | 2.981 ms (1475 TF) | 3.083 ms (1427 TF) | 1.043x |
| 6   | 2.939 ms (1496 TF) | 2.967 ms (1483 TF) | 3.079 ms (1428 TF) | 1.048x |
| 7   | 2.955 ms (1489 TF) | 2.979 ms (1477 TF) | 3.087 ms (1425 TF) | 1.045x |
| 8   | 2.964 ms (1484 TF) | 2.988 ms (1472 TF) | 3.099 ms (1419 TF) | 1.046x |
| 9   | 2.973 ms (1479 TF) | 2.995 ms (1468 TF) | 3.117 ms (1411 TF) | 1.048x |

**Best: 2.920 ms (1506 TFLOPS) — 4.7% faster than CK**

**Average: 2.945 ms (1493 TFLOPS) — 4.6% faster than CK**

Correctness: `cos=1.000000, max_diff=0.000000` (bit-perfect vs CK reference)

## Method

### Occupancy optimization (v1 → 128 VGPRs)

The CK tile FWD D=64 kernel uses 135 VGPRs, limiting occupancy to 3 waves/SIMD (512/ceil(135/4)*4 = 512/136 = 3). Reducing to 128 VGPRs enables 4 waves/SIMD — 33% more occupancy.

7 VGPRs (v128-v134) store intermediate `exp2` results in the softmax section. These are live between the exp computation and the pack+MFMA section. Two sets of registers are dead during this window:

1. **v94** — holds `-inf` (0xff800000) for the causal mask. Dead after the last `v_cndmask` until the next iteration.
2. **v116-v121** — hold causal mask column indices. Dead after the last column index use until re-initialized.

A **trampoline block** after `s_endpgm` re-initializes these registers each iteration:

```
.Lloop_reinit:
    v_or_b32_e32 v116, 1, v98     ; restore causal column indices
    v_or_b32_e32 v117, 2, v98
    v_or_b32_e32 v118, 3, v98
    v_or_b32_e32 v119, 4, v98
    v_or_b32_e32 v120, 5, v98
    v_or_b32_e32 v121, 6, v98
    v_mov_b32_e32 v94, s11        ; restore -inf constant
    s_branch .Lloop_top            ; jump back to loop body
```

Cost: 8 extra instructions per iteration (~1% overhead) for 33% occupancy gain.

### MFMA priority hints (v2 → s_setprio)

`s_setprio 3` around all MFMA blocks (QK^T and PV) tells the hardware scheduler to prioritize MFMA dispatch for this wave. On a memory-wait-limited kernel, this helps the MFMA unit stay saturated by dispatching compute instructions as soon as operands are ready, rather than letting other waves starve the pipeline.

Placement:
- `s_setprio 3` before the first QK^T MFMA, `s_setprio 0` after the last QK^T MFMA (2 blocks)
- `s_setprio 3` before the first PV MFMA cluster, `s_setprio 0` after inter-cluster V transpose
- `s_setprio 3` before the second PV MFMA cluster, `s_setprio 0` after the last PV MFMA

Result: consistent 0.8% improvement over v1 (128 VGPRs without s_setprio).

### Why only 4-5% faster?

Hardware counters show the kernel is **memory-wait-limited**, not compute-limited:

| Counter | Value | Ratio |
|---------|-------|-------|
| SQ_BUSY_CU_CYCLES | 1,423M | 1.0x |
| SQ_WAIT_ANY | 2,899M | **2.04x** busy |
| SQ_ACTIVE_INST_VALU | 1,046M | 73.6% of busy |
| SQ_WAIT_INST_LDS | 107M | 3.7% of waits |

Waves spend 2x more time waiting than executing. The dominant wait is on global memory (buffer_load for K/V tiles), not LDS or compute. Extra occupancy and s_setprio help hide some memory latency but can't eliminate the fundamental bandwidth bottleneck at D=64.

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
  fwd_d64_opt128.s    — optimized kernel (128 VGPRs, s_setprio, 4 waves/SIMD)
  fwd_d64_baseline.s  — original CK kernel (135 VGPRs, 3 waves/SIMD)
bench/
  bench.py            — benchmark harness with correctness validation
  bench_stability.py  — 5-run stability test comparing v6/baseline/CK
results/
  perf.png            — latency and throughput comparison chart
  counters.png        — hardware counter breakdown
```
