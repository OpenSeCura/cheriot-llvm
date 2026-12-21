; RUN: rm -rf %t && split-file %s %t
; RUN: llc -mtriple=riscv32-unknown-unknown \
; RUN:   -mattr=+e,+m,+f,+c,+zve32f,+zfbfmin,+zvfbfmin,+zvfbfwma,+xcheriot \
; RUN:   -target-abi=cheriot-baremetal -verify-machineinstrs -o - %t/bf16.ll \
; RUN:   | FileCheck %t/bf16.ll --check-prefix=CHECK-BF16 \
; RUN:     --implicit-check-not="{{[[:space:]]}}(flh|fsh){{[[:space:]]}}"
; RUN: llc -mtriple=riscv32-unknown-unknown \
; RUN:   -mattr=+e,+m,+f,+c,+zfhmin,+xcheriot \
; RUN:   -target-abi=cheriot-baremetal -verify-machineinstrs -o - %t/f16.ll \
; RUN:   | FileCheck %t/f16.ll --check-prefix=CHECK-F16 \
; RUN:     --implicit-check-not="{{[[:space:]]}}(flh|fsh){{[[:space:]]}}"
; RUN: llc -mtriple=riscv32-unknown-unknown \
; RUN:   -mattr=+e,+m,+f,+c,+zve32f,+zvfbfmin,+xcheriot \
; RUN:   -target-abi=cheriot-baremetal -verify-machineinstrs -o - %t/zvfbfmin.ll \
; RUN:   | FileCheck %t/zvfbfmin.ll --check-prefix=CHECK-ZVFBFMIN \
; RUN:     --implicit-check-not="{{[[:space:]]}}(c?flh|c?fsh|fcvt\.(s\.bf16|bf16\.s)|fmv\.(h\.x|x\.h))"

;--- bf16.ll
target datalayout = "e-m:e-pf200:64:64:64:32-p:32:32-i64:64-n32-S128-A200-P200-G200"

declare void @clobber() addrspace(200)
declare <vscale x 16 x float> @llvm.riscv.vfwmaccbf16.nxv16f32.bf16.nxv16bf16.i32(<vscale x 16 x float>, bfloat, <vscale x 16 x bfloat>, i32, i32, i32)

; Scalar bf16 loads and stores emit pure-cap cflh/cfsh (0 and non-0 offsets).
define void @load_store_bf16(ptr addrspace(200) %src, ptr addrspace(200) %dst) addrspace(200) nounwind {
; CHECK-BF16-LABEL: load_store_bf16:
; CHECK-BF16:       cflh {{f[a-z0-9]+}}, 0(a0)
; CHECK-BF16:       cflh {{f[a-z0-9]+}}, 12(a0)
; CHECK-BF16:       fcvt.s.bf16
; CHECK-BF16:       fcvt.s.bf16
; CHECK-BF16:       fadd.s
; CHECK-BF16:       fcvt.bf16.s
; CHECK-BF16:       cfsh {{f[a-z0-9]+}}, 0(a1)
; CHECK-BF16:       cfsh {{f[a-z0-9]+}}, 16(a1)
entry:
  %a = load bfloat, ptr addrspace(200) %src, align 2
  %p1 = getelementptr bfloat, ptr addrspace(200) %src, i32 6
  %b = load bfloat, ptr addrspace(200) %p1, align 2
  %af = fpext bfloat %a to float
  %bf = fpext bfloat %b to float
  %sf = fadd float %af, %bf
  %s = fptrunc float %sf to bfloat
  store bfloat %s, ptr addrspace(200) %dst, align 2
  %d1 = getelementptr bfloat, ptr addrspace(200) %dst, i32 8
  store bfloat %s, ptr addrspace(200) %d1, align 2
  ret void
}

; Select_FPR16 remains active in IsCapMode.
define bfloat @select_bf16(i32 %cond, ptr addrspace(200) %pa, float %x) addrspace(200) nounwind {
; CHECK-BF16-LABEL: select_bf16:
; CHECK-BF16:       cflh
; CHECK-BF16:       bnez
; CHECK-BF16:       fcvt.s.bf16
; CHECK-BF16:       fadd.s
; CHECK-BF16:       fcvt.bf16.s
; CHECK-BF16:       fmv.x.h a0,
; CHECK-BF16:       ct.cret
entry:
  %a = load bfloat, ptr addrspace(200) %pa, align 2
  %af = fpext bfloat %a to float
  %sf = fadd float %af, %x
  %s = fptrunc float %sf to bfloat
  %cmp = icmp ne i32 %cond, 0
  %r = select i1 %cmp, bfloat %a, bfloat %s
  ret bfloat %r
}

