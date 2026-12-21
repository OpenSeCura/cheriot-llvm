# RUN: split-file %s %t

# RUN: llvm-mc -triple=riscv32 -mattr=+zvtbase,+zvt8e,+zvt16e,+zvt64e,+zvti8i32mm,+zvtf32f32mm,+zvtf16f32mm -show-encoding < %t/main.s \
# RUN:     | FileCheck %t/main.s --check-prefixes=CHECK-ASM,CHECK-INST
# RUN: llvm-mc -triple=riscv64 -mattr=+zvtbase,+zvt8e,+zvt16e,+zvt64e,+zvti8i32mm,+zvtf32f32mm,+zvtf16f32mm -show-encoding < %t/main.s \
# RUN:     | FileCheck %t/main.s --check-prefixes=CHECK-ASM,CHECK-INST
# RUN: llvm-mc -filetype=obj -triple=riscv32 -mattr=+zvtbase,+zvt8e,+zvt16e,+zvt64e,+zvti8i32mm,+zvtf32f32mm,+zvtf16f32mm < %t/main.s \
# RUN:     | llvm-objdump --mattr=+zvtbase,+zvt8e,+zvt16e,+zvt64e,+zvti8i32mm,+zvtf32f32mm,+zvtf16f32mm --no-print-imm-hex -d - \
# RUN:     | FileCheck %t/main.s --check-prefix=CHECK-INST
# RUN: llvm-mc -filetype=obj -triple=riscv64 -mattr=+zvtbase,+zvt8e,+zvt16e,+zvt64e,+zvti8i32mm,+zvtf32f32mm,+zvtf16f32mm < %t/main.s \
# RUN:     | llvm-objdump --mattr=+zvtbase,+zvt8e,+zvt16e,+zvt64e,+zvti8i32mm,+zvtf32f32mm,+zvtf16f32mm --no-print-imm-hex -d - \
# RUN:     | FileCheck %t/main.s --check-prefix=CHECK-INST

## Alternate matmul sub-extensions (zvti16i32mm, zvtf8f32mm) also enable all matmul ops.
# RUN: llvm-mc -triple=riscv32 -mattr=+zvtbase,+zvt8e,+zvt16e,+zvt64e,+zvti16i32mm,+zvtf8f32mm -show-encoding < %t/main.s \
# RUN:     | FileCheck %t/main.s --check-prefixes=CHECK-ASM,CHECK-INST
# RUN: llvm-mc -filetype=obj -triple=riscv64 -mattr=+zvtbase,+zvt8e,+zvt16e,+zvt64e,+zvti16i32mm,+zvtf8f32mm < %t/main.s \
# RUN:     | llvm-objdump --mattr=+zvtbase,+zvt8e,+zvt16e,+zvt64e,+zvti16i32mm,+zvtf8f32mm --no-print-imm-hex -d - \
# RUN:     | FileCheck %t/main.s --check-prefix=CHECK-INST

## Without Zvtbase, raw CSR 0xC23 remains numeric in both assembly and disassembly.
# RUN: llvm-mc -triple=riscv32 -mattr=+zve32f -show-encoding < %t/csr_raw.s \
# RUN:     | FileCheck %t/csr_raw.s --check-prefix=CHECK-RAW-ASM
# RUN: llvm-mc -filetype=obj -triple=riscv32 -mattr=+zve32f < %t/csr_raw.s \
# RUN:     | llvm-objdump --mattr=+zve32f -d - \
# RUN:     | FileCheck %t/csr_raw.s --check-prefix=CHECK-RAW-DIS

#--- main.s
# Configuration instructions (Zvtbase).
# CHECK-INST: msetmtype a0, a1
# CHECK-ASM-SAME: encoding: [0x57,0x70,0xb5,0x84]
msetmtype a0, a1

# CHECK-INST: msetmtypei 3, 0, 0
# CHECK-ASM-SAME: encoding: [0x57,0xf0,0x41,0x88]
msetmtypei 3, 0, 0

# CHECK-INST: msetmtypei 3, 0, 1
# CHECK-ASM-SAME: encoding: [0x57,0xf0,0x41,0x98]
msetmtypei 3, 0, 1

# CHECK-INST: msetmtypei 2, 1, 0
# CHECK-ASM-SAME: encoding: [0x57,0x70,0xc1,0x88]
msetmtypei 2, 1, 0

