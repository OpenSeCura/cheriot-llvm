//===-- RISCVInstrInfoZvt.td - RISC-V Vector Matrix Ext. ---*- tablegen -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file describes the instructions of the RISC-V Vector Matrix Extension
// (VME), i.e. the Zvt family of extensions, as defined by the draft spec v0.4
// (vme0_4). These instructions are not yet upstream; they are added here
// so the CoralNPU toolchain can assemble VME programs without raw .insn/.word
// directives.
//
// The matrix tile operand (mtd) reuses the XSfmmbase tile registers (mt0-mt15,
// register class TR), whose assembly names already match the VME spec. The tile
// number occupies instruction bits [11:8]; matrix-multiply instructions place
// an "alternate format" bit at [7], matching mpact-riscv
// riscv/riscv_zvt.bin_fmt.
//
//===----------------------------------------------------------------------===//

//===----------------------------------------------------------------------===//
// Configuration instructions (OP-V major opcode, funct3 = OPCFG).
//===----------------------------------------------------------------------===//

let hasSideEffects = 1, mayLoad = 0, mayStore = 0 in {
// msetmtype rs1, rs2: write mtype = rs1 and vtype = rs2 (vl is cleared).
class ZvtMSetMType<string opcodestr>
    : RVInstR<0b1000010, OPCFG.Value, OPC_OP_V, (outs),
              (ins GPR:$rs1, GPR:$rs2), opcodestr, "$rs1, $rs2"> {
  let rd = 0;
  let Defs = [VTYPE, VL];
}

// msettn/msettm/msettk rd, rs1: set tn/tm/tk, returning the value in rd.
class ZvtMSetSingle<bits<5> rs2val, string opcodestr>
    : RVInstR<0b1000100, OPCFG.Value, OPC_OP_V, (outs GPR:$rd), (ins GPR:$rs1),
              opcodestr, "$rd, $rs1"> {
  let rs2 = rs2val;
  let Defs = [VTYPE, VL];
}

// msetmtypei mtwiden, vsew, altfmt: set mtype.mtwiden and vtype SEW/altfmt
// from immediates (tm = tk = vl = 0; LMUL derived, or m1 if mtwiden = 0).
class ZvtMSetMTypeI<string opcodestr>
    : RVInst<(outs), (ins uimm2:$mtwiden, uimm2:$vsew, uimm1:$altfmt),
             opcodestr, "$mtwiden, $vsew, $altfmt", [], InstFormatI> {
  bits<2> mtwiden;
  bits<2> vsew;
  bits<1> altfmt;

  let Inst{31-29} = 0b100;
  let Inst{28} = altfmt;
  let Inst{27-25} = 0b100;
  let Inst{24-23} = vsew;
  let Inst{22-20} = 0b100;
  let Inst{19-17} = 0b000;
  let Inst{16-15} = mtwiden;
  let Inst{14-12} = OPCFG.Value;
  let Inst{11-7} = 0b00000;
  let Inst{6-0} = OPC_OP_V.Value;

  let Defs = [VTYPE, VL];
}
} // hasSideEffects = 1

//===----------------------------------------------------------------------===//
// Tile <-> vector-register moves and tile zero/discard (OP-V, funct3 = OPMVX).
//===----------------------------------------------------------------------===//

let hasSideEffects = 0, mayLoad = 0, mayStore = 0 in
class ZvtTileMove<bits<6> funct6, dag outs, dag ins, string opcodestr,
                  string argstr>
    : RVInst<outs, ins, opcodestr, argstr, [], InstFormatR> {
  bits<5> rs2;
  bits<5> rs1;
  bits<5> vd;

  let Inst{31-26} = funct6;
  let Inst{25} = 1;
  let Inst{24-20} = rs2;
  let Inst{19-15} = rs1;
  let Inst{14-12} = OPMVX.Value;
  let Inst{11-7} = vd;
  let Inst{6-0} = OPC_OP_V.Value;

  let Uses = [VTYPE, VL];
}

