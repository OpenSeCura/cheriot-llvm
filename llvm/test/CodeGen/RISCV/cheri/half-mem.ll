; RUN: rm -rf %t && split-file %s %t
; RUN: llc -mtriple=riscv32 -target-abi=il32pc64 -mattr=+f,+zfhmin,+xcheri,+xcheripurecap \
; RUN:   -verify-machineinstrs -o - %t/f16.ll | FileCheck %t/f16.ll --check-prefix=CHECK-PURECAP
; RUN: llc -mtriple=riscv64 -target-abi=l64pc128 -mattr=+f,+zfhmin,+xcheri,+xcheripurecap \
; RUN:   -verify-machineinstrs -o - %t/f16.ll | FileCheck %t/f16.ll --check-prefix=CHECK-PURECAP
; RUN: llc -mtriple=riscv32 -target-abi=ilp32 -mattr=+f,+zfhmin,+xcheri,-xcheripurecap \
; RUN:   -verify-machineinstrs -o - %t/f16.ll | FileCheck %t/f16.ll --check-prefix=CHECK-HYBRID
; RUN: llc -mtriple=riscv64 -target-abi=lp64 -mattr=+f,+zfhmin,+xcheri,-xcheripurecap \
; RUN:   -verify-machineinstrs -o - %t/f16.ll | FileCheck %t/f16.ll --check-prefix=CHECK-HYBRID
; RUN: llc -mtriple=riscv32 -target-abi=il32pc64 -mattr=+f,+zfbfmin,+xcheri,+xcheripurecap \
; RUN:   -verify-machineinstrs -o - %t/bf16.ll | FileCheck %t/bf16.ll --check-prefix=CHECK-PURECAP
; RUN: llc -mtriple=riscv64 -target-abi=l64pc128 -mattr=+f,+zfbfmin,+xcheri,+xcheripurecap \
; RUN:   -verify-machineinstrs -o - %t/bf16.ll | FileCheck %t/bf16.ll --check-prefix=CHECK-PURECAP
; RUN: llc -mtriple=riscv32 -target-abi=ilp32 -mattr=+f,+zfbfmin,+xcheri,-xcheripurecap \
; RUN:   -verify-machineinstrs -o - %t/bf16.ll | FileCheck %t/bf16.ll --check-prefix=CHECK-HYBRID
; RUN: llc -mtriple=riscv64 -target-abi=lp64 -mattr=+f,+zfbfmin,+xcheri,-xcheripurecap \
; RUN:   -verify-machineinstrs -o - %t/bf16.ll | FileCheck %t/bf16.ll --check-prefix=CHECK-HYBRID

;--- f16.ll
; Pure-cap and hybrid addrspace(200) f16 loads/stores (tested with +zfhmin only).
define void @cap_f16(ptr addrspace(200) %src, ptr addrspace(200) %dst) nounwind {
; CHECK-PURECAP-LABEL: cap_f16:
; CHECK-PURECAP:       cflh {{f[a-z0-9]+}}, 0(a0)
; CHECK-PURECAP:       cflh {{f[a-z0-9]+}}, 12(a0)
; CHECK-PURECAP:       fcvt.s.h
; CHECK-PURECAP:       fcvt.s.h
; CHECK-PURECAP:       fadd.s
; CHECK-PURECAP:       fcvt.h.s
; CHECK-PURECAP:       cfsh {{f[a-z0-9]+}}, 0(a1)
; CHECK-PURECAP:       cfsh {{f[a-z0-9]+}}, 16(a1)
; CHECK-PURECAP:       cret
;
; CHECK-HYBRID-LABEL: cap_f16:
; CHECK-HYBRID-DAG:   lh.cap {{[a-z0-9]+}}, (a0)
; CHECK-HYBRID-DAG:   cincoffset {{[a-z0-9]+}}, a0, 12
; CHECK-HYBRID:       lh.cap {{[a-z0-9]+}}, ({{[a-z0-9]+}})
; CHECK-HYBRID:       fmv.h.x
; CHECK-HYBRID:       fmv.h.x
; CHECK-HYBRID:       fcvt.s.h
; CHECK-HYBRID:       fcvt.s.h
; CHECK-HYBRID:       fadd.s
; CHECK-HYBRID:       fcvt.h.s
; CHECK-HYBRID:       fmv.x.h [[ST:[a-z0-9]+]], {{f[a-z0-9]+}}
; CHECK-HYBRID-DAG:   sh.cap [[ST]], (a1)
; CHECK-HYBRID-DAG:   cincoffset [[DST1:[a-z0-9]+]], a1, 16
; CHECK-HYBRID:       sh.cap [[ST]], ([[DST1]])
; CHECK-HYBRID:       ret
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
  ret void
}

