.amdgcn_target "amdgcn-amd-amdhsa--gfx950"

.text
.globl fmha_fwd_d64_bf16_causal
.p2align 8
.type fmha_fwd_d64_bf16_causal,@function
fmha_fwd_d64_bf16_causal:
	s_mov_b32 s6, s3
	s_load_dwordx4 s[28:31], s[0:1], 0x28
	s_load_dwordx2 s[40:41], s[0:1], 0x20
	s_load_dwordx8 s[20:27], s[0:1], 0x0
	s_waitcnt lgkmcnt(0)
	s_add_i32 s3, s31, 63
	s_ashr_i32 s5, s3, 31
	s_lshr_b32 s5, s5, 26
	s_add_i32 s3, s3, s5
	s_ashr_i32 s3, s3, 6
	s_abs_i32 s5, s3
	v_cvt_f32_u32_e32 v1, s5
	s_load_dwordx8 s[12:19], s[0:1], 0x3c
	s_load_dwordx2 s[48:49], s[0:1], 0x5c
	s_load_dwordx4 s[8:11], s[0:1], 0x88
	v_rcp_iflag_f32_e32 v1, v1
	s_load_dwordx2 s[34:35], s[0:1], 0x98
	s_load_dwordx4 s[36:39], s[0:1], 0xa0
	s_xor_b32 s7, s6, s3
	v_mul_f32_e32 v1, 0x4f7ffffe, v1
	v_cvt_u32_f32_e32 v1, v1
	s_ashr_i32 s7, s7, 31
	s_abs_i32 s33, s6
	s_sub_i32 s42, 0, s5
	v_readfirstlane_b32 s43, v1
	s_mul_i32 s42, s42, s43
	s_mul_hi_u32 s42, s43, s42
	s_add_i32 s43, s43, s42
	s_mul_hi_u32 s42, s33, s43
	s_mul_i32 s43, s42, s5
	s_sub_i32 s33, s33, s43
	s_add_i32 s43, s42, 1
	s_sub_i32 s44, s33, s5
	s_cmp_ge_u32 s33, s5
	s_cselect_b32 s42, s43, s42
	s_cselect_b32 s33, s44, s33
	s_add_i32 s43, s42, 1
	s_load_dword s44, s[0:1], 0xb4
	s_load_dword s45, s[0:1], 0xc4
	s_cmp_ge_u32 s33, s5
	s_cselect_b32 s5, s43, s42
	s_xor_b32 s5, s5, s7
	s_sub_i32 s7, s5, s7
	s_waitcnt lgkmcnt(0)
	s_and_b32 s5, s45, 0xffff
	s_cmp_lg_u32 s5, 0
	s_cselect_b64 s[42:43], -1, 0
	s_not_b32 s5, s7
	s_cmp_lg_u64 s[42:43], 0
	s_addc_u32 s33, s44, s5
	s_cmp_eq_u64 s[40:41], 0
	s_mul_i32 s7, s7, s3
	s_cbranch_scc1 32
	s_ashr_i32 s3, s2, 31
	s_lshl_b64 s[42:43], s[2:3], 2
	s_add_u32 s40, s40, s42
	s_addc_u32 s41, s41, s43
	s_load_dword s3, s[40:41], 0x0
	v_mov_b32_e32 v1, s13
	s_waitcnt lgkmcnt(0)
	v_mov_b32_e32 v2, s3
	v_div_scale_f32 v3, s[40:41], s13, s13, v2
	v_rcp_f32_e32 v4, v3
	v_div_scale_f32 v1, vcc, s3, v1, s3
	s_setreg_imm32_b32 hwreg(HW_REG_MODE, 4, 2), 3
	v_fma_f32 v5, -v3, v4, 1.0
	v_fmac_f32_e32 v4, v5, v4
	v_mul_f32_e32 v5, v1, v4
	v_fma_f32 v6, -v3, v5, v1
	v_fmac_f32_e32 v5, v6, v4
	v_fma_f32 v1, -v3, v5, v1
	s_setreg_imm32_b32 hwreg(HW_REG_MODE, 4, 2), 0
	v_div_fmas_f32 v1, v1, v4, v5
	v_div_fixup_f32 v87, v1, s13, v2
	s_branch 2
	v_mov_b32_e32 v87, 0xff800000
	s_load_dwordx2 s[42:43], s[0:1], 0x6c
	s_load_dwordx2 s[40:41], s[0:1], 0x80
	s_ashr_i32 s5, s4, 31
	s_cmp_eq_u64 s[36:37], 0
	s_cbranch_scc1 7
	s_lshl_b64 s[44:45], s[4:5], 2
	s_add_u32 s36, s36, s44
	s_addc_u32 s37, s37, s45
	s_load_dwordx2 s[44:45], s[36:37], 0x0
	s_waitcnt lgkmcnt(0)
	s_sub_i32 s28, s45, s44
	s_load_dword s0, s[0:1], 0x78
	s_cmp_eq_u64 s[38:39], 0
	s_cbranch_scc1 7
	s_lshl_b64 s[36:37], s[4:5], 2
	s_add_u32 s36, s38, s36
	s_addc_u32 s37, s39, s37
	s_load_dwordx2 s[38:39], s[36:37], 0x0
	s_waitcnt lgkmcnt(0)
	s_sub_i32 s29, s39, s38
	s_mov_b64 s[44:45], exec
	s_sub_i32 s1, s29, s28
	s_sub_i32 s3, s28, s29
	s_add_i32 s3, s3, 1
	s_waitcnt lgkmcnt(0)
	s_cmp_eq_u32 s0, 1
	s_cselect_b32 s51, 1, s3
	s_add_i32 s1, s1, 1
	s_cmp_eq_u32 s0, 1
	s_cselect_b32 s58, 1, s1
	s_add_i32 s5, s28, -1
	s_add_i32 s46, s29, -1
	s_cmp_eq_u32 s0, 1
	s_mul_hi_i32 s1, s9, s4
	s_mul_i32 s0, s9, s4
	s_cselect_b32 s59, s5, s46
	s_cselect_b32 s60, s46, s5
	s_lshl_b32 s3, s33, 7
	s_add_i32 s9, s30, -1
	s_ashr_i32 s33, s9, 31
	s_add_u32 s9, s9, 1
	s_addc_u32 s47, s33, 0
	s_add_i32 s33, s31, -1
	s_ashr_i32 s36, s33, 31
	s_add_u32 s33, s33, 1
	s_addc_u32 s50, s36, 0
	s_mul_i32 s36, s5, s14
	s_mul_hi_i32 s37, s5, s14
	s_add_u32 s36, s36, s9
	s_addc_u32 s37, s37, s47
	v_mov_b64_e32 v[2:3], 0x7fffffff
	v_cmp_lt_i64_e32 vcc, s[36:37], v[2:3]
	s_mul_hi_i32 s39, s18, s2
	s_mul_i32 s38, s18, s2
	s_mul_hi_i32 s53, s10, s4
	s_mul_i32 s52, s10, s4
	s_mul_hi_i32 s55, s8, s2
	s_mul_i32 s54, s8, s2
	s_and_b64 s[56:57], vcc, exec
	s_cselect_b32 s8, s36, 0x7fffffff
	s_lshl_b64 s[36:37], s[38:39], 1
	s_add_u32 s10, s20, s36
	s_addc_u32 s18, s21, s37
	s_lshl_b64 s[20:21], s[52:53], 1
	s_add_u32 s36, s10, s20
	s_addc_u32 s37, s18, s21
	s_lshl_b64 s[20:21], s[54:55], 2
	s_add_u32 s10, s40, s20
	s_addc_u32 s18, s41, s21
	s_lshl_b64 s[0:1], s[0:1], 2
	s_add_u32 s20, s10, s0
	s_addc_u32 s21, s18, s1
	s_mov_b32 s40, 0
	s_cmp_lt_i32 s42, 0
	s_cselect_b32 s18, s59, s42
	s_cmp_lt_i32 s43, 0
	s_cselect_b32 s10, s60, s43
	s_add_i32 s10, s10, s58
	s_add_i32 s18, s18, s51
	v_readfirstlane_b32 s0, v0
	v_mbcnt_lo_u32_b32 v1, -1, 0
	v_mbcnt_hi_u32_b32 v83, -1, v1
	v_lshrrev_b32_e32 v4, 5, v83
	v_and_b32_e32 v1, 31, v83
	v_lshlrev_b32_e32 v5, 3, v4
	s_lshr_b32 s0, s0, 1
	s_and_b32 s0, s0, 0x7fffffe0
	v_or_b32_e32 v6, s0, v1
	v_add_u32_e32 v6, s3, v6
	v_mul_lo_u32 v7, v6, s14
	s_lshl_b32 s38, s8, 1
	s_mov_b32 s39, 0x20000
	v_cmp_gt_i32_e32 vcc, s30, v5
	v_cmp_gt_i32_e64 s[0:1], s28, v6
	s_and_b64 s[42:43], vcc, s[0:1]
	v_cndmask_b32_e64 v6, 0, 1, s[42:43]
	v_add_lshl_u32 v7, v7, v5, 1
	s_mov_b32 s41, s40
	s_mov_b32 s42, s40
	s_mov_b32 s43, s40
	v_mov_b64_e32 v[68:69], s[42:43]
	v_mov_b64_e32 v[66:67], s[40:41]
	v_mov_b64_e32 v[72:73], s[42:43]
	v_mov_b64_e32 v[70:71], s[40:41]
	v_cmpx_le_u32_e64 exec, 1, v6
	buffer_load_dwordx4 v[70:73], v7, s[36:39], 0 offen
	s_mov_b64 exec, s[44:45]
	v_add_u32_e32 v6, 16, v5
	v_cmp_gt_i32_e32 vcc, s30, v6
	s_and_b64 s[42:43], s[0:1], vcc
	v_cndmask_b32_e64 v6, 0, 1, s[42:43]
	v_add_u32_e32 v8, 32, v7
	v_mov_b64_e32 v[76:77], v[68:69]
	v_mov_b64_e32 v[74:75], v[66:67]
	v_cmpx_le_u32_e64 exec, 1, v6
	buffer_load_dwordx4 v[74:77], v8, s[36:39], 0 offen
	s_mov_b64 exec, s[44:45]
	v_or_b32_e32 v6, 32, v5
	v_cmp_gt_i32_e32 vcc, s30, v6
	s_and_b64 s[42:43], s[0:1], vcc
	v_cndmask_b32_e64 v6, 0, 1, s[42:43]
	v_add_u32_e32 v8, 64, v7
	v_mov_b64_e32 v[80:81], v[68:69]
	v_mov_b64_e32 v[78:79], v[66:67]
	v_cmpx_le_u32_e64 exec, 1, v6
	buffer_load_dwordx4 v[78:81], v8, s[36:39], 0 offen
	s_mov_b64 exec, s[44:45]
	v_add_u32_e32 v5, 48, v5
	v_cmp_gt_i32_e32 vcc, s30, v5
	s_and_b64 s[0:1], s[0:1], vcc
	v_cndmask_b32_e64 v5, 0, 1, s[0:1]
	v_add_u32_e32 v6, 0x60, v7
	v_cmpx_le_u32_e64 exec, 1, v5
	buffer_load_dwordx4 v[66:69], v6, s[36:39], 0 offen
	s_mov_b64 exec, s[44:45]
	s_sub_i32 s0, s3, s18
	s_max_i32 s0, s0, -1
	s_add_i32 s0, s0, 1
	s_and_b32 s14, s0, 0xffffffc0
	s_add_i32 s0, s10, s3
	s_add_i32 s1, s0, 0x7f
	s_min_i32 s1, s1, s29
	s_add_i32 s1, s1, 63
	s_ashr_i32 s8, s1, 31
	s_lshr_b32 s8, s8, 26
	s_add_i32 s1, s1, s8
	s_andn2_b32 s1, s1, 63
	s_sub_i32 s1, s1, s14
	s_or_b32 s1, s1, 63
	s_cmp_gt_i32 s1, 63
	s_cbranch_scc0 961
	s_ashr_i32 s8, s1, 31
	s_lshr_b32 s8, s8, 26
	s_add_i32 s1, s1, s8
	s_ashr_i32 s30, s1, 6
	s_mul_hi_i32 s1, s46, s16
	s_mul_i32 s8, s46, s16
	s_add_u32 s36, s8, s33
	s_addc_u32 s37, s1, s50
	v_cmp_lt_i64_e32 vcc, s[36:37], v[2:3]
	s_and_b64 s[42:43], vcc, exec
	s_cselect_b32 s1, s36, 0x7fffffff
	s_mul_hi_i32 s36, s46, s15
	s_mul_i32 s46, s46, s15
	s_add_u32 s8, s46, s9
	s_addc_u32 s9, s36, s47
	v_cmp_lt_i64_e32 vcc, s[8:9], v[2:3]
	s_and_b64 s[36:37], vcc, exec
	s_cselect_b32 s38, s8, 0x7fffffff
	s_abs_i32 s8, s12
	v_cvt_f32_u32_e32 v2, s8
	v_rcp_iflag_f32_e32 v2, v2
	s_xor_b32 s9, s2, s12
	v_mul_f32_e32 v2, 0x4f7ffffe, v2
	v_cvt_u32_f32_e32 v2, v2
	s_ashr_i32 s9, s9, 31
	s_abs_i32 s12, s2
	s_sub_i32 s36, 0, s8
	v_readfirstlane_b32 s37, v2
	s_mul_i32 s36, s36, s37
	s_mul_hi_u32 s36, s37, s36
	s_add_i32 s37, s37, s36
	s_mul_hi_u32 s36, s12, s37
	s_mul_i32 s37, s36, s8
	s_sub_i32 s12, s12, s37
	s_add_i32 s37, s36, 1
	s_sub_i32 s41, s12, s8
	s_cmp_ge_u32 s12, s8
	s_cselect_b32 s36, s37, s36
	s_cselect_b32 s12, s41, s12
	s_add_i32 s37, s36, 1
	s_cmp_ge_u32 s12, s8
	s_cselect_b32 s8, s37, s36
	s_xor_b32 s8, s8, s9
	s_sub_i32 s12, s8, s9
	s_mul_hi_i32 s9, s12, s48
	s_mul_i32 s8, s12, s48
	s_lshl_b64 s[8:9], s[8:9], 1
	s_add_u32 s24, s24, s8
	s_addc_u32 s25, s25, s9
	s_mul_hi_i32 s9, s34, s4
	s_mul_i32 s8, s34, s4
	s_lshl_b64 s[8:9], s[8:9], 1
	s_add_u32 s44, s24, s8
	s_addc_u32 s45, s25, s9
	s_mul_hi_i32 s9, s12, s19
	s_mul_i32 s8, s12, s19
	s_lshl_b64 s[8:9], s[8:9], 1
	s_add_u32 s12, s22, s8
	s_addc_u32 s19, s23, s9
	s_mul_hi_i32 s9, s11, s4
	s_mul_i32 s8, s11, s4
	s_lshl_b64 s[8:9], s[8:9], 1
	s_add_u32 s36, s12, s8
	s_addc_u32 s37, s19, s9
	s_mov_b32 s8, 0x7f800000
	v_cmp_neq_f32_e64 s[8:9], |v87|, s8
	v_cmp_lt_i32_e32 vcc, -1, v87
	v_mov_b32_e32 v2, 0
	s_or_b64 vcc, s[8:9], vcc
	v_cndmask_b32_e64 v97, 0, 1.0, vcc
	v_mul_f32_e32 v3, 0x3fb8aa3b, v87
	s_mov_b32 s11, 0xff800000
	v_mov_b32_e32 v94, 0xff800000
	v_cndmask_b32_e32 v122, v94, v3, vcc
	v_readfirstlane_b32 s8, v0
	s_lshr_b32 s12, s8, 6
	v_and_b32_e32 v3, 3, v83
	v_lshlrev_b32_e32 v82, 3, v3
	s_lshl_b32 s38, s38, 1
	v_and_b32_e32 v95, 0x7c, v83
	s_add_i32 s8, s12, s14
	v_add_u32_e32 v5, s8, v95
	v_mad_u64_u32 v[84:85], s[8:9], v5, s15, v[82:83]
	v_lshrrev_b32_e32 v96, 6, v83
	v_add_lshl_u32 v5, s12, v96, 3
	v_lshlrev_b32_e32 v6, 1, v3
	s_mul_i32 s8, s12, 0x410
	s_addk_i32 s8, 0x1100
	s_mov_b32 m0, s8
	v_lshlrev_b32_e32 v7, 1, v84
	buffer_load_dwordx4 v7, s[36:39], 0 offen lds
	v_lshrrev_b32_e32 v7, 2, v83
	s_waitcnt vmcnt(1)
	v_and_b32_e32 v98, 24, v7
	v_lshlrev_b32_e32 v8, 1, v83
	v_and_b32_e32 v9, 8, v8
	v_lshrrev_b32_e32 v10, 1, v83
	v_and_b32_e32 v10, 4, v10
	v_and_b32_e32 v11, 16, v83
	v_or3_b32 v12, v11, v10, v9
	v_mul_u32_u24_e32 v3, 0x208, v3
	v_lshlrev_b32_e32 v3, 1, v3
	v_lshl_add_u32 v3, v98, 1, v3
	v_lshlrev_b32_e32 v12, 4, v12
	s_lshl_b32 s46, s1, 1
	s_mov_b32 s47, s39
	v_or3_b32 v9, v11, v9, v10
	v_lshlrev_b32_e32 v9, 4, v9
	s_add_i32 s19, s3, 0x80
	s_min_i32 s22, s0, s29
	v_or_b32_e32 v99, 7, v7
	v_lshlrev_b32_e32 v10, 2, v83
	v_add_u32_e32 v100, 0x80, v10
	v_lshrrev_b32_e32 v11, 4, v83
	v_bfe_u32 v13, v83, 4, 2
	s_movk_i32 s0, 0x88
	v_mul_u32_u24_e32 v13, 0x88, v13
	v_lshrrev_b32_e32 v14, 4, v1
	v_mul_u32_u24_e32 v15, 0x220, v4
	v_lshlrev_b32_e32 v16, 3, v1
	v_or_b32_e32 v17, 0x880, v16
	v_mad_u32_u24 v15, v14, s0, v15
	v_add_u32_e32 v7, 16, v7
	v_lshrrev_b32_e32 v7, 3, v7
	v_sub_u32_e32 v4, v7, v4
	v_and_or_b32 v7, v11, 1, 2
	v_sub_u32_e32 v7, v7, v14
	v_mul_u32_u24_e32 v7, 0x88, v7
	v_add_lshl_u32 v101, v15, v17, 1
	v_lshlrev_b32_e32 v7, 1, v7
	v_add_u32_e32 v102, v7, v101
	s_movk_i32 s23, 0x440
	v_mad_i32_i24 v103, v4, s23, v101
	v_add_u32_e32 v104, v103, v7
	v_and_b32_e32 v11, 0x78, v16
	v_add_lshl_u32 v105, v15, v11, 1
	v_add_u32_e32 v106, v7, v105
	v_mad_i32_i24 v107, v4, s23, v105
	v_add_u32_e32 v108, v107, v7
	s_max_i32 s24, s30, 1
	v_lshlrev_b32_e32 v4, 4, v83
	v_and_b32_e32 v7, 12, v10
	s_movk_i32 s0, 0xc0
	v_and_or_b32 v4, v4, s0, v7
	v_lshl_add_u32 v86, v13, 1, v4
	s_mov_b32 s12, s13
	v_add3_u32 v4, s14, v5, v6
	v_add_u32_e32 v5, 33, v4
	v_mul_lo_u32 v5, s16, v5
	v_lshlrev_b32_e32 v109, 1, v5
	v_and_b32_e32 v110, 0x78, v8
	s_lshl_b32 s25, s16, 7
	v_add_u32_e32 v5, 32, v4
	v_mul_lo_u32 v5, s16, v5
	v_lshlrev_b32_e32 v111, 1, v5
	v_mul_lo_u32 v4, s16, v4
	v_add_lshl_u32 v112, v4, s16, 1
	v_lshlrev_b32_e32 v113, 1, v4
	v_add_u32_e32 v114, v3, v12
	v_add_u32_e32 v115, v3, v9
	s_mov_b32 s16, 0x1000504
	s_mov_b32 s34, 0x3020706
	v_mov_b32_e32 v3, v2
	v_mov_b32_e32 v4, v2
	v_mov_b32_e32 v5, v2
	v_mov_b32_e32 v6, v2
	v_mov_b32_e32 v7, v2
	v_mov_b32_e32 v8, v2
	v_mov_b32_e32 v9, v2
	v_mov_b32_e32 v10, v2
	v_mov_b32_e32 v11, v2
	v_mov_b32_e32 v12, v2
	v_mov_b32_e32 v13, v2
	v_mov_b32_e32 v14, v2
	v_mov_b32_e32 v15, v2
	v_mov_b32_e32 v16, v2
	v_mov_b32_e32 v17, v2
	v_mov_b32_e32 v18, v2
	v_mov_b32_e32 v19, v2
	v_mov_b32_e32 v20, v2
	v_mov_b32_e32 v21, v2
	v_mov_b32_e32 v22, v2
	v_mov_b32_e32 v23, v2
	v_mov_b32_e32 v24, v2
	v_mov_b32_e32 v25, v2
	v_mov_b32_e32 v26, v2
	v_mov_b32_e32 v27, v2
	v_mov_b32_e32 v28, v2
	v_mov_b32_e32 v29, v2
	v_mov_b32_e32 v30, v2
	v_mov_b32_e32 v31, v2
	v_mov_b32_e32 v32, v2
	v_mov_b32_e32 v33, v2
	v_or_b32_e32 v116, 1, v98
	v_or_b32_e32 v117, 2, v98
	v_or_b32_e32 v118, 3, v98
	v_or_b32_e32 v119, 4, v98
	v_or_b32_e32 v120, 5, v98
	v_or_b32_e32 v121, 6, v98
