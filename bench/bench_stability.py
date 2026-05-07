#!/usr/bin/env python3
"""5-run stability test: v6 (128 VGPRs) vs baseline (135 VGPRs)"""
import torch, struct, ctypes, math
torch.manual_seed(42)

B, S, HQ, HKV, D = 4, 8192, 64, 8, 64
scale_s = (1.0 / math.sqrt(D)) * math.log2(math.e)

q = torch.randn(B, S, HQ, D, dtype=torch.bfloat16, device="cuda")
k = torch.randn(B, S, HKV, D, dtype=torch.bfloat16, device="cuda")
v = torch.randn(B, S, HKV, D, dtype=torch.bfloat16, device="cuda")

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
        HQ, 0, -1, 0, 0, 2,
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
    hip.hipModuleLaunchKernel(func, HQ, S//128, B, 256, 1, 1, 13056,
        ctypes.c_void_p(0), ctypes.c_void_p(0), ctypes.cast(extra, ctypes.c_void_p))

func_v6 = load_kernel("/host_tmp/ck_fwd_d64_opt128_v6.co", "fmha_fwd_d64_bf16_causal")
func_base = load_kernel("/host_tmp/ck_fwd_d64_baseline.co", "fmha_fwd_d64_bf16_causal")

o = torch.zeros(B, S, HQ, D, dtype=torch.bfloat16, device="cuda")
lse = torch.zeros(B, HQ, S, dtype=torch.float32, device="cuda")
kargs = make_kargs(q, k, v, o, lse)

from aiter import flash_attn_func

flops = 2*B*HQ*S*S*D*2
print("=== 5-run stability (200 iters each) ===")
for run in range(5):
    # v6
    for _ in range(20):
        launch(func_v6, kargs)
    torch.cuda.synchronize()
    s = torch.cuda.Event(enable_timing=True)
    e = torch.cuda.Event(enable_timing=True)
    s.record()
    for _ in range(200):
        launch(func_v6, kargs)
    e.record()
    torch.cuda.synchronize()
    ms_v6 = s.elapsed_time(e) / 200
    
    # baseline
    for _ in range(20):
        launch(func_base, kargs)
    torch.cuda.synchronize()
    s2 = torch.cuda.Event(enable_timing=True)
    e2 = torch.cuda.Event(enable_timing=True)
    s2.record()
    for _ in range(200):
        launch(func_base, kargs)
    e2.record()
    torch.cuda.synchronize()
    ms_base = s2.elapsed_time(e2) / 200

    # CK aiter
    for _ in range(20):
        flash_attn_func(q, k, v, causal=True)
    torch.cuda.synchronize()
    s3 = torch.cuda.Event(enable_timing=True)
    e3 = torch.cuda.Event(enable_timing=True)
    s3.record()
    for _ in range(200):
        flash_attn_func(q, k, v, causal=True)
    e3.record()
    torch.cuda.synchronize()
    ms_ck = s3.elapsed_time(e3) / 200

    tf_v6 = flops/(ms_v6*1e-3)/1e12
    tf_base = flops/(ms_base*1e-3)/1e12
    tf_ck = flops/(ms_ck*1e-3)/1e12
    print(f"Run {run}: v6={ms_v6:.3f}ms({tf_v6:.0f}TF) base={ms_base:.3f}ms({tf_base:.0f}TF) CK={ms_ck:.3f}ms({tf_ck:.0f}TF) v6/CK={ms_ck/ms_v6:.3f}x")