let hasSideEffects = 0, mayLoad = 0, mayStore = 0 in
class ZvtTileZero<string opcodestr>
    : RVInst<(outs), (ins TR:$rd), opcodestr, "$rd", [], InstFormatR> {
  bits<4> rd;

  let Inst{31-26} = 0b010000;
  let Inst{25} = 1;
  let Inst{24-20} = 0b11110;
  let Inst{19-15} = 0b00000;
  let Inst{14-12} = OPMVX.Value;
  let Inst{11-8} = rd;
  let Inst{7} = 0;
  let Inst{6-0} = OPC_OP_V.Value;

  let Uses = [VTYPE, VL];
}

let hasSideEffects = 1, mayLoad = 0, mayStore = 0 in
class ZvtTileDiscard<string opcodestr>
    : RVInst<(outs), (ins), opcodestr, "", [], InstFormatR> {
  let Inst{31-26} = 0b010000;
  let Inst{25} = 1;
  let Inst{24-20} = 0b11100;
  let Inst{19-15} = 0b00000;
  let Inst{14-12} = OPMVX.Value;
  let Inst{11-7} = 0b00000;
  let Inst{6-0} = OPC_OP_V.Value;
}

//===----------------------------------------------------------------------===//
// Tile subset load/store to memory (LOAD-FP / STORE-FP, mew = 1, width = 111).
// nf selects EEW: 000 -> 8, 001 -> 16, 010 -> 32, 011 -> 64.
//===----------------------------------------------------------------------===//

class ZvtTileMemOp<bits<3> nf, RISCVOpcode opcode, dag outs, dag ins,
                   string opcodestr, string argstr>
    : RVInst<outs, ins, opcodestr, argstr, [], InstFormatR> {
  bits<5> rs2;
  bits<5> rs1;

  let Inst{31-29} = nf;
  let Inst{28} = 1;                       // mew
  let Inst{27-26} = MOPLDUnitStride.Value;
  let Inst{25} = 1;                       // vm
  let Inst{24-20} = rs2;
  let Inst{19-15} = rs1;
  let Inst{14-12} = 0b111;                // width
  let Inst{11-7} = 0b00000;
  let Inst{6-0} = opcode.Value;

  let Uses = [VTYPE, VL];
}

let hasSideEffects = 0, mayLoad = 1, mayStore = 0 in
class ZvtTileLoad<bits<3> nf, string opcodestr,
                  RegisterOperand rs1Op = GPRMemZeroOffset>
    : ZvtTileMemOp<nf, OPC_LOAD_FP, (outs), (ins GPR:$rs2, rs1Op:$rs1),
                   opcodestr, "$rs2, ${rs1}">;

let hasSideEffects = 0, mayLoad = 0, mayStore = 1 in
class ZvtTileStore<bits<3> nf, string opcodestr,
                   RegisterOperand rs1Op = GPRMemZeroOffset>
    : ZvtTileMemOp<nf, OPC_STORE_FP, (outs), (ins GPR:$rs2, rs1Op:$rs1),
                   opcodestr, "$rs2, ${rs1}">;

//===----------------------------------------------------------------------===//
// Matrix multiply C += A^T * B (OP-VE, funct6 = 111100). funct3 selects
// integer (000) or floating-point (001); the alt bit (Inst[7]) selects the
// alternate-datatype variant. The destination tile occupies Inst[11:8].
//===----------------------------------------------------------------------===//