.Lloop_top:
	v_add_u32_e32 v84, 32, v84
	v_readfirstlane_b32 s0, v0
	s_lshr_b32 s0, s0, 6
	s_mulk_i32 s0, 0x410
	s_addk_i32 s0, 0x2200
	s_mov_b32 m0, s0
	v_lshlrev_b32_e32 v34, 1, v84
	buffer_load_dwordx4 v34, s[36:39], 0 offen lds
	s_waitcnt vmcnt(1)
	s_barrier
	ds_read_b128 v[34:37], v114 offset:4352
	ds_read_b128 v[88:91], v114 offset:4384
	s_waitcnt lgkmcnt(1)
	s_setprio 3
	v_mfma_f32_32x32x16_bf16 v[50:65], v[34:37], v[70:73], 0
	ds_read_b128 v[34:37], v114 offset:4864
	ds_read_b128 v[124:127], v114 offset:4896
	s_waitcnt lgkmcnt(1)
	v_mfma_f32_32x32x16_bf16 v[34:49], v[34:37], v[70:73], 0
	v_mfma_f32_32x32x16_bf16 v[50:65], v[88:91], v[74:77], v[50:65]
	s_waitcnt lgkmcnt(0)
	v_mfma_f32_32x32x16_bf16 v[34:49], v[124:127], v[74:77], v[34:49]
	s_setprio 1
	s_waitcnt vmcnt(0)
	s_barrier
	ds_read_b128 v[88:91], v115 offset:8704
	s_waitcnt lgkmcnt(0)
	s_setprio 3
	v_mfma_f32_32x32x16_bf16 v[50:65], v[88:91], v[78:81], v[50:65]
	ds_read_b128 v[88:91], v115 offset:9216
	s_waitcnt lgkmcnt(0)
	v_mfma_f32_32x32x16_bf16 v[34:49], v[88:91], v[78:81], v[34:49]
	s_setprio 0
	ds_read_b128 v[88:91], v115 offset:8736
	ds_read_b128 v[124:127], v115 offset:9248
	s_add_i32 s41, s14, 64
	s_cmp_gt_i32 s41, s22
	s_cselect_b64 s[0:1], -1, 0
	s_waitcnt lgkmcnt(1)
	v_mfma_f32_32x32x16_bf16 v[50:65], v[88:91], v[66:69], v[50:65]
	s_add_i32 s8, s14, s18
	s_min_i32 s8, s8, s28
	s_cmp_gt_i32 s19, s8
	s_cselect_b64 s[8:9], -1, 0
	s_or_b64 s[0:1], s[0:1], s[8:9]
	s_andn2_b64 vcc, exec, s[0:1]
	s_waitcnt lgkmcnt(0)
	v_mfma_f32_32x32x16_bf16 v[34:49], v[124:127], v[66:69], v[34:49]
	s_cbranch_vccnz .Lcausal_skip
	v_readfirstlane_b32 s0, v0
	s_lshr_b32 s0, s0, 1
	s_and_b32 s0, s0, 0x7fffffe0
	v_or_b32_e32 v85, s0, v1
	v_add_u32_e32 v85, s3, v85
	v_add_u32_e32 v88, s14, v98
	v_subrev_u32_e32 v89, s18, v85
	v_add_u32_e32 v90, s10, v85
	v_min_i32_e32 v90, s29, v90
	v_cmp_gt_i32_e64 s[0:1], v88, v89
	v_cmp_lt_i32_e64 s[8:9], v88, v90
	v_cmp_gt_i32_e32 vcc, s28, v85
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v50, v94, v50, s[0:1]
	v_add_u32_e32 v85, s14, v116
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v51, v94, v51, s[0:1]
	v_add_u32_e32 v85, s14, v117
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v52, v94, v52, s[0:1]
	v_add_u32_e32 v85, s14, v118
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v53, v94, v53, s[0:1]
	v_add_u32_e32 v85, s14, v119
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v54, v94, v54, s[0:1]
	v_add_u32_e32 v85, s14, v120
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v55, v94, v55, s[0:1]
	v_add_u32_e32 v85, s14, v121
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v56, v94, v56, s[0:1]
	v_add_u32_e32 v85, s14, v99
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v57, v94, v57, s[0:1]
	v_add_u32_e32 v85, 16, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v58, v94, v58, s[0:1]
	v_add_u32_e32 v85, 17, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v59, v94, v59, s[0:1]
	v_add_u32_e32 v85, 18, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v60, v94, v60, s[0:1]
	v_add_u32_e32 v85, 19, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v61, v94, v61, s[0:1]
	v_add_u32_e32 v85, 20, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v62, v94, v62, s[0:1]
	v_add_u32_e32 v85, 21, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v63, v94, v63, s[0:1]
	v_add_u32_e32 v85, 22, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v64, v94, v64, s[0:1]
	v_add_u32_e32 v85, 23, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v65, v94, v65, s[0:1]
	v_add_u32_e32 v85, 32, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v34, v94, v34, s[0:1]
	v_add_u32_e32 v85, 33, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v35, v94, v35, s[0:1]
	v_add_u32_e32 v85, 34, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v36, v94, v36, s[0:1]
	v_add_u32_e32 v85, 35, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v37, v94, v37, s[0:1]
	v_add_u32_e32 v85, 36, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v38, v94, v38, s[0:1]
	v_add_u32_e32 v85, 37, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v39, v94, v39, s[0:1]
	v_add_u32_e32 v85, 38, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v40, v94, v40, s[0:1]
	v_add_u32_e32 v85, 39, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v41, v94, v41, s[0:1]
	v_add_u32_e32 v85, 48, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v42, v94, v42, s[0:1]
	v_add_u32_e32 v85, 49, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v43, v94, v43, s[0:1]
	v_add_u32_e32 v85, 50, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v44, v94, v44, s[0:1]
	v_add_u32_e32 v85, 51, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v45, v94, v45, s[0:1]
	v_add_u32_e32 v85, 52, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v46, v94, v46, s[0:1]
	v_add_u32_e32 v85, 53, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v47, v94, v47, s[0:1]
	v_add_u32_e32 v85, 54, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 s[0:1], s[8:9], s[0:1]
	v_cndmask_b32_e64 v48, v94, v48, s[0:1]
	v_add_u32_e32 v85, 55, v88
	v_cmp_gt_i32_e64 s[0:1], v85, v89
	v_cmp_lt_i32_e64 s[8:9], v85, v90
	s_and_b64 s[8:9], s[8:9], vcc
	s_and_b64 vcc, s[8:9], s[0:1]
	v_cndmask_b32_e32 v49, v94, v49, vcc
