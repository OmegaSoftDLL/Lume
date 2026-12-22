/-
  formal/lean/LumeBytes.lean: the bytes of the program, against the text of the machine code.

      LUME_ASM=app.exe.s LUME_EXE=app.exe lean LumeBytes.lean

  LumeAsm.lean, LumeData.lean and LumeRuntime.lean judge the text that `lumec` writes. This reads the program that the assembler of Lume made of it and takes
  the bytes apart again, with a decoder that shares nothing with Lume, one instruction after the other, side by side with the text:
    - every instruction of the text is in the program, at its place, with the same operands, and nothing else stands between;
    - every jump and every address goes to the place of its label; a place of `.lcomm` has one address, and no two of them overlap;
    - every word, text and byte of the data part is there; every function of the system is the one that the text names;
    - the program begins at `_start`.
  Read are programs for Windows on x86-64 (PE). An instruction that the decoder does not know is an error, never a pass.
-/
import Lean
open Lean Elab Command

namespace LumeBytes

inductive Op where
  | reg (n : Nat) (bits : Nat)
  | xmm (n : Nat)
  | ctl (n : Nat)
  | imm (n : Int)
  /-- base, index, scale, distance -/
  | mem (b : Option Nat) (i : Option (Nat × Nat)) (d : Int)
  /-- an address: of the text a label and a distance, of the bytes the place itself -/
  | at_ (a : Int)
  | lab (l : String) (d : Int)
  | gs (d : Int)
  deriving BEq, Inhabited, Repr

structure Ins where
  op : String
  args : List Op := []
  deriving Inhabited, Repr

/-! ## The text -/
def names64 : List String := ["rax", "rcx", "rdx", "rbx", "rsp", "rbp", "rsi", "rdi", "r8", "r9", "r10", "r11", "r12", "r13", "r14", "r15"]
def names32 : List String := ["eax", "ecx", "edx", "ebx", "esp", "ebp", "esi", "edi", "r8d", "r9d", "r10d", "r11d", "r12d", "r13d", "r14d", "r15d"]
def names16 : List String := ["ax", "cx", "dx", "bx", "sp", "bp", "si", "di", "r8w", "r9w", "r10w", "r11w", "r12w", "r13w", "r14w", "r15w"]
def names8 : List String := ["al", "cl", "dl", "bl", "spl", "bpl", "sil", "dil", "r8b", "r9b", "r10b", "r11b", "r12b", "r13b", "r14b", "r15b"]

def reg? (s : String) : Option Op :=
  if !s.startsWith "%" then none else
  let n := s.drop 1
  if n.startsWith "cr" then (n.drop 2).toNat?.map .ctl else
  if n.startsWith "xmm" then (n.drop 3).toNat?.map .xmm else
  match names64.findIdx? (· == n), names32.findIdx? (· == n), names16.findIdx? (· == n), names8.findIdx? (· == n) with
  | some i, _, _, _ => some (.reg i 64) | _, some i, _, _ => some (.reg i 32) | _, _, some i, _ => some (.reg i 16) | _, _, _, some i => some (.reg i 8) | _, _, _, _ => none

/-- `label`, `label+8`, `label-8` -/
def label (s : String) : Op :=
  match s.splitOn "+" with
  | [l, n] => match n.toInt? with | some n => .lab l n | none => .lab s 0
  | _ => match s.splitOn "-" with
    | [l, n] => match n.toInt? with | some n => .lab l (-n) | none => .lab s 0
    | _ => .lab s 0

def operand (s : String) : Except String Op := do
  if let some r := reg? s then return r
  if s.startsWith "$" then
    match (s.drop 1).toInt? with
    | some n => return .imm n
    | none => throw s!"the operand {s}"
  if s.startsWith "%gs:" then match (s.drop 4).toInt? with | some n => return .gs n | none => throw s!"the operand {s}"
  if s.endsWith "(%rip)" then return label (s.dropRight 6)
  match s.splitOn "(" with
  | [d, r] =>
    let d := if d == "" then some 0 else d.toInt?
    let some d := d | throw s!"the operand {s}"
    let r64 (x : String) : Except String Nat := match reg? x with | some (.reg n 64) => .ok n | _ => .error s!"the operand {s}"
    match ((r.dropRight 1).splitOn ",").map String.trim with
    | [b] => return .mem (some (← r64 b)) none d
    | [b, i] => return .mem (some (← r64 b)) (some (← r64 i, 1)) d
    | [b, i, k] =>
      let some k := k.toNat? | throw s!"the operand {s}"
      let base ← if b == "" then pure none else some <$> r64 b
      return .mem base (some (← r64 i, k)) d
    | _ => throw s!"the operand {s}"
  | _ => return label s

