# RUN: not llvm-mc -triple=riscv32 -mattr=+xcheri,+xcheripurecap,+f -filetype=null < %s 2>&1 \
# RUN:     | FileCheck %s --check-prefix=CHECK-NOEXT --implicit-check-not="error:"
# RUN: not llvm-mc -triple=riscv64 -mattr=+xcheri,+xcheripurecap,+f -filetype=null < %s 2>&1 \
# RUN:     | FileCheck %s --check-prefix=CHECK-NOEXT --implicit-check-not="error:"
# RUN: not llvm-mc -triple=riscv32 -mattr=+xcheri,+xcheripurecap,+zfbfmin -filetype=null < %s 2>&1 \
# RUN:     | FileCheck %s --check-prefix=CHECK-CAP --implicit-check-not="error:"
# RUN: not llvm-mc -triple=riscv64 -mattr=+xcheri,+xcheripurecap,+zfhmin -filetype=null < %s 2>&1 \
# RUN:     | FileCheck %s --check-prefix=CHECK-CAP --implicit-check-not="error:"
# RUN: not llvm-mc -triple=riscv32 -mattr=+xcheri,-xcheripurecap,+zfbfmin -filetype=null < %s 2>&1 \
# RUN:     | FileCheck %s --check-prefix=CHECK-NONCAP --implicit-check-not="error:"
# RUN: not llvm-mc -triple=riscv64 -mattr=+xcheri,-xcheripurecap,+zfhmin -filetype=null < %s 2>&1 \
# RUN:     | FileCheck %s --check-prefix=CHECK-NONCAP --implicit-check-not="error:"

## cflh/cfsh require Zfh/Zfhmin/Zfbfmin in CapMode and are illegal in NotCapMode.
cflh ft1, 0(ca0)
# CHECK-NOEXT: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zfh' (Half-Precision Floating-Point) or 'Zfhmin' (Half-Precision Floating-Point Minimal) or 'Zfbfmin' (Scalar BF16 Converts)
# CHECK-NONCAP: <stdin>:[[#@LINE-2]]:1: error: unrecognized instruction mnemonic, did you mean: flh, lh?

cfsh ft1, 0(ca0)
# CHECK-NOEXT: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zfh' (Half-Precision Floating-Point) or 'Zfhmin' (Half-Precision Floating-Point Minimal) or 'Zfbfmin' (Scalar BF16 Converts)
# CHECK-NONCAP: <stdin>:[[#@LINE-2]]:1: error: unrecognized instruction mnemonic, did you mean: fsh, sh?

## Capability base registers are rejected by flh/fsh in NotCapMode.
flh ft1, 0(ca0)
# CHECK-NOEXT: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zfh' (Half-Precision Floating-Point) or 'Zfhmin' (Half-Precision Floating-Point Minimal) or 'Zfbfmin' (Scalar BF16 Converts)
# CHECK-NONCAP: <stdin>:[[#@LINE-2]]:12: error: invalid operand for instruction

fsh ft1, 0(ca0)
# CHECK-NOEXT: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zfh' (Half-Precision Floating-Point) or 'Zfhmin' (Half-Precision Floating-Point Minimal) or 'Zfbfmin' (Scalar BF16 Converts)
# CHECK-NONCAP: <stdin>:[[#@LINE-2]]:12: error: invalid operand for instruction

flh ft1, (ca0)
# CHECK-NOEXT: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zfh' (Half-Precision Floating-Point) or 'Zfhmin' (Half-Precision Floating-Point Minimal) or 'Zfbfmin' (Scalar BF16 Converts)
# CHECK-NONCAP: <stdin>:[[#@LINE-2]]:11: error: invalid operand for instruction

fsh ft1, (ca0)
# CHECK-NOEXT: <stdin>:[[#@LINE-1]]:1: error: instruction requires the following: 'Zfh' (Half-Precision Floating-Point) or 'Zfhmin' (Half-Precision Floating-Point Minimal) or 'Zfbfmin' (Scalar BF16 Converts)
# CHECK-NONCAP: <stdin>:[[#@LINE-2]]:11: error: invalid operand for instruction

## PseudoFLH/PseudoFSH symbol pseudos are NotCapMode-only.
flh ft1, sym, t0
# CHECK-NOEXT: <stdin>:[[#@LINE-1]]:1: error: invalid instruction
# CHECK-CAP: <stdin>:[[#@LINE-2]]:1: error: invalid instruction

fsh ft1, sym, t0
# CHECK-NOEXT: <stdin>:[[#@LINE-1]]:1: error: invalid instruction
# CHECK-CAP: <stdin>:[[#@LINE-2]]:1: error: invalid instruction