.Lcausal_skip:
	s_setprio 1
	v_add_u32_e32 v85, v113, v110
	buffer_load_dwordx2 v[88:89], v85, s[44:47], 0 offen
	v_add_u32_e32 v85, v112, v110
	buffer_load_dwordx2 v[90:91], v85, s[44:47], 0 offen
	v_max3_f32 v85, v50, s11, v51
	v_max3_f32 v85, v85, v52, v53
	v_max3_f32 v85, v85, v54, v55
	v_max3_f32 v85, v85, v56, v57
	v_max3_f32 v85, v85, v58, v59
	v_max3_f32 v85, v85, v60, v61
	v_max3_f32 v85, v85, v62, v63
	v_max3_f32 v85, v85, v64, v65
	v_max3_f32 v85, v85, v34, v35
	v_max3_f32 v85, v85, v36, v37
	v_max3_f32 v85, v85, v38, v39
	v_max3_f32 v85, v85, v40, v41
	v_max3_f32 v85, v85, v42, v43
	v_max3_f32 v85, v85, v44, v45
	v_max3_f32 v85, v85, v46, v47
	v_max3_f32 v85, v85, v48, v49
	ds_bpermute_b32 v92, v100, v85
	s_waitcnt vmcnt(0)
	v_perm_b32 v93, v88, v90, s16
	v_perm_b32 v90, v88, v90, s34
	v_perm_b32 v123, v89, v91, s16
	v_perm_b32 v91, v89, v91, s34
	v_readfirstlane_b32 s0, v0
	s_lshr_b32 s0, s0, 6
	v_add_u32_e32 v88, s0, v96
	v_mad_u64_u32 v[88:89], s[0:1], v88, s23, v[86:87]
	v_add_u32_e32 v89, 0x1000, v88
	ds_write2_b32 v89, v93, v90 offset0:64 offset1:68
	ds_write2_b32 v89, v123, v91 offset0:72 offset1:76
	s_waitcnt lgkmcnt(2)
	v_max3_f32 v89, v122, v85, v92
	v_add_u32_e32 v85, v111, v110
	buffer_load_dwordx2 v[90:91], v85, s[44:47], 0 offen
	v_add_u32_e32 v85, v109, v110
	buffer_load_dwordx2 v[92:93], v85, s[44:47], 0 offen
	v_cmp_neq_f32_e32 vcc, s11, v89
	s_nop 1
	v_cndmask_b32_e32 v125, 0, v89, vcc
	v_mov_b32_e32 v124, v65
	v_pk_mul_f32 v[124:125], s[12:13], v[124:125]
	s_setprio 2
	v_fma_f32 v50, s13, v50, -v125
	v_exp_f32_e32 v65, v50
	v_fma_f32 v50, s13, v51, -v125
	v_exp_f32_e32 v85, v50
	v_fma_f32 v50, s13, v52, -v125
	v_exp_f32_e32 v123, v50
	v_fma_f32 v50, s13, v53, -v125
	v_exp_f32_e32 v126, v50
	v_fma_f32 v50, s13, v54, -v125
	v_exp_f32_e32 v127, v50
	v_fma_f32 v50, s13, v55, -v125
	v_exp_f32_e32 v94, v50
	v_fma_f32 v50, s13, v56, -v125
	v_exp_f32_e32 v56, v50
	v_fma_f32 v50, s13, v57, -v125
	v_exp_f32_e32 v57, v50
	v_fma_f32 v50, s13, v58, -v125
	v_exp_f32_e32 v116, v50
	v_fma_f32 v50, s13, v59, -v125
	v_exp_f32_e32 v117, v50
	v_fma_f32 v50, s13, v60, -v125
	v_exp_f32_e32 v118, v50
	v_fma_f32 v50, s13, v61, -v125
	v_exp_f32_e32 v119, v50
	v_fma_f32 v50, s13, v62, -v125
	v_exp_f32_e32 v120, v50
	v_fma_f32 v50, s13, v63, -v125
	v_exp_f32_e32 v121, v50
	v_fma_f32 v50, s13, v64, -v125
	v_exp_f32_e32 v64, v50
	v_sub_f32_e32 v50, v124, v125
	v_exp_f32_e32 v124, v50
	v_fma_f32 v34, s13, v34, -v125
	v_exp_f32_e32 v50, v34
	v_fma_f32 v34, s13, v35, -v125
	v_exp_f32_e32 v35, v34
	v_fma_f32 v34, s13, v36, -v125
	v_exp_f32_e32 v36, v34
	v_fma_f32 v34, s13, v37, -v125
	v_exp_f32_e32 v51, v34
	v_fma_f32 v34, s13, v38, -v125
	v_exp_f32_e32 v52, v34
	v_fma_f32 v34, s13, v39, -v125
	v_exp_f32_e32 v53, v34
	v_fma_f32 v34, s13, v40, -v125
	v_exp_f32_e32 v54, v34
	v_fma_f32 v34, s13, v41, -v125
	v_exp_f32_e32 v55, v34
	v_fma_f32 v34, s13, v42, -v125
	v_exp_f32_e32 v37, v34
	v_fma_f32 v34, s13, v43, -v125
	v_exp_f32_e32 v38, v34
	v_fma_f32 v34, s13, v44, -v125
	v_exp_f32_e32 v39, v34
	v_fma_f32 v34, s13, v45, -v125
	v_exp_f32_e32 v40, v34
	v_fma_f32 v34, s13, v46, -v125
	v_exp_f32_e32 v41, v34
	v_fma_f32 v34, s13, v47, -v125
	v_exp_f32_e32 v42, v34
	v_fma_f32 v34, s13, v48, -v125
	v_exp_f32_e32 v43, v34
	v_fma_f32 v34, s13, v49, -v125
	v_exp_f32_e32 v44, v34
	v_add_f32_e32 v34, v65, v85
	v_add_f32_e32 v34, v123, v34
	v_add_f32_e32 v34, v126, v34
	v_add_f32_e32 v34, v127, v34
	v_add_f32_e32 v34, v94, v34
	v_add_f32_e32 v34, v56, v34
	v_add_f32_e32 v34, v57, v34
	v_add_f32_e32 v34, v116, v34
	v_add_f32_e32 v34, v117, v34
	v_add_f32_e32 v34, v118, v34
	v_add_f32_e32 v34, v119, v34
	v_add_f32_e32 v34, v120, v34
	v_add_f32_e32 v34, v121, v34
	v_add_f32_e32 v34, v64, v34
	v_add_f32_e32 v34, v124, v34
	v_add_f32_e32 v34, v50, v34
	v_add_f32_e32 v34, v35, v34
	v_add_f32_e32 v34, v36, v34
	v_add_f32_e32 v34, v51, v34
	v_add_f32_e32 v34, v52, v34
	v_add_f32_e32 v34, v53, v34
	v_add_f32_e32 v34, v54, v34
	v_add_f32_e32 v45, v55, v34
	s_setprio 0
	v_fma_f32 v34, s13, v122, -v125
	v_exp_f32_e32 v34, v34
	s_waitcnt lgkmcnt(0)
	s_barrier
	v_cvt_pk_bf16_f32 v49, v56, v57
	v_cvt_pk_bf16_f32 v48, v127, v94
	v_cvt_pk_bf16_f32 v47, v123, v126
	v_cvt_pk_bf16_f32 v46, v65, v85
	ds_read_b128 v[56:59], v101
	s_setprio 3
	v_pk_mul_f32 v[32:33], v[32:33], v[34:35] op_sel_hi:[1,0]
	v_pk_mul_f32 v[30:31], v[30:31], v[34:35] op_sel_hi:[1,0]
	v_pk_mul_f32 v[28:29], v[28:29], v[34:35] op_sel_hi:[1,0]
	v_pk_mul_f32 v[26:27], v[26:27], v[34:35] op_sel_hi:[1,0]
	v_pk_mul_f32 v[24:25], v[24:25], v[34:35] op_sel_hi:[1,0]
	v_pk_mul_f32 v[22:23], v[22:23], v[34:35] op_sel_hi:[1,0]
	v_pk_mul_f32 v[20:21], v[20:21], v[34:35] op_sel_hi:[1,0]
	v_pk_mul_f32 v[18:19], v[18:19], v[34:35] op_sel_hi:[1,0]
	ds_read_b128 v[60:63], v102
	s_waitcnt lgkmcnt(1)
	v_mfma_f32_32x32x16_bf16 v[18:33], v[56:59], v[46:49], v[18:33]
	v_mul_f32_e64 v16, v16, v34
	v_mul_f32_e64 v17, v17, v34
	v_mul_f32_e64 v14, v14, v34
	v_mul_f32_e64 v15, v15, v34
	v_mul_f32_e64 v12, v12, v34
	v_mul_f32_e64 v13, v13, v34
	v_pk_mul_f32 v[10:11], v[10:11], v[34:35] op_sel_hi:[1,0]
	v_pk_mul_f32 v[8:9], v[8:9], v[34:35] op_sel_hi:[1,0]
	v_pk_mul_f32 v[6:7], v[6:7], v[34:35] op_sel_hi:[1,0]
	v_pk_mul_f32 v[4:5], v[4:5], v[34:35] op_sel_hi:[1,0]
	v_pk_mul_f32 v[2:3], v[2:3], v[34:35] op_sel_hi:[1,0]
	ds_read_b128 v[56:59], v103
	s_waitcnt lgkmcnt(1)
	v_mfma_f32_32x32x16_bf16 v[2:17], v[60:63], v[46:49], v[2:17]
	v_add_f32_e32 v45, v37, v45
	v_add_f32_e32 v45, v38, v45
	v_cvt_pk_bf16_f32 v63, v64, v124
	v_cvt_pk_bf16_f32 v62, v120, v121
	v_cvt_pk_bf16_f32 v61, v118, v119
	v_cvt_pk_bf16_f32 v60, v116, v117
	ds_read_b128 v[122:125], v104
	s_waitcnt lgkmcnt(1)
	v_mfma_f32_32x32x16_bf16 v[18:33], v[56:59], v[60:63], v[18:33]
	v_add_f32_e32 v45, v39, v45
	v_add_f32_e32 v45, v40, v45
	v_add_f32_e32 v45, v41, v45
	v_add_f32_e32 v45, v42, v45
	v_add_f32_e32 v45, v43, v45
	v_add_f32_e32 v45, v44, v45
	ds_bpermute_b32 v46, v100, v45
	s_waitcnt lgkmcnt(1)
	v_mfma_f32_32x32x16_bf16 v[2:17], v[122:125], v[60:63], v[2:17]
	s_setprio 1
	s_waitcnt vmcnt(0)
	v_perm_b32 v47, v90, v92, s16
	v_perm_b32 v48, v90, v92, s34
	v_perm_b32 v49, v91, v93, s16
	v_perm_b32 v56, v91, v93, s34
	ds_write2_b32 v88, v47, v48 offset1:4
	s_add_i32 s40, s40, 1
	s_cmp_ge_i32 s40, s30
	ds_write2_b32 v88, v49, v56 offset0:8 offset1:12
	s_cbranch_scc1 .Lloop_exit
	v_readfirstlane_b32 s0, v0
	s_lshr_b32 s8, s0, 6
	s_add_i32 s0, s8, s41
	v_add_u32_e32 v47, s0, v95
	v_mad_u64_u32 v[84:85], s[0:1], v47, s15, v[82:83]
	s_barrier
	s_mul_i32 s0, s8, 0x410
	s_addk_i32 s0, 0x1100
	s_mov_b32 m0, s0
	v_lshlrev_b32_e32 v47, 1, v84
	buffer_load_dwordx4 v47, s[36:39], 0 offen lds
	s_mov_b32 s14, s41