# CHECK-INST: msettn t0, a0
# CHECK-ASM-SAME: encoding: [0xd7,0x72,0x05,0x88]
msettn t0, a0

# CHECK-INST: msettm t0, a0
# CHECK-ASM-SAME: encoding: [0xd7,0x72,0x15,0x88]
msettm t0, a0

# CHECK-INST: msettk t0, a0
# CHECK-ASM-SAME: encoding: [0xd7,0x72,0x25,0x88]
msettk t0, a0

# Tile moves, zero, and discard (Zvtbase).
# CHECK-INST: vtmv.v.t v4, a0
# CHECK-ASM-SAME: encoding: [0x57,0x62,0xf5,0x43]
vtmv.v.t v4, a0

# CHECK-INST: vtmv.t.v a0, v4
# CHECK-ASM-SAME: encoding: [0x57,0x60,0x45,0x5e]
vtmv.t.v a0, v4

# CHECK-INST: vtzero mt0
# CHECK-ASM-SAME: encoding: [0x57,0x60,0xe0,0x43]
vtzero mt0

# CHECK-INST: vtzero mt15
# CHECK-ASM-SAME: encoding: [0x57,0x6f,0xe0,0x43]
vtzero mt15

# CHECK-INST: vtdiscard
# CHECK-ASM-SAME: encoding: [0x57,0x60,0xc0,0x43]
vtdiscard

# Integer tile loads and stores (NotCapMode).
# CHECK-INST: vtle8 t0, (a0)
# CHECK-ASM-SAME: encoding: [0x07,0x70,0x55,0x12]
vtle8 t0, (a0)

# CHECK-INST: vtle16 t0, (a0)
# CHECK-ASM-SAME: encoding: [0x07,0x70,0x55,0x32]
vtle16 t0, 0(a0)

# CHECK-INST: vtle32 t0, (a0)
# CHECK-ASM-SAME: encoding: [0x07,0x70,0x55,0x52]
vtle32 t0, (a0)

# CHECK-INST: vtle64 t0, (a0)
# CHECK-ASM-SAME: encoding: [0x07,0x70,0x55,0x72]
vtle64 t0, 0(a0)

# CHECK-INST: vtse8 t0, (a0)
# CHECK-ASM-SAME: encoding: [0x27,0x70,0x55,0x12]
vtse8 t0, (a0)

# CHECK-INST: vtse16 t0, (a0)
# CHECK-ASM-SAME: encoding: [0x27,0x70,0x55,0x32]
vtse16 t0, 0(a0)

# CHECK-INST: vtse32 t0, (a0)
# CHECK-ASM-SAME: encoding: [0x27,0x70,0x55,0x52]
vtse32 t0, (a0)

# CHECK-INST: vtse64 t0, (a0)
# CHECK-ASM-SAME: encoding: [0x27,0x70,0x55,0x72]
vtse64 t0, 0(a0)

# Matrix multiply instructions.
# CHECK-INST: vtmmu.tvv mt0, v8, v16
# CHECK-ASM-SAME: encoding: [0x77,0x00,0x88,0xf2]
vtmmu.tvv mt0, v8, v16

# CHECK-INST: vtmms.tvv mt4, v8, v16
# CHECK-ASM-SAME: encoding: [0xf7,0x04,0x88,0xf2]
vtmms.tvv mt4, v8, v16

# CHECK-INST: vtfmm.tvv mt2, v8, v16
# CHECK-ASM-SAME: encoding: [0x77,0x12,0x88,0xf2]
vtfmm.tvv mt2, v8, v16

# CHECK-INST: vtfmm.alt.tvv mt15, v8, v16
# CHECK-ASM-SAME: encoding: [0xf7,0x1f,0x88,0xf2]
vtfmm.alt.tvv mt15, v8, v16

# mtype CSR (0xC23) with Zvtbase enabled.
# CHECK-INST: csrr a0, mtype
# CHECK-ASM-SAME: encoding: [0x73,0x25,0x30,0xc2]
csrr a0, mtype

# CHECK-INST: csrr a0, mtype
# CHECK-ASM-SAME: encoding: [0x73,0x25,0x30,0xc2]
csrr a0, 0xC23

#--- csr_raw.s
# CHECK-RAW-ASM: csrr a0, 3107
# CHECK-RAW-ASM-SAME: encoding: [0x73,0x25,0x30,0xc2]
# CHECK-RAW-DIS: csrr a0, 0xc23
csrr a0, 0xC23
