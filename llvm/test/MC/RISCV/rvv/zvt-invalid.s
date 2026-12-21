# RUN: split-file %s %t

## Missing Zvtbase rejects base instructions and the mtype CSR.
# RUN: not llvm-mc -triple=riscv32 -mattr=+zve32f -filetype=null < %t/no_zvtbase.s 2>&1 \
# RUN:     | FileCheck %t/no_zvtbase.s --implicit-check-not="error:"
# RUN: not llvm-mc -triple=riscv64 -mattr=+zve32f -filetype=null < %t/no_zvtbase.s 2>&1 \
# RUN:     | FileCheck %t/no_zvtbase.s --implicit-check-not="error:"

## Missing element-width and matmul sub-extensions are rejected under Zvtbase alone.
# RUN: not llvm-mc -triple=riscv32 -mattr=+zvtbase -filetype=null < %t/missing_subext.s 2>&1 \
# RUN:     | FileCheck %t/missing_subext.s --implicit-check-not="error:"
# RUN: not llvm-mc -triple=riscv64 -mattr=+zvtbase -filetype=null < %t/missing_subext.s 2>&1 \
# RUN:     | FileCheck %t/missing_subext.s --implicit-check-not="error:"

## zvtf32f32mm enables vtfmm.tvv but must not enable vtfmm.alt.tvv.
# RUN: not llvm-mc -triple=riscv32 -mattr=+zvtbase,+zvtf32f32mm -filetype=null < %t/no_alt_fmm.s 2>&1 \
# RUN:     | FileCheck %t/no_alt_fmm.s --implicit-check-not="error:"

## Invalid immediates, non-zero memory offsets, and omitted c-prefixed mnemonics.
# RUN: not llvm-mc -triple=riscv32 -mattr=+zvtbase,+zvt8e,+zvt16e,+zvt64e,+zvti8i32mm,+zvtf32f32mm,+zvtf16f32mm -filetype=null < %t/operands.s 2>&1 \
# RUN:     | FileCheck %t/operands.s --implicit-check-not="error:"

## Mutually exclusive extensions rejected via .option arch and default-ABI -mattr.
# RUN: not llvm-mc -triple=riscv32 -filetype=null < %t/conflict_xsfmm_opt.s 2>&1 \
# RUN:     | FileCheck %t/conflict_xsfmm_opt.s --implicit-check-not="error:"
# RUN: not llvm-mc -triple=riscv32 -mattr=+experimental -filetype=null < %t/conflict_zvvmtls_opt.s 2>&1 \
# RUN:     | FileCheck %t/conflict_zvvmtls_opt.s --implicit-check-not="error:"
# RUN: not llvm-mc -triple=riscv32 -mattr=+zvtbase,+xsfmmbase -filetype=obj -o /dev/null < %t/nop.s 2>&1 \
# RUN:     | FileCheck %s --check-prefix=CHECK-CONFLICT-XSFMM
# RUN: not llvm-mc -triple=riscv32 -mattr=+zvtbase,+experimental-zvvmtls -filetype=obj -o /dev/null < %t/nop.s 2>&1 \
# RUN:     | FileCheck %s --check-prefix=CHECK-CONFLICT-ZVVMTLS

# CHECK-CONFLICT-XSFMM: 'zvtbase' and 'xsfmmbase' extensions are incompatible
# CHECK-CONFLICT-ZVVMTLS: 'zvtbase' and 'zvvmtls' extensions are incompatible

#--- no_zvtbase.s
msetmtype a0, a1
# CHECK: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zvtbase' (RISC-V Vector Matrix Extension Base)

vtle32 t0, (a0)
# CHECK: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zvtbase' (RISC-V Vector Matrix Extension Base)

vtse32 t0, (a0)
# CHECK: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zvtbase' (RISC-V Vector Matrix Extension Base)

csrr a0, mtype
# CHECK: <stdin>:[[#@LINE-1]]:10: error: system register 'mtype' requires 'zvtbase' to be enabled

#--- missing_subext.s
vtle8 t0, (a0)
# CHECK: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zvt8e' (RISC-V Vector Matrix Extension 8-bit Element)

vtse8 t0, (a0)
# CHECK: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zvt8e' (RISC-V Vector Matrix Extension 8-bit Element)

vtle16 t0, (a0)
# CHECK: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zvt16e' (RISC-V Vector Matrix Extension 16-bit Element)

vtse16 t0, (a0)
# CHECK: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zvt16e' (RISC-V Vector Matrix Extension 16-bit Element)

vtle64 t0, (a0)
# CHECK: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zvt64e' (RISC-V Vector Matrix Extension 64-bit Element)

vtse64 t0, (a0)
# CHECK: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zvt64e' (RISC-V Vector Matrix Extension 64-bit Element)

vtmmu.tvv mt0, v8, v16
# CHECK: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: either 'Zvti8i32mm' or 'Zvti16i32mm'

vtmms.tvv mt4, v8, v16
# CHECK: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: either 'Zvti8i32mm' or 'Zvti16i32mm'

vtfmm.tvv mt2, v8, v16
# CHECK: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zvtf8f32mm', 'Zvtf16f32mm', or 'Zvtf32f32mm'

vtfmm.alt.tvv mt15, v8, v16
# CHECK: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: either 'Zvtf8f32mm' or 'Zvtf16f32mm'

#--- no_alt_fmm.s
## zvtf32f32mm alone enables vtfmm.tvv (no error under --implicit-check-not)
## while still rejecting vtfmm.alt.tvv.
vtfmm.tvv mt2, v8, v16

vtfmm.alt.tvv mt0, v8, v16
# CHECK: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: either 'Zvtf8f32mm' or 'Zvtf16f32mm'

#--- operands.s
msetmtypei 4, 0, 0
# CHECK: <stdin>:[[#@LINE-1]]:12: error: immediate must be an integer in the range [0, 3]

msetmtypei -1, 0, 0
# CHECK: <stdin>:[[#@LINE-1]]:12: error: immediate must be an integer in the range [0, 3]

msetmtypei 0, 4, 0
# CHECK: <stdin>:[[#@LINE-1]]:15: error: immediate must be an integer in the range [0, 3]

msetmtypei 0, 0, 2
# CHECK: <stdin>:[[#@LINE-1]]:18: error: immediate must be an integer in the range [0, 1]

vtle32 t0, 4(a0)
# CHECK: <stdin>:[[#@LINE-1]]:12: error: optional integer offset must be 0

vtse32 t0, 4(a0)
# CHECK: <stdin>:[[#@LINE-1]]:12: error: optional integer offset must be 0

cvtle32 t0, (a0)
# CHECK: <stdin>:[[#@LINE-1]]:1: error: unrecognized instruction mnemonic, did you mean: vtle32?

cvtse32 t0, (a0)
# CHECK: <stdin>:[[#@LINE-1]]:1: error: unrecognized instruction mnemonic, did you mean: vtse32?

#--- conflict_xsfmm_opt.s
.option arch, +zvtbase, +xsfmmbase
# CHECK: <stdin>:[[#@LINE-1]]:26: error: 'zvtbase' and 'xsfmmbase' extensions are incompatible

#--- conflict_zvvmtls_opt.s
.option arch, +zvtbase, +zvvmtls
# CHECK: <stdin>:[[#@LINE-1]]:26: error: 'zvtbase' and 'zvvmtls' extensions are incompatible

#--- nop.s
nop