def splitArgs (s : String) : List String := Id.run do
  let mut out := []; let mut cur := ""; let mut d := 0
  for c in s.toList do
    if c == ',' && d == 0 then out := cur.trim :: out; cur := ""
    else
      if c == '(' then d := d + 1
      if c == ')' then d := d - 1
      cur := cur.push c
  if !cur.trim.isEmpty then out := cur.trim :: out
  return out.reverse

/-- One name for each condition. -/
def cond (c : String) : Option Nat :=
  [("o", 0), ("no", 1), ("b", 2), ("c", 2), ("nae", 2), ("ae", 3), ("nb", 3), ("nc", 3), ("e", 4), ("z", 4), ("ne", 5), ("nz", 5), ("be", 6), ("na", 6), ("a", 7), ("nbe", 7),
   ("s", 8), ("ns", 9), ("p", 10), ("np", 11), ("l", 12), ("nge", 12), ("ge", 13), ("nl", 13), ("le", 14), ("ng", 14), ("g", 15), ("nle", 15)].lookup c

partial def parse (t : String) : Except String Ins := do
  if t.startsWith "lock " then let i ← parse (t.drop 5).trim; return { i with op := "lock " ++ i.op }
  let op := t.takeWhile (fun c => !c.isWhitespace)
  let rest := (t.drop op.length).trim
  if op.startsWith "j" && op ≠ "jmp" then
    let some c := cond (op.drop 1) | throw s!"the instruction {t}"
    return { op := s!"j{c}", args := [label rest] }
  if op == "call" || op == "jmp" then
    if rest.startsWith "*" then return { op := op ++ "*", args := [← operand (rest.drop 1)] }
    return { op, args := [label rest] }
  let args ← (splitArgs rest).mapM operand
  if op.startsWith "set" then
    let some c := cond (op.drop 3) | throw s!"the instruction {t}"
    return { op := s!"set{c}", args }
  let op := if op == "salq" then "shlq" else if op == "movabsq" then "movq" else op
  -- a shift with no number is by 1
  let args := if ["shlq", "shrq", "sarq"].contains op && args.length == 1 then .imm 1 :: args else args
  return { op, args }

/-! ## The bytes -/
structure S where
  b : ByteArray
  /-- the place in the file, and the address of the first byte of the part -/
  p : Nat
  delta : Int