; Unaligned bf16 load/store under strict alignment lower through a 2-byte csp slot.
define void @unaligned_bf16(ptr addrspace(200) %src, ptr addrspace(200) %dst) addrspace(200) nounwind {
; CHECK-BF16-LABEL: unaligned_bf16:
; CHECK-BF16:       ct.clb
; CHECK-BF16:       ct.clbu
; CHECK-BF16:       cflh {{f[a-z0-9]+}}, {{[0-9]+}}(sp)
; CHECK-BF16:       fcvt.s.bf16
; CHECK-BF16:       fadd.s
; CHECK-BF16:       fcvt.bf16.s
; CHECK-BF16:       cfsh {{f[a-z0-9]+}}, {{[0-9]+}}(sp)
; CHECK-BF16:       ct.csb
; CHECK-BF16:       ct.csb
; CHECK-BF16:       ct.cret
entry:
  %a = load bfloat, ptr addrspace(200) %src, align 1
  %af = fpext bfloat %a to float
  %sf = fadd float %af, 1.0
  %s = fptrunc float %sf to bfloat
  store bfloat %s, ptr addrspace(200) %dst, align 1
  ret void
}

; Forced FPR16 spill across a call uses pure-cap cfsh/cflh against csp.
define float @spill_bf16(float %x) addrspace(200) nounwind {
; CHECK-BF16-LABEL: spill_bf16:
; CHECK-BF16:       fcvt.bf16.s
; CHECK-BF16:       cfsh {{f[a-z0-9]+}}, [[OFF:[0-9]+]](sp) # 2-byte Folded Spill
; CHECK-BF16:       ct.ccall clobber
; CHECK-BF16:       cflh {{f[a-z0-9]+}}, [[OFF]](sp) # 2-byte Folded Reload
; CHECK-BF16:       fcvt.s.bf16
; CHECK-BF16:       ct.cret
entry:
  %b = fptrunc float %x to bfloat
  call void @clobber()
  %r = fpext bfloat %b to float
  ret float %r
}

; Pure-cap cflh directly feeds vfwmaccbf16.vf.
define <vscale x 16 x float> @cflh_vfwmaccbf16(<vscale x 16 x float> %acc, ptr addrspace(200) %pa, <vscale x 16 x bfloat> %vb, i32 %vl) addrspace(200) nounwind {
; CHECK-BF16-LABEL: cflh_vfwmaccbf16:
; CHECK-BF16:       cflh [[FREG:f[a-z0-9]+]], 0(a0)
; CHECK-BF16:       vfwmaccbf16.vf {{v[0-9]+}}, [[FREG]], {{v[0-9]+}}
; CHECK-BF16:       ct.cret
entry:
  %a = load bfloat, ptr addrspace(200) %pa, align 2
  %r = call <vscale x 16 x float> @llvm.riscv.vfwmaccbf16.nxv16f32.bf16.nxv16bf16.i32(<vscale x 16 x float> %acc, bfloat %a, <vscale x 16 x bfloat> %vb, i32 7, i32 %vl, i32 3)
  ret <vscale x 16 x float> %r
}

;--- f16.ll
target datalayout = "e-m:e-pf200:64:64:64:32-p:32:32-i64:64-n32-S128-A200-P200-G200"

declare void @clobber() addrspace(200)

; Pure-cap f16 load, store, and Select_FPR16 under +zfhmin (without +zfbfmin).
define half @load_store_select_f16(ptr addrspace(200) %src, ptr addrspace(200) %dst, i32 %cond) addrspace(200) nounwind {
; CHECK-F16-LABEL: load_store_select_f16:
; CHECK-F16:       cflh {{f[a-z0-9]+}}, 0(a0)
; CHECK-F16:       cflh {{f[a-z0-9]+}}, 12(a0)
; CHECK-F16:       fcvt.s.h
; CHECK-F16:       fcvt.h.s
; CHECK-F16:       cfsh {{f[a-z0-9]+}}, 0(a1)
; CHECK-F16:       cfsh {{f[a-z0-9]+}}, 16(a1)
; CHECK-F16:       bnez
; CHECK-F16:       fmv.s
; CHECK-F16:       fmv.x.h a0,
; CHECK-F16:       ct.cret
entry:
  %a = load half, ptr addrspace(200) %src, align 2
  %p1 = getelementptr half, ptr addrspace(200) %src, i32 6
  %b = load half, ptr addrspace(200) %p1, align 2
  %af = fpext half %a to float
  %bf = fpext half %b to float
  %sf = fadd float %af, %bf
  %s = fptrunc float %sf to half
  store half %s, ptr addrspace(200) %dst, align 2
  %d1 = getelementptr half, ptr addrspace(200) %dst, i32 8
  store half %s, ptr addrspace(200) %d1, align 2
  %cmp = icmp ne i32 %cond, 0
  %r = select i1 %cmp, half %a, half %s
  ret half %r
}

