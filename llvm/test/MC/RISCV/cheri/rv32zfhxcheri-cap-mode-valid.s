# RUN: llvm-mc %s -triple=riscv32 -mattr=+xcheri,+xcheripurecap,+zfbfmin -riscv-no-aliases -show-encoding \
# RUN:     | FileCheck -check-prefixes=CHECK-ASM,CHECK-ASM-AND-OBJ %s
# RUN: llvm-mc -filetype=obj -triple=riscv32 -mattr=+xcheri,+xcheripurecap,+zfbfmin < %s \
# RUN:     | llvm-objdump --no-print-imm-hex -M no-aliases --mattr=+xcheri,+xcheripurecap,+zfbfmin -d - \
# RUN:     | FileCheck -check-prefixes=CHECK-ASM-AND-OBJ %s
# RUN: llvm-mc %s -triple=riscv32 -mattr=+xcheri,+xcheripurecap,+zfhmin -riscv-no-aliases -show-encoding \
# RUN:     | FileCheck -check-prefixes=CHECK-ASM,CHECK-ASM-AND-OBJ %s
# RUN: llvm-mc -filetype=obj -triple=riscv32 -mattr=+xcheri,+xcheripurecap,+zfhmin < %s \
# RUN:     | llvm-objdump --no-print-imm-hex -M no-aliases --mattr=+xcheri,+xcheripurecap,+zfhmin -d - \
# RUN:     | FileCheck -check-prefixes=CHECK-ASM-AND-OBJ %s
# RUN: llvm-mc %s -triple=riscv64 -mattr=+xcheri,+xcheripurecap,+zfbfmin -riscv-no-aliases -show-encoding \
# RUN:     | FileCheck -check-prefixes=CHECK-ASM,CHECK-ASM-AND-OBJ %s
# RUN: llvm-mc -filetype=obj -triple=riscv64 -mattr=+xcheri,+xcheripurecap,+zfbfmin < %s \
# RUN:     | llvm-objdump --no-print-imm-hex -M no-aliases --mattr=+xcheri,+xcheripurecap,+zfbfmin -d - \
# RUN:     | FileCheck -check-prefixes=CHECK-ASM-AND-OBJ %s
# RUN: llvm-mc %s -triple=riscv64 -mattr=+xcheri,+xcheripurecap,+zfhmin -riscv-no-aliases -show-encoding \
# RUN:     | FileCheck -check-prefixes=CHECK-ASM,CHECK-ASM-AND-OBJ %s
# RUN: llvm-mc -filetype=obj -triple=riscv64 -mattr=+xcheri,+xcheripurecap,+zfhmin < %s \
# RUN:     | llvm-objdump --no-print-imm-hex -M no-aliases --mattr=+xcheri,+xcheripurecap,+zfhmin -d - \
# RUN:     | FileCheck -check-prefixes=CHECK-ASM-AND-OBJ %s

# CHECK-ASM-AND-OBJ: cfsh ft1, 40(a0)
# CHECK-ASM-SAME: encoding: [0x27,0x14,0x15,0x02]
cfsh ft1, 40(ca0)
# CHECK-ASM-AND-OBJ: cfsh ft1, 40(a0)
# CHECK-ASM-SAME: encoding: [0x27,0x14,0x15,0x02]
cfsh ft1, 40(a0)
# CHECK-ASM-AND-OBJ: cfsh ft1, 40(a0)
# CHECK-ASM-SAME: encoding: [0x27,0x14,0x15,0x02]
fsh ft1, 40(ca0)
# CHECK-ASM-AND-OBJ: cfsh ft1, 40(a0)
# CHECK-ASM-SAME: encoding: [0x27,0x14,0x15,0x02]
fsh ft1, 40(a0)
# CHECK-ASM-AND-OBJ: cflh ft1, 40(a0)
# CHECK-ASM-SAME: encoding: [0x87,0x10,0x85,0x02]
cflh ft1, 40(ca0)
# CHECK-ASM-AND-OBJ: cflh ft1, 40(a0)
# CHECK-ASM-SAME: encoding: [0x87,0x10,0x85,0x02]
cflh ft1, 40(a0)
# CHECK-ASM-AND-OBJ: cflh ft1, 40(a0)
# CHECK-ASM-SAME: encoding: [0x87,0x10,0x85,0x02]
flh ft1, 40(ca0)
# CHECK-ASM-AND-OBJ: cflh ft1, 40(a0)
# CHECK-ASM-SAME: encoding: [0x87,0x10,0x85,0x02]
flh ft1, 40(a0)

# CHECK-ASM-AND-OBJ: cfsh ft1, 0(a0)
# CHECK-ASM-SAME: encoding: [0x27,0x10,0x15,0x00]
cfsh ft1, (ca0)
# CHECK-ASM-AND-OBJ: cfsh ft1, 0(a0)
# CHECK-ASM-SAME: encoding: [0x27,0x10,0x15,0x00]
cfsh ft1, (a0)
# CHECK-ASM-AND-OBJ: cfsh ft1, 0(a0)
# CHECK-ASM-SAME: encoding: [0x27,0x10,0x15,0x00]
fsh ft1, (ca0)
# CHECK-ASM-AND-OBJ: cfsh ft1, 0(a0)
# CHECK-ASM-SAME: encoding: [0x27,0x10,0x15,0x00]
fsh ft1, (a0)
# CHECK-ASM-AND-OBJ: cflh ft1, 0(a0)
# CHECK-ASM-SAME: encoding: [0x87,0x10,0x05,0x00]
cflh ft1, (ca0)
# CHECK-ASM-AND-OBJ: cflh ft1, 0(a0)
# CHECK-ASM-SAME: encoding: [0x87,0x10,0x05,0x00]
cflh ft1, (a0)
# CHECK-ASM-AND-OBJ: cflh ft1, 0(a0)
# CHECK-ASM-SAME: encoding: [0x87,0x10,0x05,0x00]
flh ft1, (ca0)
# CHECK-ASM-AND-OBJ: cflh ft1, 0(a0)
# CHECK-ASM-SAME: encoding: [0x87,0x10,0x05,0x00]
flh ft1, (a0)