.Lloop_exit:
	s_waitcnt lgkmcnt(0)
	s_barrier
	ds_read_b128 v[56:59], v105
	s_setprio 3
	v_cvt_pk_bf16_f32 v55, v54, v55
	v_cvt_pk_bf16_f32 v54, v52, v53
	v_cvt_pk_bf16_f32 v53, v36, v51
	v_cvt_pk_bf16_f32 v52, v50, v35
	ds_read_b128 v[48:51], v106
	s_waitcnt lgkmcnt(1)
	v_mfma_f32_32x32x16_bf16 v[18:33], v[56:59], v[52:55], v[18:33]
	s_waitcnt lgkmcnt(0)
	v_mfma_f32_32x32x16_bf16 v[2:17], v[48:51], v[52:55], v[2:17]
	ds_read_b128 v[48:51], v107
	v_cvt_pk_bf16_f32 v43, v43, v44
	v_cvt_pk_bf16_f32 v42, v41, v42
	v_cvt_pk_bf16_f32 v41, v39, v40
	v_cvt_pk_bf16_f32 v40, v37, v38
	ds_read_b128 v[36:39], v108
	s_waitcnt lgkmcnt(1)
	v_mfma_f32_32x32x16_bf16 v[18:33], v[48:51], v[40:43], v[18:33]
	v_add_f32_e32 v35, v45, v46
	v_fmac_f32_e32 v35, v97, v34
	v_add_u32_e32 v110, s25, v110
	s_cmp_lg_u32 s24, s40
	s_waitcnt lgkmcnt(0)
	v_mfma_f32_32x32x16_bf16 v[2:17], v[36:39], v[40:43], v[2:17]
	s_setprio 0
	s_cbranch_scc0 .Lloop_done
	v_mov_b32_e32 v122, v89
	v_mov_b32_e32 v97, v35
	s_branch .Lloop_reinit
	s_mov_b64 vcc, exec
	s_cbranch_execnz .Lepilogue_store
	s_branch .Lendpgm