; DDC-relative (addrspace(0) in CapMode) and non-cap f16 loads/stores.
define void @ddc_f16(ptr %src, ptr %dst) nounwind {
; CHECK-PURECAP-LABEL: ddc_f16:
; CHECK-PURECAP:       lh.ddc [[LD:[a-z0-9]+]], (a0)
; CHECK-PURECAP:       fmv.h.x {{f[a-z0-9]+}}, [[LD]]
; CHECK-PURECAP:       fcvt.s.h
; CHECK-PURECAP:       fadd.s
; CHECK-PURECAP:       fcvt.h.s
; CHECK-PURECAP:       fmv.x.h [[ST:[a-z0-9]+]], {{f[a-z0-9]+}}
; CHECK-PURECAP:       sh.ddc [[ST]], (a1)
; CHECK-PURECAP:       cret
;
; CHECK-HYBRID-LABEL: ddc_f16:
; CHECK-HYBRID:       flh {{f[a-z0-9]+}}, 0(a0)
; CHECK-HYBRID:       fcvt.s.h
; CHECK-HYBRID:       fadd.s
; CHECK-HYBRID:       fcvt.h.s
; CHECK-HYBRID:       fsh {{f[a-z0-9]+}}, 0(a1)
; CHECK-HYBRID:       ret
entry:
  %a = load half, ptr %src, align 2
  %af = fpext half %a to float
  %sf = fadd float %af, 1.0
  %s = fptrunc float %sf to half
  store half %s, ptr %dst, align 2
  ret void
}

;--- bf16.ll
; Pure-cap and hybrid addrspace(200) bf16 loads/stores (tested with +zfbfmin only).
define void @cap_bf16(ptr addrspace(200) %src, ptr addrspace(200) %dst) nounwind {
; CHECK-PURECAP-LABEL: cap_bf16:
; CHECK-PURECAP:       cflh {{f[a-z0-9]+}}, 0(a0)
; CHECK-PURECAP:       cflh {{f[a-z0-9]+}}, 12(a0)
; CHECK-PURECAP:       fcvt.s.bf16
; CHECK-PURECAP:       fcvt.s.bf16
; CHECK-PURECAP:       fadd.s
; CHECK-PURECAP:       fcvt.bf16.s
; CHECK-PURECAP:       cfsh {{f[a-z0-9]+}}, 0(a1)
; CHECK-PURECAP:       cfsh {{f[a-z0-9]+}}, 16(a1)
; CHECK-PURECAP:       cret
;
; CHECK-HYBRID-LABEL: cap_bf16:
; CHECK-HYBRID-DAG:   lh.cap {{[a-z0-9]+}}, (a0)
; CHECK-HYBRID-DAG:   cincoffset {{[a-z0-9]+}}, a0, 12
; CHECK-HYBRID:       lh.cap {{[a-z0-9]+}}, ({{[a-z0-9]+}})
; CHECK-HYBRID:       fmv.h.x
; CHECK-HYBRID:       fmv.h.x
; CHECK-HYBRID:       fcvt.s.bf16
; CHECK-HYBRID:       fcvt.s.bf16
; CHECK-HYBRID:       fadd.s
; CHECK-HYBRID:       fcvt.bf16.s
; CHECK-HYBRID:       fmv.x.h [[ST:[a-z0-9]+]], {{f[a-z0-9]+}}
; CHECK-HYBRID-DAG:   sh.cap [[ST]], (a1)
; CHECK-HYBRID-DAG:   cincoffset [[DST1:[a-z0-9]+]], a1, 16
; CHECK-HYBRID:       sh.cap [[ST]], ([[DST1]])
; CHECK-HYBRID:       ret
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

; DDC-relative (addrspace(0) in CapMode) and non-cap bf16 loads/stores.
define void @ddc_bf16(ptr %src, ptr %dst) nounwind {
; CHECK-PURECAP-LABEL: ddc_bf16:
; CHECK-PURECAP:       lh.ddc [[LD:[a-z0-9]+]], (a0)
; CHECK-PURECAP:       fmv.h.x {{f[a-z0-9]+}}, [[LD]]
; CHECK-PURECAP:       fcvt.s.bf16
; CHECK-PURECAP:       fadd.s
; CHECK-PURECAP:       fcvt.bf16.s
; CHECK-PURECAP:       fmv.x.h [[ST:[a-z0-9]+]], {{f[a-z0-9]+}}
; CHECK-PURECAP:       sh.ddc [[ST]], (a1)
; CHECK-PURECAP:       cret
;
; CHECK-HYBRID-LABEL: ddc_bf16:
; CHECK-HYBRID:       flh {{f[a-z0-9]+}}, 0(a0)
; CHECK-HYBRID:       fcvt.s.bf16
; CHECK-HYBRID:       fadd.s
; CHECK-HYBRID:       fcvt.bf16.s
; CHECK-HYBRID:       fsh {{f[a-z0-9]+}}, 0(a1)
; CHECK-HYBRID:       ret
entry:
  %a = load bfloat, ptr %src, align 2
  %af = fpext bfloat %a to float
  %sf = fadd float %af, 1.0
  %s = fptrunc float %sf to bfloat
  store bfloat %s, ptr %dst, align 2
  ret void
}
