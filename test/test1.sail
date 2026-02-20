// register SEE : int
default Order dec
$include <vector.sail>

enum el = {
  EL0,
  EL1
}

register current_el : el
register other_el : el

val __DecodeA64 : (int, bits(32)) -> unit

scattered function __DecodeA64

function clause __DecodeA64 ((pc, ([bitzero, bitzero, bitzero, bitzero, bitzero, bitzero, bitzero, bitzero, bitzero, bitzero, bitzero, bitzero, bitzero, bitzero, bitzero, bitzero, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _] as __opcode))) = {
    // SEE = 1017;
    // let imm16 = Slice(__opcode, 0, 16);
    // decode_udf_perm_undef_aarch64_instrs_udf(imm16)
  X : int = undefined;
  match current_el {
  EL0 => X = 0,
  EL1 => X = 1
  };
  Y : int = undefined;
  match other_el {
  EL0 => Y = 3,
  EL1 => Y = 4
  };
  ()
}

function clause __DecodeA64 ((pc, ([bitzero, bitzero, bitzero, bitone, bitzero, bitzero, bitone, bitzero, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _ ,_, _, _, _, _, _, _, _]))) = {
  ()
}

function clause __DecodeA64 ((pc, ([_, _, _, bitone, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _ ,_, _, _, _, _, _, _, _]))) = {
  ()
}

function clause __DecodeA64 ((pc, ([_, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _ ,_, _, _, _, _, _, _, _]))) = {
  ()
}