.Lloop_done:
	v_log_f32_e32 v34, v35
	v_mul_f32_e32 v36, s13, v89
	s_mov_b32 s0, 0x3f317217
	v_cvt_f64_f32_e32 v[36:37], v36
	v_mul_f32_e32 v38, 0x3f317217, v34
	v_fma_f32 v38, v34, s0, -v38
	v_fmamk_f32 v38, v34, 0x3377d1cf, v38
	v_fmac_f32_e32 v38, 0x3f317217, v34
	s_mov_b32 s0, 0x7f800000
	v_cmp_lt_f32_e64 vcc, |v34|, s0
	s_nop 1
	v_cndmask_b32_e32 v34, v34, v38, vcc
	v_cvt_f64_f32_e32 v[38:39], v34
	s_mov_b32 s0, 0x3f1ff27
	s_mov_b32 s1, 0x3fe62e43
	v_fmac_f64_e32 v[38:39], s[0:1], v[36:37]
	v_cvt_f32_f64_e32 v34, v[38:39]
	v_readfirstlane_b32 s0, v0
	s_lshr_b32 s0, s0, 1
	s_and_b32 s0, s0, 0x7fffffe0
	v_or_b32_e32 v36, s0, v1
	v_add_u32_e32 v36, s3, v36
	s_lshl_b32 s22, s28, 2
	s_mov_b32 s23, 0x20000
	v_bfrev_b32_e32 v37, 1
	v_cmp_gt_i32_e32 vcc, s28, v36
	s_nop 1
	v_cndmask_b32_e64 v37, v37, 0, vcc
	v_lshl_add_u32 v36, v36, 2, v37
	buffer_store_dword v34, v36, s[20:23], 0 offen
	v_div_scale_f32 v34, s[0:1], v35, v35, 1.0
	v_rcp_f32_e32 v36, v34
	v_div_scale_f32 v37, vcc, 1.0, v35, 1.0
	s_setreg_imm32_b32 hwreg(HW_REG_MODE, 4, 2), 3
	v_fma_f32 v38, -v34, v36, 1.0
	v_fmac_f32_e32 v36, v38, v36
	v_mul_f32_e32 v38, v37, v36
	v_fma_f32 v39, -v34, v38, v37
	v_fmac_f32_e32 v38, v39, v36
	v_fma_f32 v34, -v34, v38, v37
	s_setreg_imm32_b32 hwreg(HW_REG_MODE, 4, 2), 0
	v_div_fmas_f32 v34, v34, v36, v38
	v_div_fixup_f32 v34, v34, v35, 1.0
	v_cmp_neq_f32_e32 vcc, 0, v35
	s_nop 1
	v_cndmask_b32_e32 v34, 0, v34, vcc
	v_mul_f32_e32 v35, v34, v18
	v_mul_f32_e32 v36, v34, v19
	v_pk_mul_f32 v[18:19], v[34:35], v[20:21] op_sel_hi:[0,1]
	v_mul_f32_e32 v37, v34, v22
	v_mul_f32_e32 v38, v34, v23
	v_pk_mul_f32 v[20:21], v[34:35], v[24:25] op_sel_hi:[0,1]
	v_mul_f32_e32 v39, v34, v26
	v_mul_f32_e32 v40, v34, v27
	v_pk_mul_f32 v[22:23], v[34:35], v[28:29] op_sel_hi:[0,1]
	v_mul_f32_e32 v41, v34, v30
	v_mul_f32_e32 v42, v34, v31
	v_pk_mul_f32 v[24:25], v[34:35], v[32:33] op_sel_hi:[0,1]
	v_mul_f32_e32 v43, v34, v2
	v_mul_f32_e32 v3, v34, v3
	v_pk_mul_f32 v[26:27], v[34:35], v[4:5] op_sel_hi:[0,1]
	v_mul_f32_e32 v5, v34, v6
	v_mul_f32_e32 v7, v34, v7
	v_pk_mul_f32 v[28:29], v[34:35], v[8:9] op_sel_hi:[0,1]
	v_mul_f32_e32 v44, v34, v10
	v_mul_f32_e32 v45, v34, v11
	v_pk_mul_f32 v[30:31], v[34:35], v[12:13] op_sel_hi:[0,1]
	v_mul_f32_e32 v46, v34, v14
	v_mul_f32_e32 v47, v34, v15
	v_pk_mul_f32 v[32:33], v[34:35], v[16:17] op_sel_hi:[0,1]
	v_cvt_pk_bf16_f32 v2, v35, s0
	v_cvt_pk_bf16_f32 v10, v36, s0
	v_cvt_pk_bf16_f32 v11, v18, v19
	v_cvt_pk_bf16_f32 v4, v37, s0
	v_cvt_pk_bf16_f32 v12, v38, s0
	v_cvt_pk_bf16_f32 v17, v20, v21
	v_cvt_pk_bf16_f32 v6, v39, s0
	v_cvt_pk_bf16_f32 v14, v40, s0
	v_cvt_pk_bf16_f32 v15, v22, v23
	v_cvt_pk_bf16_f32 v8, v41, s0
	v_cvt_pk_bf16_f32 v22, v42, s0
	v_cvt_pk_bf16_f32 v13, v24, v25
	v_cvt_pk_bf16_f32 v18, v43, s0
	v_cvt_pk_bf16_f32 v23, v3, s0
	v_cvt_pk_bf16_f32 v9, v26, v27
	v_cvt_pk_bf16_f32 v19, v5, s0
	v_cvt_pk_bf16_f32 v24, v7, s0
	v_cvt_pk_bf16_f32 v7, v28, v29
	v_cvt_pk_bf16_f32 v20, v44, s0
	v_cvt_pk_bf16_f32 v25, v45, s0
	v_cvt_pk_bf16_f32 v5, v30, v31
	v_cvt_pk_bf16_f32 v21, v46, s0
	v_cvt_pk_bf16_f32 v26, v47, s0
	v_cvt_pk_bf16_f32 v3, v32, v33
	s_mov_b64 vcc, 0
	s_branch .Lendpgm