abbrev D := StateT S (Except String)
def byte : D Nat := do
  let s ← get
  if h : s.p < s.b.size then set { s with p := s.p + 1 }; return (s.b[s.p]'h).toNat else throw "the bytes end"
def number (k : Nat) (signed := true) : D Int := do
  let mut n : Nat := 0
  for i in [0:k] do n := n + (← byte) * 256 ^ i
  return if signed && n ≥ 256 ^ k / 2 then (n : Int) - (256 ^ k : Nat) else n
def here : D Int := do let s ← get; return (s.p : Int) + s.delta

structure Rex where
  w : Bool := false
  r : Nat := 0
  x : Nat := 0
  b : Nat := 0

/-- The byte that says the operands: the number in its middle, and the operand. `after`: how many bytes of the instruction come after it. -/
def modrm (rex : Rex) (bits : Nat) (after : Nat := 0) (xmm := false) : D (Nat × Op) := do
  let m ← byte
  let md := m / 64; let mid := m / 8 % 8 + rex.r; let rm := m % 8
  if md == 3 then return (mid, if xmm then .xmm (rm + rex.b) else .reg (rm + rex.b) bits)
  let mut b : Option Nat := some (rm + rex.b); let mut i : Option (Nat × Nat) := none; let mut noBase := false
  if rm == 4 then
    let s ← byte
    let ix := s / 8 % 8 + rex.x
    if ix ≠ 4 then i := some (ix, 2 ^ (s / 64))
    b := some (s % 8 + rex.b)
    if s % 8 == 5 && md == 0 then b := none; noBase := true
  else if rm == 5 && md == 0 then
    let d ← number 4
    return (mid, .at_ ((← here) + after + d))
  let d ← if md == 1 then number 1 else if md == 2 || noBase then number 4 else pure 0
  return (mid, .mem b i d)

def group : List String := ["add", "or", "adc", "sbb", "and", "sub", "xor", "cmp"]
def suffix (bits : Nat) : String := if bits == 64 then "q" else if bits == 32 then "l" else if bits == 16 then "w" else "b"

/-- One instruction. -/
def decode : D Ins := do
  let mut c ← byte
  let mut p66 := false; let mut pf3 := false; let mut gs := false
  let mut lock := false
  while c == 0x66 || c == 0xF3 || c == 0x65 || c == 0xF0 do
    if c == 0xF0 then lock := true else if c == 0x66 then p66 := true else if c == 0xF3 then pf3 := true else gs := true
    c ← byte
  let mut rex : Rex := {}
  if 0x40 ≤ c && c < 0x50 then
    rex := { w := c / 8 % 2 == 1, r := 8 * (c / 4 % 2), x := 8 * (c / 2 % 2), b := 8 * (c % 2) }
    c ← byte
  let bits := if rex.w then 64 else if p66 then 16 else 32
  let q := suffix bits
  let ins (op : String) (args : List Op) : D Ins := return { op := (if lock then "lock " else "") ++ op, args }
  if pf3 then if c == 0x90 then return ← ins "pause" [] else throw "a prefix F3"
  if gs then
    let (r, m) ← (if c == 0x8B then modrm rex bits else throw "a prefix 65")
    match m with | .mem none none d => return ← ins ("mov" ++ q) [.gs d, .reg r bits] | _ => throw "a prefix 65"
  -- the eight operations, with their forms
  if c < 0x40 && c % 8 < 6 then
    let op := group.getD (c / 8) "?"
    match c % 8 with
    | 0 => let (r, m) ← modrm rex 8; return ← ins (op ++ "b") [.reg r 8, m]
    | 1 => let (r, m) ← modrm rex bits; return ← ins (op ++ q) [.reg r bits, m]
    | 2 => let (r, m) ← modrm rex 8; return ← ins (op ++ "b") [m, .reg r 8]
    | 3 => let (r, m) ← modrm rex bits; return ← ins (op ++ q) [m, .reg r bits]
    | 4 => return ← ins (op ++ "b") [.imm (← number 1), .reg 0 8]
    | _ => return ← ins (op ++ q) [.imm (← number 4), .reg 0 bits]
  if 0x50 ≤ c && c < 0x58 then return ← ins "pushq" [.reg (c - 0x50 + rex.b) 64]
  if 0x58 ≤ c && c < 0x60 then return ← ins "popq" [.reg (c - 0x58 + rex.b) 64]
  if 0x70 ≤ c && c < 0x80 then let d ← number 1; return ← ins s!"j{c - 0x70}" [.at_ ((← here) + d)]
  if 0xB8 ≤ c && c < 0xC0 then
    -- the short form fills the upper half with 0
    if rex.w then return ← ins "movq" [.imm (← number 8), .reg (c - 0xB8 + rex.b) 64]
    let n ← number 4 false
    return ← ins "mov32" [.imm n, .reg (c - 0xB8 + rex.b) 32]
  match c with
  | 0x69 => let (r, m) ← modrm rex bits 4; let n ← number 4; ins ("imul" ++ q) [.imm n, m, .reg r bits]
  | 0x6B => let (r, m) ← modrm rex bits 1; let n ← number 1; ins ("imul" ++ q) [.imm n, m, .reg r bits]
  | 0x68 => ins "pushq" [.imm (← number 4)]
  | 0x6A => ins "pushq" [.imm (← number 1)]
  | 0x80 => let (r, m) ← modrm { rex with r := 0 } 8 1; let n ← number 1; ins (group.getD r "?" ++ "b") [.imm n, m]
  | 0x81 => let (r, m) ← modrm { rex with r := 0 } bits 4; let n ← number 4; ins (group.getD r "?" ++ q) [.imm n, m]
  | 0x83 => let (r, m) ← modrm { rex with r := 0 } bits 1; let n ← number 1; ins (group.getD r "?" ++ q) [.imm n, m]
  | 0x84 => let (r, m) ← modrm rex 8; ins "testb" [.reg r 8, m]
  | 0x85 => let (r, m) ← modrm rex bits; ins ("test" ++ q) [.reg r bits, m]
  | 0x86 => let (r, m) ← modrm rex 8; ins "xchgb" [.reg r 8, m]
  | 0x87 => let (r, m) ← modrm rex bits; ins ("xchg" ++ q) [.reg r bits, m]
  | 0x88 => let (r, m) ← modrm rex 8; ins "movb" [.reg r 8, m]
  | 0x89 => let (r, m) ← modrm rex bits; ins ("mov" ++ q) [.reg r bits, m]
  | 0x8A => let (r, m) ← modrm rex 8; ins "movb" [m, .reg r 8]
  | 0x8B => let (r, m) ← modrm rex bits; ins ("mov" ++ q) [m, .reg r bits]
  | 0x8D => let (r, m) ← modrm rex bits; ins ("lea" ++ q) [m, .reg r bits]
  | 0x90 => ins "nop" []
  | 0x99 => ins (if rex.w then "cqto" else "cltd") []
  | 0xA8 => ins "testb" [.imm (← number 1), .reg 0 8]
  | 0xA9 => ins ("test" ++ q) [.imm (← number 4), .reg 0 bits]
  | 0xC0 | 0xC1 | 0xD0 | 0xD1 | 0xD2 | 0xD3 =>
    let b := if c % 2 == 0 then 8 else bits
    let (r, m) ← modrm { rex with r := 0 } b (if c < 0xD0 then 1 else 0)
    let some op := [(4, "shl"), (5, "shr"), (7, "sar")].lookup r | throw "a shift of another kind"
    let n ← if c < 0xD0 then Op.imm <$> number 1 else pure (if c < 0xD2 then .imm 1 else .reg 1 8)
    ins (op ++ suffix b) [n, m]
  | 0xC3 => ins "ret" []
  | 0xC6 => let (_, m) ← modrm rex 8 1; let n ← number 1; ins "movb" [.imm n, m]
  | 0xC7 => let (_, m) ← modrm rex bits 4; let n ← number 4; ins ("mov" ++ q) [.imm n, m]
  | 0xCC => ins "int3" []
  | 0xCD => ins "int" [.imm (← number 1 false)]
  | 0xCF => ins (if rex.w then "iretq" else "iret") []
  | 0xE8 => let d ← number 4; ins "call" [.at_ ((← here) + d)]
  | 0xE9 => let d ← number 4; ins "jmp" [.at_ ((← here) + d)]
  | 0xEB => let d ← number 1; ins "jmp" [.at_ ((← here) + d)]
  | 0xEE => ins "outb" [.reg 0 8, .reg 2 16]
  | 0xEC => ins "inb" [.reg 2 16, .reg 0 8]
  | 0xEF => ins (if p66 then "outw" else "outl") [.reg 0 bits, .reg 2 16]
  | 0xED => ins (if p66 then "inw" else "inl") [.reg 2 16, .reg 0 bits]
  | 0xF4 => ins "hlt" []
  | 0xFA => ins "cli" []
  | 0xFB => ins "sti" []
  | 0xF6 | 0xF7 =>
    let b := if c == 0xF6 then 8 else bits
    let s ← get
    let kind := if h : s.p < s.b.size then (s.b[s.p]'h).toNat / 8 % 8 else 0
    let (r, m) ← modrm { rex with r := 0 } b (if kind < 2 then (if b == 8 then 1 else 4) else 0)
    if r < 2 then let n ← number (if b == 8 then 1 else 4); ins ("test" ++ suffix b) [.imm n, m]
    else ins (["", "", "not", "neg", "mul", "imul", "div", "idiv"].getD r "?" ++ suffix b) [m]
  | 0xFE => let (r, m) ← modrm { rex with r := 0 } 8; ins (if r == 0 then "incb" else "decb") [m]
  | 0xFF =>
    let (r, m) ← modrm { rex with r := 0 } 64
    match r with
    | 0 => ins ("inc" ++ q) [m] | 1 => ins ("dec" ++ q) [m] | 2 => ins "call*" [m] | 4 => ins "jmp*" [m] | 6 => ins "pushq" [m] | _ => throw "FF of another kind"
  | 0x0F =>
    let d ← byte
    if 0x80 ≤ d && d < 0x90 then let n ← number 4; return ← ins s!"j{d - 0x80}" [.at_ ((← here) + n)]
    if 0x90 ≤ d && d < 0xA0 then let (_, m) ← modrm rex 8; return ← ins s!"set{d - 0x90}" [m]
    match d with
    | 0x01 => let (r, m) ← modrm rex 64; if r == 7 then ins "invlpg" [m] else if r == 3 then ins "lidt" [m] else throw "0F 01 of another kind"
    | 0x05 => ins "syscall" []
    | 0x0B => ins "ud2" []
    | 0x1F => let (_, _) ← modrm rex bits; ins "nop" []
    | 0x20 => let (r, m) ← modrm rex 64; ins "movq" [.ctl r, m]
    | 0x22 => let (r, m) ← modrm rex 64; ins "movq" [m, .ctl r]
    | 0x30 => ins "wrmsr" []
    | 0x31 => ins "rdtsc" []
    | 0x32 => ins "rdmsr" []
    | 0xC1 => let (r, m) ← modrm rex bits; ins ("xadd" ++ q) [.reg r bits, m]
    | 0xD4 => let (r, m) ← modrm rex 128 0 true; ins "paddq" [m, .xmm r]
    | 0xFB => let (r, m) ← modrm rex 128 0 true; ins "psubq" [m, .xmm r]
    | 0xEF => let (r, m) ← modrm rex 128 0 true; ins "pxor" [m, .xmm r]
    | 0xA2 => ins "cpuid" []
    | 0xAE => let m ← byte; if m == 0xF0 then ins "mfence" [] else throw "0F AE of another kind"
    | 0xAF => let (r, m) ← modrm rex bits; ins ("imul" ++ q) [m, .reg r bits]
    | 0xB6 => let (r, m) ← modrm rex 8; ins ("movzb" ++ q) [m, .reg r bits]
    | 0xB7 => let (r, m) ← modrm rex 16; ins ("movzw" ++ q) [m, .reg r bits]
    | 0x6C => let (r, m) ← modrm rex 128 0 true; ins "punpcklqdq" [m, .xmm r]
    | 0x6E => let (r, m) ← modrm rex bits; ins ("mov" ++ q) [m, .xmm r]
    | 0x7E => let (r, m) ← modrm rex bits; ins ("mov" ++ q) [.xmm r, m]
    | 0x70 => let (r, m) ← modrm rex 128 1 true; let n ← number 1; ins "pshufd" [.imm n, m, .xmm r]
    | _ => throw s!"the instruction 0F {d}"
  | _ => throw s!"the instruction {c}"

/-! ## Side by side -/
structure Run where
  /-- the address of each label -/
  labs : Std.HashMap String Int := {}
  /-- what has to be at an address: the label, its distance, the address that the bytes have, the line -/
  refs : Array (String × Int × Int × Nat) := #[]
  same : Nat := 0

/-- Does what the bytes say agree with the text? The addresses are looked at later. -/
def agree (t b : Ins) (line : Nat) : Except String (Array (String × Int × Int × Nat)) := do
  let two (x y : Op) : Option (Array (String × Int × Int × Nat)) :=
    match x, y with
    | .lab l d, .at_ a => some #[(l, d, a, line)]
    | .imm n, .imm m => if n == m || (n - m) % 18446744073709551616 == 0 then some #[] else none
    | x, y => if x == y then some #[] else none
  let all (l m : List Op) : Option (Array (String × Int × Int × Nat)) :=
    if l.length ≠ m.length then none else (l.zip m).foldl (fun r (x, y) => do return (← r) ++ (← two x y)) (some #[])
  -- a number in a byte or in 32 bits has the same bits written with a sign and without
  let near (x y : Op) (bits : Nat) : Bool := match x, y with | .imm n, .imm m => (n - m) % (2 ^ bits : Nat) == 0 | _, _ => false
  if t.op == b.op then
    if let some r := all t.args b.args then return r
    if ["testq", "testl", "testb", "xchgq", "xchgl", "xchgb"].contains t.op then if let some r := all t.args.reverse b.args then return r
    if let (x :: l, y :: m) := (t.args, b.args) then
      let bits := if t.op.endsWith "b" then 8 else if t.op.endsWith "l" then 32 else 64
      if near x y bits then if let some r := all l m then return r
    -- `imulq $k, %a` is `imulq $k, %a, %a`
    if t.op == "imulq" then if let ([k, d], [_, _, _]) := (t.args, b.args) then if let some r := all [k, d, d] b.args then return r
  -- the short way to write a number, or 0
  if t.op == "movq" && b.op == "mov32" then if let ([.imm n, .reg r 64], [.imm m, .reg s 32]) := (t.args, b.args) then if r == s && n == m then return #[]
  if t.op == "movl" && b.op == "mov32" then if let ([.imm n, .reg r 32], [.imm m, .reg s 32]) := (t.args, b.args) then if r == s && (n - m) % 4294967296 == 0 then return #[]
  if t.op == "xorq" && b.op == "xorl" then if let ([.reg r 64, .reg s 64], [.reg r' 32, .reg s' 32]) := (t.args, b.args) then if r == s && r' == r && s' == s then return #[]
  throw s!"line {line}: the text says {repr t}, the bytes say {repr b}"

partial def unescape : List Char → List Nat
  | '\\' :: 'x' :: a :: b :: r => (hex a * 16 + hex b) :: unescape r
  | '\\' :: a :: b :: c :: r =>
    if a.isDigit && b.isDigit && c.isDigit then ((a.toNat - 48) * 64 + (b.toNat - 48) * 8 + (c.toNat - 48)) :: unescape r else one a :: unescape (b :: c :: r)
  | '\\' :: a :: r => one a :: unescape r
  | c :: r => (String.toUTF8 c.toString).toList.map (·.toNat) ++ unescape r
  | [] => []
where
  one (a : Char) : Nat := match a with | 'n' => 10 | 't' => 9 | 'r' => 13 | '0' => 0 | 'e' => 27 | 'b' => 8 | 'f' => 12 | a => a.toNat
  hex (a : Char) : Nat := if a.isDigit then a.toNat - 48 else (a.toLower.toNat - 87)

def le (b : ByteArray) (p k : Nat) : Nat := (List.range k).foldl (fun n i => n + (b.get! (p + i)).toNat * 256 ^ i) 0

structure Part where
  name : String
  va : Nat
  size : Nat
  raw : Nat
  file : Nat

/-- The part of a program that a line of the text belongs to. -/
def kindOf (l : String) : Option String :=
  if l.startsWith ".section" then
    let n := (l.drop 8).trim
    some (if n.startsWith ".text" then ".text" else if n.startsWith ".rodata" then ".rdata" else if n.startsWith ".bss" then ".bss" else if n.startsWith ".data" then ".data" else n)
  else if l == ".text" then some ".text" else if l == ".data" then some ".data" else none

def check (asm : String) (b : ByteArray) : Except String String := do
  let pe := le b 0x3c 4
  if le b pe 4 ≠ 0x4550 then throw "not a program for Windows"
  let opt := pe + 24
  let base := le b (opt + 24) 8
  let parts := (List.range (le b (pe + 6) 2)).map fun i =>
    let s := opt + le b (pe + 20) 2 + 40 * i
    let name := String.mk (((List.range 8).map fun k => (b.get! (s + k))).takeWhile (· ≠ 0) |>.map fun c => Char.ofNat c.toNat)
    ({ name, size := le b (s + 8) 4, va := base + le b (s + 12) 4, raw := le b (s + 16) 4, file := le b (s + 20) 4 } : Part)
  let part (n : String) := parts.find? (·.name == n)
  let fileOf (a : Nat) : Option Nat := (parts.find? fun p => p.va ≤ a && a < p.va + p.raw).map fun p => a - p.va + p.file
  -- the functions of the system: which name stands at which place
  let mut imports : Std.HashMap Nat String := {}
  let cstr (p : Nat) : String := Id.run do
    let mut s := ""; let mut q := p
    for _ in [0:300] do
      let c := b.get! q
      if c == 0 then break
      s := s.push (Char.ofNat c.toNat); q := q + 1
    return s
  let dir := le b (opt + 112 + 8) 4
  if dir ≠ 0 then if let some d := fileOf (base + dir) then
    for k in [0:64] do
      let e := d + 20 * k
      let nameAt := le b (e + 12) 4
      if nameAt == 0 then break
      let some n := fileOf (base + nameAt) | throw "the table of the system's functions"
      let look := if le b e 4 ≠ 0 then le b e 4 else le b (e + 16) 4
      for j in [0:4096] do
        let some t := fileOf (base + look + 8 * j) | throw "the table of the system's functions"
        let v := le b t 8
        if v == 0 then break
        let some h := fileOf (base + v) | throw "the table of the system's functions"
        imports := imports.insert (base + le b (e + 16) 4 + 8 * j) (cstr n ++ "!" ++ cstr (h + 2))
  -- the walk, one place for each part
  let mut at_ : List (String × Nat) := parts.map fun p => (p.name, p.va)
  let mut sec := ".text"; let mut r : Run := {}; let mut room : Array (String × Nat) := #[]; let mut line := 0; let mut data := 0; let mut outside : Array String := #[]
  for l in asm.splitOn "\n" do
    line := line + 1
    -- a `#` begins a comment, but not in a text
    let t := (if l.trimLeft.startsWith ".asciz" || l.trimLeft.startsWith ".ascii" then l else l.takeWhile (· ≠ '#')).trim
    if t.isEmpty then continue
    if let some k := kindOf t then sec := k; continue
    let here := (at_.lookup sec).getD 0
    let move (n : Nat) := (sec, n) :: at_.filter (·.1 ≠ sec)
    if t.endsWith ":" then r := { r with labs := r.labs.insert (t.dropRight 1) here }; continue
    if t.startsWith ".extern" then outside := outside.push ((t.drop 7).trim.toLower); continue
    if t.startsWith ".need" || t.startsWith ".globl" then continue
    let some p := part sec | throw s!"line {line}: the program has no part {sec}"
    if t.startsWith ".lcomm" then
      match ((t.drop 6).trim.splitOn ",").map String.trim with
      | n :: k :: _ => match k.toNat? with | some k => room := room.push (n, k) | none => throw s!"line {line}: {t}"
      | _ => throw s!"line {line}: {t}"
      continue
    let off := here - p.va + p.file
    if t.startsWith ".balign" || t.startsWith ".p2align" || t.startsWith ".align" then
      let some n := ((((t.splitOn " ").filter (· ≠ "")).getD 1 "").splitOn ",").head!.trim.toNat? | throw s!"line {line}: {t}"
      let n := if t.startsWith ".p2align" then 2 ^ n else n
      let up := (here + n - 1) / n * n
      -- between two pieces of code there may stand nothing that does something
      let mut q := off
      while q < off + (up - here) do
        if [0, 0xCC].contains (b.get! q).toNat then q := q + 1 else
        match decode { b, p := q, delta := 0 } with
        | .ok ({ op := "nop", .. }, s) => q := s.p
        | _ => throw s!"line {line}: something stands where nothing should: {(List.range (up - here)).map fun k => (b.get! (off + k)).toNat}"
      if q ≠ off + (up - here) then throw s!"line {line}: something stands where nothing should"
      at_ := move up; continue
    if t.startsWith ".quad" || t.startsWith ".byte" || t.startsWith ".long" then
      let k := if t.startsWith ".quad" then 8 else if t.startsWith ".long" then 4 else 1
      let mut q := off
      for x in (splitArgs (t.drop 5)) do
        let v := le b q k
        match x.toInt? with
        | some n => if (n - (v : Int)) % (256 ^ k : Nat) ≠ 0 then throw s!"line {line}: the text says {x}, the bytes say {v}"
        | none => match label x with | .lab l d => r := { r with refs := r.refs.push (l, d, v, line) } | _ => throw s!"line {line}: {t}"
        q := q + k
      data := data + 1; at_ := move (here + (q - off)); continue
    if t.startsWith ".asciz" || t.startsWith ".ascii" then
      let s := (t.drop 6).trim
      let s := s.dropWhile (· ≠ '"')
      -- up to the quote that closes it
      let body := Id.run do
        let mut out := []; let mut esc := false
        for c in s.toList.drop 1 do
          if c == '"' && !esc then break
          esc := c == '\\' && !esc
          out := c :: out
        return out.reverse
      let bytes := unescape body ++ (if t.startsWith ".asciz" then [0] else [])
      let mut q := off
      for x in bytes do
        if (b.get! q).toNat ≠ x then throw s!"line {line}: a text with other bytes"
        q := q + 1
      data := data + 1; at_ := move (here + (q - off)); continue
    if t.startsWith "." then throw s!"line {line}: {t}"
    let i ← match parse t with | .ok i => pure i | .error e => throw s!"line {line}: {e}"
    match decode { b, p := off, delta := (p.va : Int) - p.file } with
    | .error e => throw s!"line {line}, {t}: {e}"
    | .ok (j, s) =>
      let refs ← agree i j line
      r := { r with refs := r.refs ++ refs, same := r.same + 1 }
      at_ := move (here + (s.p - off))
  -- a function of the system is called over a step of its own, behind the code: `jmp *place`
  let step_ (a : Nat) : Option String := do
    let q ← fileOf a
    match decode { b, p := q, delta := (a : Int) - q } with
    | .ok ({ op := "jmp*", args := [.at_ t] }, _) => imports[t.toNat]?
    | _ => none
  -- every address is the one of its label
  let sizes : Std.HashMap String Nat := room.foldl (fun m (n, k) => m.insert n k) {}
  let mut placed : Std.HashMap String Int := {}
  for (l, d, a, at') in r.refs do
    match r.labs[l]? with
    | some x => if x + d ≠ a then throw s!"line {at'}: {l} is at {x}, the bytes say {a - d}"
    | none =>
      if sizes.contains l then
        match placed[l]? with
        | some x => if x + d ≠ a then throw s!"line {at'}: {l} has two places"
        | none => placed := placed.insert l (a - d)
      else match (match imports[a.toNat]? with | some n => some n | none => step_ a.toNat) with
        | some n => if !n.toLower.endsWith ("!" ++ l.toLower) || !outside.contains n.toLower || d ≠ 0 then throw s!"line {at'}: {l} is {n} in the program"
        | none => throw s!"line {at'}: {l} is not in the text (address {a})"
  -- no two places of `.lcomm` overlap, and all are in the part that begins with nothing in it
  let ps := (placed.toArray.map fun (n, a) => (a, (sizes[n]?).getD 0, n)).qsort (fun a b => a.1 < b.1)
  if let some p := part ".bss" then
    for (a, k, n) in ps do if a < p.va || a + k > p.va + p.size then throw s!"{n} is outside its part"
  for i in [0:ps.size - 1] do
    let (a, k, n) := ps[i]!; let (c, _, m) := ps[i+1]!
    if a + k > c then throw s!"{n} and {m} overlap"
  let entry := base + le b (opt + 16) 4
  if r.labs["_start"]? ≠ some (entry : Int) then throw "the program does not begin at _start"
  -- nothing is left over at the end of the code
  let some p := part ".text" | throw "no code"
  let end_ := (at_.lookup ".text").getD 0
  let mut q := end_ - p.va + p.file
  while q < p.file + p.raw do
    if [0, 0x90, 0xCC].contains (b.get! q).toNat then q := q + 1 else
    match decode { b, p := q, delta := (p.va : Int) - p.file } with
    | .ok ({ op := "nop", .. }, s) => q := s.p
    | .ok ({ op := "jmp*", args := [.at_ t] }, s) => if imports.contains t.toNat then q := s.p else throw "there is code after the end of the text"
    | _ => throw "there is code after the end of the text"
  return s!"{r.same} instructions and {data} lines of data are in the program as they are in the text, {r.refs.size} addresses go to their labels, {ps.size} places in memory do not overlap"

elab "#lume_bytes" : command => do
  let some a ← liftIO (IO.getEnv "LUME_ASM") | logInfo "LUME_ASM and LUME_EXE name the text and the program"; return
  let some e ← liftIO (IO.getEnv "LUME_EXE") | logInfo "LUME_ASM and LUME_EXE name the text and the program"; return
  match check (← liftIO (IO.FS.readFile a)) (← liftIO (IO.FS.readBinFile e)) with
  | .ok s => logInfo m!"{e}: {s}"
  | .error s => logError m!"NOT THE SAME {e}: {s}"

end LumeBytes

open LumeBytes in
#lume_bytes
