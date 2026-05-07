#!/usr/bin/env python3
"""Benchmark v6 kernel (128 VGPRs) vs CK baseline."""
import sys, torch, struct, ctypes, math
torch.manual_seed(42)

co_path = sys.argv[1] if len(sys.argv) > 1 else "/host_tmp/ck_fwd_d64_opt128_v6.co"

B, S, HQ, HKV, D = 4, 8192, 64, 8, 64
BLOCK_M = 128
scale_s = (1.0 / math.sqrt(D)) * math.log2(math.e)

q = torch.randn(B, S, HQ, D, dtype=torch.bfloat16, device="cuda")
k = torch.randn(B, S, HKV, D, dtype=torch.bfloat16, device="cuda")
v = torch.randn(B, S, HKV, D, dtype=torch.bfloat16, device="cuda")

from aiter import flash_attn_func
ref_out, ref_lse = flash_attn_func(q, k, v, causal=True, return_lse=True)
torch.cuda.synchronize()

hip = ctypes.CDLL("libamdhip64.so")
hip.hipModuleLoadData.restype = ctypes.c_int
hip.hipModuleLoadData.argtypes = [ctypes.c_void_p, ctypes.c_void_p]
hip.hipModuleGetFunction.restype = ctypes.c_int
hip.hipModuleGetFunction.argtypes = [ctypes.c_void_p, ctypes.c_void_p, ctypes.c_char_p]
hip.hipModuleLaunchKernel.restype = ctypes.c_int
hip.hipModuleLaunchKernel.argtypes = [
    ctypes.c_void_p, ctypes.c_uint, ctypes.c_uint, ctypes.c_uint,
    ctypes.c_uint, ctypes.c_uint, ctypes.c_uint, ctypes.c_uint,
    ctypes.c_void_p, ctypes.c_void_p, ctypes.c_void_p,
]
hip.hipDeviceSynchronize.restype = ctypes.c_int

def make_kargs(q, k, v, o, lse):
    return struct.pack(
        '<QQQQQ iiii iif iiii iiii ii iiii xxxx Q ii iiii QQ',
        q.data_ptr(), k.data_ptr(), v.data_ptr(), o.data_ptr(), 0,
        S, S, D, D,
        HQ, HQ//HKV, scale_s,
        q.stride(1), k.stride(1), v.stride(1), o.stride(1),
        q.stride(2), k.stride(2), v.stride(2), o.stride(2),
        HQ, 0,
        -1, 0, 0, 2,
        lse.data_ptr(),
        lse.stride(1), lse.stride(0),
        q.stride(0), k.stride(0), v.stride(0), o.stride(0),
        0, 0,
    )

def load_kernel(co_path, kname):
    with open(co_path, "rb") as f:
        co_data = f.read()
    module = ctypes.c_void_p()
    hip.hipModuleLoadData(ctypes.byref(module), ctypes.create_string_buffer(co_data))
    func = ctypes.c_void_p()
    hip.hipModuleGetFunction(ctypes.byref(func), module, kname.encode())
    return func

def launch(func, kargs):
    karg_buf = (ctypes.c_ubyte * len(kargs))(*kargs)
    karg_size = ctypes.c_size_t(len(kargs))
    extra = (ctypes.c_void_p * 5)(
        ctypes.c_void_p(0x01), ctypes.cast(karg_buf, ctypes.c_void_p),
        ctypes.c_void_p(0x02), ctypes.cast(ctypes.pointer(karg_size), ctypes.c_void_p),
        ctypes.c_void_p(0x03))
    hip.hipModuleLaunchKernel(func, HQ, S//BLOCK_M, B, 256, 1, 1, 13056,
        ctypes.c_void_p(0), ctypes.c_void_p(0), ctypes.cast(extra, ctypes.c_void_p))

def bench(func, kargs, name, warmup=20, iters=100):
    for _ in range(warmup):
        launch(func, kargs)
    torch.cuda.synchronize()
    start = torch.cuda.Event(enable_timing=True)
    end = torch.cuda.Event(enable_timing=True)
    start.record()
    for _ in range(iters):
        launch(func, kargs)
    end.record()
    torch.cuda.synchronize()
    ms = start.elapsed_time(end) / iters
    flops = 2 * B * HQ * S * S * D * 2
    tflops = flops / (ms * 1e-3) / 1e12
    print(f"{name}: {ms:.3f} ms  ({tflops:.0f} TFLOPS)")
    return ms

# Test v6
print(f"=== Testing {co_path} (128 VGPRs) ===")
func_v6 = load_kernel(co_path, "fmha_fwd_d64_bf16_causal")
o_v6 = torch.zeros(B, S, HQ, D, dtype=torch.bfloat16, device="cuda")
lse_v6 = torch.zeros(B, HQ, S, dtype=torch.float32, device="cuda")
kargs = make_kargs(q, k, v, o_v6, lse_v6)
launch(func_v6, kargs)
hip.hipDeviceSynchronize()

cos = torch.nn.functional.cosine_similarity(
    ref_out.reshape(-1).float(), o_v6.reshape(-1).float(), dim=0).item()
max_diff = (ref_out.float() - o_v6.float()).abs().max().item()
print(f"cos={cos:.6f}  max_diff={max_diff:.6f}")

# Also test baseline
print(f"\n=== Testing baseline (135 VGPRs) ===")
func_base = load_kernel("/host_tmp/ck_fwd_d64_baseline.co", "fmha_fwd_d64_bf16_causal")
o_base = torch.zeros(B, S, HQ, D, dtype=torch.bfloat16, device="cuda")
lse_base = torch.zeros(B, HQ, S, dtype=torch.float32, device="cuda")
kargs_base = make_kargs(q, k, v, o_base, lse_base)
launch(func_base, kargs_base)
hip.hipDeviceSynchronize()

cos2 = torch.nn.functional.cosine_similarity(
    ref_out.reshape(-1).float(), o_base.reshape(-1).float(), dim=0).item()
max_diff2 = (ref_out.float() - o_base.float()).abs().max().item()
print(f"cos={cos2:.6f}  max_diff={max_diff2:.6f}")

# Benchmark
print("\n=== Benchmarks ===")
o_v6.zero_(); lse_v6.zero_()
o_base.zero_(); lse_base.zero_()
kargs = make_kargs(q, k, v, o_v6, lse_v6)
kargs_base = make_kargs(q, k, v, o_base, lse_base)

ms_v6 = bench(func_v6, kargs, "v6  (128 VGPRs)")
ms_base = bench(func_base, kargs_base, "baseline (135 VGPRs)")

# CK aiter
for _ in range(20):
    flash_attn_func(q, k, v, causal=True)
torch.cuda.synchronize()
s = torch.cuda.Event(enable_timing=True)
e = torch.cuda.Event(enable_timing=True)
s.record()
for _ in range(100):
    flash_attn_func(q, k, v, causal=True)
e.record()
torch.cuda.synchronize()
ms_ck = s.elapsed_time(e) / 100
tflops_ck = (2*B*HQ*S*S*D*2) / (ms_ck*1e-3) / 1e12
print(f"CK aiter     (135 VGPRs): {ms_ck:.3f} ms  ({tflops_ck:.0f} TFLOPS)")

print(f"\nv6 speedup vs baseline: {ms_base/ms_v6:.3f}x")
print(f"v6 speedup vs CK:      {ms_ck/ms_v6:.3f}x ({(1-ms_v6/ms_ck)*100:.1f}% faster)")