.Lepilogue_store:
	s_waitcnt vmcnt(0)
	v_mul_f32_e32 v2, s13, v87
	v_readfirstlane_b32 s0, v0
	s_lshr_b32 s0, s0, 1
	s_and_b32 s0, s0, 0x7fffffe0
	v_or_b32_e32 v3, s0, v1
	v_add_u32_e32 v3, s3, v3
	s_lshl_b32 s22, s28, 2
	s_mov_b32 s23, 0x20000
	v_bfrev_b32_e32 v4, 1
	v_cmp_gt_i32_e32 vcc, s28, v3
	s_nop 1
	v_cndmask_b32_e64 v4, v4, 0, vcc
	v_lshl_add_u32 v3, v3, 2, v4
	buffer_store_dword v2, v3, s[20:23], 0 offen
	v_mov_b32_e32 v11, 0
	v_mov_b32_e32 v2, 0
	v_mov_b32_e32 v10, 0
	v_mov_b32_e32 v4, 0
	v_mov_b32_e32 v12, 0
	v_mov_b32_e32 v6, 0
	v_mov_b32_e32 v14, 0
	v_mov_b32_e32 v8, 0
	v_mov_b32_e32 v22, 0
	v_mov_b32_e32 v18, 0
	v_mov_b32_e32 v23, 0
	v_mov_b32_e32 v19, 0
	v_mov_b32_e32 v24, 0
	v_mov_b32_e32 v20, 0
	v_mov_b32_e32 v25, 0
	v_mov_b32_e32 v21, 0
	v_mov_b32_e32 v26, 0
	v_mov_b32_e32 v17, 0
	v_mov_b32_e32 v15, 0
	v_mov_b32_e32 v13, 0
	v_mov_b32_e32 v9, 0
	v_mov_b32_e32 v7, 0
	v_mov_b32_e32 v5, 0
	v_mov_b32_e32 v3, 0
