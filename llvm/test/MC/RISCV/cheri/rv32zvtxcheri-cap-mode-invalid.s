# RUN: split-file %s %t

# RUN: not llvm-mc -triple=riscv32 -mattr=+e,+m,+f,+c,+zve32f,+xcheriot -filetype=null < %t/no_zvtbase.s 2>&1 \
# RUN:     | FileCheck %t/no_zvtbase.s --implicit-check-not="error:"
# RUN: not llvm-mc -triple=riscv32 -mattr=+e,+m,+f,+c,+zve32f,+xcheriot,+zvtbase -filetype=null < %t/cap_invalid.s 2>&1 \
# RUN:     | FileCheck %t/cap_invalid.s --check-prefix=CHECK-BASE --implicit-check-not="error:"
# RUN: not llvm-mc -triple=riscv32 -mattr=+e,+m,+f,+c,+zve32f,+xcheriot,+zvtbase,+zvt8e,+zvt16e,+zvt64e -filetype=null < %t/cap_invalid.s 2>&1 \
# RUN:     | FileCheck %t/cap_invalid.s --check-prefix=CHECK-FULL --implicit-check-not="error:"
# RUN: not llvm-mc -triple=riscv32 -mattr=+xcheri,-xcheripurecap,+zvtbase,+zvt8e,+zvt16e,+zvt64e -filetype=null < %t/cap_invalid.s 2>&1 \
# RUN:     | FileCheck %t/cap_invalid.s --check-prefix=CHECK-NONCAP --implicit-check-not="error:"

#--- no_zvtbase.s
## Missing Zvtbase rejects pure-capability CVTLE32/CVTSE32 and the mtype CSR.
vtle32 t0, (ca0)
# CHECK: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zvtbase' (RISC-V Vector Matrix Extension Base)

vtse32 t0, 0(ca0)
# CHECK: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zvtbase' (RISC-V Vector Matrix Extension Base)

csrr a0, mtype
# CHECK: <stdin>:[[#@LINE-1]]:10: error: system register 'mtype' requires 'zvtbase' to be enabled

#--- cap_invalid.s
## Tile subset specifier (rs2) must remain an integer GPR, not a capability.
vtle32 ct0, (ca0)
# CHECK-BASE: <stdin>:[[#@LINE-1]]:8: error: invalid operand for instruction
# CHECK-FULL: <stdin>:[[#@LINE-2]]:8: error: invalid operand for instruction
# CHECK-NONCAP: <stdin>:[[#@LINE-3]]:8: error: invalid operand for instruction

vtse32 ct0, (ca0)
# CHECK-BASE: <stdin>:[[#@LINE-1]]:8: error: invalid operand for instruction
# CHECK-FULL: <stdin>:[[#@LINE-2]]:8: error: invalid operand for instruction
# CHECK-NONCAP: <stdin>:[[#@LINE-3]]:8: error: invalid operand for instruction

vtle8 ct0, (ca0)
# CHECK-BASE: <stdin>:[[#@LINE-1]]:1: error: invalid instruction
# CHECK-FULL: <stdin>:[[#@LINE-2]]:7: error: invalid operand for instruction
# CHECK-NONCAP: <stdin>:[[#@LINE-3]]:7: error: invalid operand for instruction

vtse64 ct0, (ca0)
# CHECK-BASE: <stdin>:[[#@LINE-1]]:1: error: invalid instruction
# CHECK-FULL: <stdin>:[[#@LINE-2]]:8: error: invalid operand for instruction
# CHECK-NONCAP: <stdin>:[[#@LINE-3]]:8: error: invalid operand for instruction

## c-prefixed mnemonics are intentionally omitted (consistent with vle*/vse*).
cvtle32 t0, (ca0)
# CHECK-BASE: <stdin>:[[#@LINE-1]]:1: error: unrecognized instruction mnemonic, did you mean: vtle32?
# CHECK-FULL: <stdin>:[[#@LINE-2]]:1: error: unrecognized instruction mnemonic, did you mean: vtle32?
# CHECK-NONCAP: <stdin>:[[#@LINE-3]]:1: error: unrecognized instruction mnemonic, did you mean: vtle32?

cvtse32 t0, (ca0)
# CHECK-BASE: <stdin>:[[#@LINE-1]]:1: error: unrecognized instruction mnemonic, did you mean: vtse32?
# CHECK-FULL: <stdin>:[[#@LINE-2]]:1: error: unrecognized instruction mnemonic, did you mean: vtse32?
# CHECK-NONCAP: <stdin>:[[#@LINE-3]]:1: error: unrecognized instruction mnemonic, did you mean: vtse32?

## Non-zero memory offsets are rejected.
vtle32 t0, 4(ca0)
# CHECK-BASE: <stdin>:[[#@LINE-1]]:12: error: optional integer offset must be 0
# CHECK-FULL: <stdin>:[[#@LINE-2]]:12: error: optional integer offset must be 0
# CHECK-NONCAP: <stdin>:[[#@LINE-3]]:12: error: optional integer offset must be 0

vtse32 t0, 4(ca0)
# CHECK-BASE: <stdin>:[[#@LINE-1]]:12: error: optional integer offset must be 0
# CHECK-FULL: <stdin>:[[#@LINE-2]]:12: error: optional integer offset must be 0
# CHECK-NONCAP: <stdin>:[[#@LINE-3]]:12: error: optional integer offset must be 0

## Capability base registers are rejected in NotCapMode (integer VTLE*/VTSE*).
vtle32 t0, (ca0)
# CHECK-NONCAP: <stdin>:[[#@LINE-1]]:13: error: invalid operand for instruction

vtse32 t0, 0(ca0)
# CHECK-NONCAP: <stdin>:[[#@LINE-1]]:14: error: invalid operand for instruction

## Element-width sub-extensions are still enforced in CapMode (and reject ca0 in NotCapMode).
vtle8 t0, (ca0)
# CHECK-BASE: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zvt8e' (RISC-V Vector Matrix Extension 8-bit Element)
# CHECK-NONCAP: <stdin>:[[#@LINE-2]]:12: error: invalid operand for instruction

vtse8 t0, 0(ca0)
# CHECK-BASE: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zvt8e' (RISC-V Vector Matrix Extension 8-bit Element)
# CHECK-NONCAP: <stdin>:[[#@LINE-2]]:13: error: invalid operand for instruction

vtle16 t0, (ca0)
# CHECK-BASE: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zvt16e' (RISC-V Vector Matrix Extension 16-bit Element)
# CHECK-NONCAP: <stdin>:[[#@LINE-2]]:13: error: invalid operand for instruction

vtse16 t0, 0(ca0)
# CHECK-BASE: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zvt16e' (RISC-V Vector Matrix Extension 16-bit Element)
# CHECK-NONCAP: <stdin>:[[#@LINE-2]]:14: error: invalid operand for instruction

vtle64 t0, (ca0)
# CHECK-BASE: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zvt64e' (RISC-V Vector Matrix Extension 64-bit Element)
# CHECK-NONCAP: <stdin>:[[#@LINE-2]]:13: error: invalid operand for instruction

vtse64 t0, 0(ca0)
# CHECK-BASE: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zvt64e' (RISC-V Vector Matrix Extension 64-bit Element)
# CHECK-NONCAP: <stdin>:[[#@LINE-2]]:14: error: invalid operand for instruction
