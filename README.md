# FWD D=64 Attention Kernel Optimization — MI355X gfx950

Hand-optimized gfx950 assembly FWD attention kernel that beats CK tile by 2-3%.

![Performance](results/perf.png)

## Results

**Shape:** B=4, S=8192, HQ=64, HKV=8, D=64, BF16, causal

| Run | v6 (128 VGPRs) | Baseline (135 VGPRs) | CK aiter | Speedup vs CK |
|-----|----------------|----------------------|----------|----------------|
| 0   | 2.871 ms (1532 TF) | 2.947 ms (1492 TF) | 2.957 ms (1487 TF) | 1.030x |
| 1   | 2.899 ms (1517 TF) | 2.962 ms (1485 TF) | 2.960 ms (1486 TF) | 1.021x |
| 2   | 2.909 ms (1512 TF) | 2.965 ms (1483 TF) | 2.958 ms (1487 TF) | 1.017x |
| 3   | 2.896 ms (1519 TF) | 2.968 ms (1482 TF) | 2.968 ms (1482 TF) | 1.025x |
| 4   | 2.907 ms (1513 TF) | 2.968 ms (1482 TF) | 2.966 ms (1483 TF) | 1.020x |

**Best: 2.871 ms (1532 TFLOPS) — 3% faster than CK**

Correctness: `cos=1.000000, max_diff=0.000000` (bit-perfect vs CK reference)

## Method

The CK tile FWD D=64 kernel uses 135 VGPRs, limiting occupancy to 3 waves/SIMD (512/ceil(135/4)*4 = 512/136 = 3). Reducing to 128 VGPRs enables 4 waves/SIMD — 33% more occupancy.

### Register liveness analysis

7 VGPRs (v128-v134) store intermediate `exp2` results in the softmax section (lines 737-802). These are live between the exp computation and the pack+MFMA section.

Two sets of registers are dead during this window:

1. **v94** — holds `-inf` (0xff800000) for the causal mask. Dead after line 679 (last mask `v_cndmask`) until the next iteration's mask section.
2. **v116-v121** — hold causal mask column indices. Dead after line 524 (last column index use) until re-initialized on the next iteration.

### Trampoline re-init

Since v94 and v116-v121 are loop-invariant in the original kernel (initialized once in the prologue), remapping them requires re-initialization each loop iteration. To avoid shifting existing code (which would break raw branch offsets), a **trampoline block** is placed after `s_endpgm`:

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

The back-edge branch targets `.Lloop_reinit` instead of the original loop top. Cost: 8 extra instructions per iteration (~1% overhead) for 33% occupancy gain.

### Why only 2-3% faster?

Hardware counters show the kernel is **memory-wait-limited**, not compute-limited:

![Counters](results/counters.png)

| Counter | Value | Ratio |
|---------|-------|-------|
| SQ_BUSY_CU_CYCLES | 1,423M | 1.0x |
| SQ_WAIT_ANY | 2,899M | **2.04x** busy |
| SQ_ACTIVE_INST_VALU | 1,046M | 73.6% of busy |
| SQ_WAIT_INST_LDS | 107M | 3.7% of waits |

Waves spend 2x more time waiting than executing. The dominant wait is on global memory (buffer_load for K/V tiles), not LDS or compute. Extra occupancy helps hide some memory latency but can't eliminate the fundamental bandwidth bottleneck at D=64.

## Hardware

- AMD Instinct MI355X (gfx950, CDNA4)
- 256 CUs, ~2.1 GHz
- ROCm 7.2.1
- Rainier cluster (mi355x-pollara-1)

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
  fwd_d64_opt128.s    — optimized kernel (128 VGPRs, 4 waves/SIMD)
  fwd_d64_baseline.s  — original CK kernel (135 VGPRs, 3 waves/SIMD)
bench/
  bench.py            — benchmark harness with correctness validation
  bench_stability.py  — 5-run stability test comparing v6/baseline/CK
results/
  perf.png            — latency and throughput comparison chart
  counters.png        — hardware counter breakdown
```