.Lendpgm:
	s_mov_b64 s[8:9], exec
	s_sub_i32 s0, s6, s7
	s_lshl_b32 s10, s0, 6
	s_mul_hi_i32 s1, s5, s17
	s_mul_i32 s5, s5, s17
	s_add_u32 s0, s5, s33
	s_addc_u32 s1, s1, s50
	v_mov_b64_e32 v[28:29], 0x7fffffff
	v_cmp_lt_i64_e32 vcc, s[0:1], v[28:29]
	s_and_b64 s[6:7], vcc, exec
	s_cselect_b32 s6, s0, 0x7fffffff
	s_mul_hi_i32 s1, s49, s2
	s_mul_i32 s0, s49, s2
	s_lshl_b64 s[0:1], s[0:1], 1
	s_add_u32 s2, s26, s0
	s_addc_u32 s5, s27, s1
	s_mul_hi_i32 s1, s35, s4
	s_mul_i32 s0, s35, s4
	s_lshl_b64 s[0:1], s[0:1], 1
	s_add_u32 s4, s2, s0
	s_addc_u32 s5, s5, s1
	s_mov_b32 s0, 0x5040100
	v_perm_b32 v10, v10, v2, s0
	v_perm_b32 v16, v12, v4, s0
	v_perm_b32 v14, v14, v6, s0
	v_perm_b32 v12, v22, v8, s0
	v_perm_b32 v8, v23, v18, s0
	v_perm_b32 v6, v24, v19, s0
	v_perm_b32 v4, v25, v20, s0
	v_perm_b32 v2, v26, v21, s0
	v_readfirstlane_b32 s0, v0
	v_lshrrev_b32_e32 v0, 3, v83
	s_lshr_b32 s0, s0, 1
	s_and_b32 s0, s0, 0x7fffffe0
	v_or_b32_e32 v1, s0, v1
	v_add_u32_e32 v1, s3, v1
	v_and_or_b32 v0, v0, 12, s10
	v_mul_lo_u32 v18, v1, s17
	v_cmp_gt_i32_e32 vcc, s31, v0
	v_cmp_gt_i32_e64 s[0:1], s28, v1
	s_lshl_b32 s6, s6, 1
	s_mov_b32 s7, 0x20000
	v_add_lshl_u32 v1, v18, v0, 1
	s_and_b64 s[2:3], vcc, s[0:1]
	v_cndmask_b32_e64 v18, 0, 1, s[2:3]
	v_cmpx_le_u32_e64 exec, 1, v18
	buffer_store_dwordx2 v[10:11], v1, s[4:7], 0 offen
	s_mov_b64 exec, s[8:9]
	v_add_u32_e32 v10, 8, v0
	v_cmp_gt_i32_e32 vcc, s31, v10
	v_add_u32_e32 v10, 16, v1
	s_and_b64 s[2:3], vcc, s[0:1]
	v_cndmask_b32_e64 v11, 0, 1, s[2:3]
	v_cmpx_le_u32_e64 exec, 1, v11
	buffer_store_dwordx2 v[16:17], v10, s[4:7], 0 offen
	s_mov_b64 exec, s[8:9]
	v_or_b32_e32 v10, 16, v0
	v_cmp_gt_i32_e32 vcc, s31, v10
	v_add_u32_e32 v10, 32, v1
	s_and_b64 s[2:3], vcc, s[0:1]
	v_cndmask_b32_e64 v11, 0, 1, s[2:3]
	v_cmpx_le_u32_e64 exec, 1, v11
	buffer_store_dwordx2 v[14:15], v10, s[4:7], 0 offen
	s_mov_b64 exec, s[8:9]
	v_add_u32_e32 v10, 24, v0
	v_cmp_gt_i32_e32 vcc, s31, v10
	v_add_u32_e32 v10, 48, v1
	s_and_b64 s[2:3], vcc, s[0:1]
	v_cndmask_b32_e64 v11, 0, 1, s[2:3]
	v_cmpx_le_u32_e64 exec, 1, v11
	buffer_store_dwordx2 v[12:13], v10, s[4:7], 0 offen
	s_mov_b64 exec, s[8:9]
	v_or_b32_e32 v10, 32, v0
	v_cmp_gt_i32_e32 vcc, s31, v10
	v_add_u32_e32 v10, 64, v1
	s_and_b64 s[2:3], vcc, s[0:1]
	v_cndmask_b32_e64 v11, 0, 1, s[2:3]
	v_cmpx_le_u32_e64 exec, 1, v11
	buffer_store_dwordx2 v[8:9], v10, s[4:7], 0 offen
	s_mov_b64 exec, s[8:9]
	v_add_u32_e32 v8, 40, v0
	v_cmp_gt_i32_e32 vcc, s31, v8
	v_add_u32_e32 v8, 0x50, v1
	s_and_b64 s[2:3], vcc, s[0:1]
	v_cndmask_b32_e64 v9, 0, 1, s[2:3]
	v_cmpx_le_u32_e64 exec, 1, v9
	buffer_store_dwordx2 v[6:7], v8, s[4:7], 0 offen
	s_mov_b64 exec, s[8:9]
	v_or_b32_e32 v6, 48, v0
	v_cmp_gt_i32_e32 vcc, s31, v6
	v_add_u32_e32 v6, 0x60, v1
	s_and_b64 s[2:3], vcc, s[0:1]
	v_cndmask_b32_e64 v7, 0, 1, s[2:3]
	v_cmpx_le_u32_e64 exec, 1, v7
	buffer_store_dwordx2 v[4:5], v6, s[4:7], 0 offen
	s_mov_b64 exec, s[8:9]
	v_add_u32_e32 v0, 56, v0
	v_cmp_gt_i32_e32 vcc, s31, v0
	v_add_u32_e32 v0, 0x70, v1
	s_and_b64 s[0:1], vcc, s[0:1]
	v_cndmask_b32_e64 v1, 0, 1, s[0:1]
	v_cmpx_le_u32_e64 exec, 1, v1
	buffer_store_dwordx2 v[2:3], v0, s[4:7], 0 offen
	s_mov_b64 exec, s[8:9]
	s_waitcnt vmcnt(0)
	s_endpgm