; Unaligned f16 load/store and forced FPR16 call spill under +zfhmin.
define void @unaligned_and_spill_f16(ptr addrspace(200) %src, ptr addrspace(200) %dst) addrspace(200) nounwind {
; CHECK-F16-LABEL: unaligned_and_spill_f16:
; CHECK-F16:       ct.clb
; CHECK-F16:       ct.clbu
; CHECK-F16:       cflh {{f[a-z0-9]+}}, {{[0-9]+}}(sp)
; CHECK-F16:       cfsh {{f[a-z0-9]+}}, [[SPILL:[0-9]+]](sp) # 2-byte Folded Spill
; CHECK-F16:       ct.ccall clobber
; CHECK-F16:       cflh {{f[a-z0-9]+}}, [[SPILL]](sp) # 2-byte Folded Reload
; CHECK-F16:       fcvt.s.h
; CHECK-F16:       fadd.s
; CHECK-F16:       fcvt.h.s
; CHECK-F16:       cfsh {{f[a-z0-9]+}}, {{[0-9]+}}(sp)
; CHECK-F16:       ct.csb
; CHECK-F16:       ct.csb
; CHECK-F16:       ct.cret
entry:
  %v = load half, ptr addrspace(200) %src, align 1
  call void @clobber()
  %f = fpext half %v to float
  %sf = fadd float %f, 1.0
  %s = fptrunc float %sf to half
  store half %s, ptr addrspace(200) %dst, align 1
  ret void
}

;--- zvfbfmin.ll
target datalayout = "e-m:e-pf200:64:64:64:32-p:32:32-i64:64-n32-S128-A200-P200-G200"

declare <vscale x 16 x bfloat> @llvm.riscv.vle.nxv16bf16.p200.i32(<vscale x 16 x bfloat>, ptr addrspace(200), i32)
declare void @llvm.riscv.vse.nxv16bf16.p200.i32(<vscale x 16 x bfloat>, ptr addrspace(200), i32)
declare <vscale x 16 x float> @llvm.riscv.vfwcvtbf16.f.f.v.nxv16f32.nxv16bf16.i32(<vscale x 16 x float>, <vscale x 16 x bfloat>, i32)
declare <vscale x 16 x bfloat> @llvm.riscv.vfncvtbf16.f.f.w.nxv16bf16.nxv16f32.i32(<vscale x 16 x bfloat>, <vscale x 16 x float>, i32, i32)

; Zvfbfmin-only vector pipeline (without +zfbfmin/+zvfbfwma) emits zero scalar Zfbfmin ops.
define void @zvfbfmin_only_vec(ptr addrspace(200) %src, ptr addrspace(200) %dst, i32 %vl) addrspace(200) nounwind {
; CHECK-ZVFBFMIN-LABEL: zvfbfmin_only_vec:
; CHECK-ZVFBFMIN:       vle16.v
; CHECK-ZVFBFMIN:       vfwcvtbf16.f.f.v
; CHECK-ZVFBFMIN:       vfncvtbf16.f.f.w
; CHECK-ZVFBFMIN:       vse16.v
; CHECK-ZVFBFMIN:       ct.cret
entry:
  %v = call <vscale x 16 x bfloat> @llvm.riscv.vle.nxv16bf16.p200.i32(<vscale x 16 x bfloat> poison, ptr addrspace(200) %src, i32 %vl)
  %w = call <vscale x 16 x float> @llvm.riscv.vfwcvtbf16.f.f.v.nxv16f32.nxv16bf16.i32(<vscale x 16 x float> poison, <vscale x 16 x bfloat> %v, i32 %vl)
  %n = call <vscale x 16 x bfloat> @llvm.riscv.vfncvtbf16.f.f.w.nxv16bf16.nxv16f32.i32(<vscale x 16 x bfloat> poison, <vscale x 16 x float> %w, i32 7, i32 %vl)
  call void @llvm.riscv.vse.nxv16bf16.p200.i32(<vscale x 16 x bfloat> %n, ptr addrspace(200) %dst, i32 %vl)
  ret void
}