let hasSideEffects = 0, mayLoad = 0, mayStore = 0 in
class ZvtMatmul<RISCVVFormat opv, bit alt, string opcodestr>
    : RVInst<(outs), (ins TR:$rd, VR:$vs2, VR:$vs1), opcodestr,
             "$rd, $vs2, $vs1", [], InstFormatR> {
  bits<5> vs2;
  bits<5> vs1;
  bits<4> rd;

  let Inst{31-26} = 0b111100;
  let Inst{25} = 1;                 // vm
  let Inst{24-20} = vs2;
  let Inst{19-15} = vs1;
  let Inst{14-12} = opv.Value;
  let Inst{11-8} = rd;
  let Inst{7} = alt;
  let Inst{6-0} = OPC_OP_VE.Value;

  let Uses = [VTYPE, VL];
}

//===----------------------------------------------------------------------===//
// Instruction definitions.
//===----------------------------------------------------------------------===//

let DecoderNamespace = "Zvt" in {

let Predicates = [HasStdExtZvtbase] in {
  def MSETMTYPE  : ZvtMSetMType<"msetmtype">;
  def MSETMTYPEI : ZvtMSetMTypeI<"msetmtypei">;
  def MSETTN     : ZvtMSetSingle<0b00000, "msettn">;
  def MSETTM     : ZvtMSetSingle<0b00001, "msettm">;
  def MSETTK     : ZvtMSetSingle<0b00010, "msettk">;

  def VTMV_V_T : ZvtTileMove<0b010000, (outs VR:$vd), (ins GPR:$rs1),
                             "vtmv.v.t", "$vd, $rs1"> {
    let rs2 = 0b11111;
  }
  def VTMV_T_V : ZvtTileMove<0b010111, (outs), (ins GPR:$rs1, VR:$rs2),
                             "vtmv.t.v", "$rs1, $rs2"> {
    let vd = 0b00000;
  }

  def VTZERO    : ZvtTileZero<"vtzero">;
  def VTDISCARD : ZvtTileDiscard<"vtdiscard">;
} // Predicates = [HasStdExtZvtbase]

// TEW=32 loads/stores are part of the base extension. Pure-capability forms
// are defined in RISCVInstrInfoXCheri.td under IsCapMode.
let Predicates = [HasStdExtZvtbase, NotCapMode] in {
  def VTLE32 : ZvtTileLoad<0b010, "vtle32">;
  def VTSE32 : ZvtTileStore<0b010, "vtse32">;
} // Predicates = [HasStdExtZvtbase, NotCapMode]

let Predicates = [HasStdExtZvt8e, NotCapMode] in {
  def VTLE8 : ZvtTileLoad<0b000, "vtle8">;
  def VTSE8 : ZvtTileStore<0b000, "vtse8">;
} // Predicates = [HasStdExtZvt8e, NotCapMode]

let Predicates = [HasStdExtZvt16e, NotCapMode] in {
  def VTLE16 : ZvtTileLoad<0b001, "vtle16">;
  def VTSE16 : ZvtTileStore<0b001, "vtse16">;
} // Predicates = [HasStdExtZvt16e, NotCapMode]

let Predicates = [HasStdExtZvt64e, NotCapMode] in {
  def VTLE64 : ZvtTileLoad<0b011, "vtle64">;
  def VTSE64 : ZvtTileStore<0b011, "vtse64">;
} // Predicates = [HasStdExtZvt64e, NotCapMode]

let Predicates = [HasZvtAnyIMM] in {
  def VTMMU_TVV : ZvtMatmul<OPIVV, 0, "vtmmu.tvv">;
  def VTMMS_TVV : ZvtMatmul<OPIVV, 1, "vtmms.tvv">;
} // Predicates = [HasZvtAnyIMM]

let Uses = [VTYPE, VL, FRM], mayRaiseFPException = true in {
  let Predicates = [HasZvtAnyFMM] in
    def VTFMM_TVV     : ZvtMatmul<OPFVV, 0, "vtfmm.tvv">;
  let Predicates = [HasZvtAltFMM] in
    def VTFMM_ALT_TVV : ZvtMatmul<OPFVV, 1, "vtfmm.alt.tvv">;
}

} // DecoderNamespace = "Zvt"