.Lloop_reinit:
	v_or_b32_e32 v116, 1, v98
	v_or_b32_e32 v117, 2, v98
	v_or_b32_e32 v118, 3, v98
	v_or_b32_e32 v119, 4, v98
	v_or_b32_e32 v120, 5, v98
	v_or_b32_e32 v121, 6, v98
	v_mov_b32_e32 v94, s11
	s_branch .Lloop_top
.Lfunc_end_fmha_fwd_d64_bf16_causal:
	.size fmha_fwd_d64_bf16_causal, .Lfunc_end_fmha_fwd_d64_bf16_causal - fmha_fwd_d64_bf16_causal

.rodata
.p2align 6
.amdhsa_kernel fmha_fwd_d64_bf16_causal
    .amdhsa_group_segment_fixed_size 13056
    .amdhsa_private_segment_fixed_size 0
    .amdhsa_kernarg_size 432
    .amdhsa_user_sgpr_kernarg_segment_ptr 1
    .amdhsa_system_sgpr_workgroup_id_x 1
    .amdhsa_system_sgpr_workgroup_id_y 1
    .amdhsa_system_sgpr_workgroup_id_z 1
    .amdhsa_next_free_vgpr 128
    .amdhsa_next_free_sgpr 67
    .amdhsa_accum_offset 128
    .amdhsa_float_denorm_mode_32 3
    .amdhsa_float_denorm_mode_16_64 3
.end_amdhsa_kernel

.amdgpu_metadata
---
amdhsa.kernels:
  - .agpr_count:     0
    .args:
      - .offset:         0
        .size:           176
        .value_kind:     by_value
      - .offset:         176
        .size:           4
        .value_kind:     hidden_block_count_x
      - .offset:         180
        .size:           4
        .value_kind:     hidden_block_count_y
      - .offset:         184
        .size:           4
        .value_kind:     hidden_block_count_z
      - .offset:         188
        .size:           2
        .value_kind:     hidden_group_size_x
      - .offset:         190
        .size:           2
        .value_kind:     hidden_group_size_y
      - .offset:         192
        .size:           2
        .value_kind:     hidden_group_size_z
      - .offset:         194
        .size:           2
        .value_kind:     hidden_remainder_x
      - .offset:         196
        .size:           2
        .value_kind:     hidden_remainder_y
      - .offset:         198
        .size:           2
        .value_kind:     hidden_remainder_z
      - .offset:         216
        .size:           8
        .value_kind:     hidden_global_offset_x
      - .offset:         224
        .size:           8
        .value_kind:     hidden_global_offset_y
      - .offset:         232
        .size:           8
        .value_kind:     hidden_global_offset_z
      - .offset:         240
        .size:           2
        .value_kind:     hidden_grid_dims
    .group_segment_fixed_size: 13056
    .kernarg_segment_align: 8
    .kernarg_segment_size: 432
    .max_flat_workgroup_size: 256
    .name:           fmha_fwd_d64_bf16_causal
    .private_segment_fixed_size: 0
    .sgpr_count:     67
    .sgpr_spill_count: 0
    .symbol:         fmha_fwd_d64_bf16_causal.kd
    .uses_dynamic_stack: false
    .vgpr_count:     128
    .vgpr_spill_count: 0
    .wavefront_size: 64
amdhsa.target:   amdgcn-amd-amdhsa--gfx950
amdhsa.version:
  - 1
  - 2
...
.end_amdgpu_metadata
