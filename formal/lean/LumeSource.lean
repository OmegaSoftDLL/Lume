/-
  formal/lean/LumeSource.lean: the contracts and the laws, proven from the source itself.

      lean -o LumeCert.olean LumeCert.lean;  lean -o LumeAsm.olean LumeAsm.lean
      LUME_SRC=app.src LEAN_PATH=. lean LumeSource.lean

  LumeCert.lean confirms the terms of a certificate, and trusts that the terms are the ones of the program. This file needs no certificate and nothing of
  Lume running: it reads the text of the program, works out what each contract and each law says, and has Lean prove it. So it closes the way from the source.

  What a theorem says: for all numbers that the `requires` allow, on every way through the body, if the function gives an answer then each `ensures` is true
  of it; and a law is true for all numbers, wherever its two sides have a value. Where the function calls itself, or one that is not opened here, the
  answer of the call is any number that its own `ensures` allow, where its `requires` hold: this is right for a run that ends, and says nothing of whether it ends.
  A `requires` that can never hold is reported EMPTY. What is not read is named, never passed.

  A text, a list, a record or a value of an enum is, for the prover, a number that stands for it: the same one for the same value and another one for
  another. Its fields, its constructor, its parts and its length are functions of that number of which nothing is known but what the source says.
  This can only refuse too much. A call is a function of what it is given only when all that it calls is read here or is a builtin that has no effect:
  else the claim is left out (a function that reads state is no function of mathematics).
-/
import LumeCert
import LumeAsm
import Std.Data.HashSet
open Lean Elab Command LumeAsm

namespace LumeSource

/-- In a text of LumeAsm, the division of LumeCert, whose facts the prover knows. -/
def words (t : T) : T :=
  [("(tdiv ", "(LumeCert.vdiv "), ("(F_bit_and ", "(LumeCert.band "), ("(F_bit_or ", "(LumeCert.bor "), ("(F_bit_xor ", "(LumeCert.bxor ")].foldl
    (fun t (a, b) => t.replace a b) t

/-- `0 ≤ a → 0 ≤ b → 0 ≤ a * b`, the product written out. -/
macro "lume_product" : tactic => `(tactic| (
  rename_i h1 h2
  have h := Int.mul_nonneg h1 h2
  simp only [Int.sub_mul, Int.mul_sub, Int.add_mul, Int.mul_add, Int.neg_mul, Int.mul_neg, Int.one_mul, Int.mul_one, Int.sub_eq_add_neg, Int.mul_comm, Int.mul_assoc, Int.mul_left_comm] at h ⊢
  omega))

def prove (vars : List String) (fs : List (String × Nat)) (stmt : T) (by_ : String := "first | (intros; omega) | lume_auto") : CommandElabM (Except String Unit) := do
  let fb := " ".intercalate (fs.map fun (f, n) => s!"({if f.startsWith "W_" then f else "F_" ++ f} : {String.join (List.replicate n "Int → ")}Int)")
  let q := if vars.isEmpty then "" else s!"∀ {" ".intercalate (vars.map fun v => s!"({v} : Int)")}, "
  let text := s!"set_option maxHeartbeats 400000 in\ntheorem claim {fb} : {q}{words stmt} := by {by_}"
  match Parser.runParserCategory (← getEnv) `command text with
  | .error e => return .error s!"a statement Lean does not read: {e}"
  | .ok stx =>
    let before ← get
    modify fun s => { s with messages := {} }
    try elabCommand stx catch e => set before; return .error (← e.toMessageData.toString)
    let errs := (← get).messages.toList.filter (·.severity == .error)
    if let some m := errs.head? then
      let t ← m.data.toString
      set before
      return .error (t.take 300)
    let axs ← liftCoreM (collectAxioms ((← getCurrNamespace) ++ `claim))
    set before
    match axs.find? (fun a => !allowed.contains a) with
    | some a => return .error s!"rests on {a}"
    | none => return .ok ()

/-! ## Types -/
structure Decl where
  params : List String := []
  fields : List (String × Ty) := []
  cons : List (String × List Ty) := []
  alias_ : Option Ty := none
  deriving Inhabited

def built : List (String × Decl) := [
  ("Option", { params := ["a"], cons := [("Some", [.mk "a" []]), ("None", [])] }),
  ("Result", { params := ["a", "b"], cons := [("Ok", [.mk "a" []]), ("Err", [.mk "b" []])] })]

/-- `type R = {x: int, ..}`, `type E[a] = A(int, a) | B`, `type N = int` -/
def decl : P (String × Decl) := do
  want "type"; let n ← next
  let mut ps := []
  if (← peek) == "[" then
    let _ ← next
    while (← peek) ≠ "]" do
      ps := ps ++ [← next]
      if (← peek) == "," then let _ ← next
    want "]"
  want "="
  if (← peek) == "{" then
    let _ ← next
    let mut fs := []
    while (← peek) ≠ "}" do
      let f ← next; want ":"; fs := fs ++ [(f, ← type_)]
      if (← peek) == "," then let _ ← next
    return (n, { params := ps, fields := fs })
  -- `type R = record` with its fields on the lines below
  if (← peek) == "record" then
    let _ ← next
    let mut fs := []
    while (← peek) ≠ "\n" do
      let f ← next; want ":"; fs := fs ++ [(f, ← type_)]
      if (← peek) == "," then let _ ← next
    return (n, { params := ps, fields := fs })
  if (← peek) == "enum" then let _ ← next
  if (← peek) == "|" then let _ ← next
  let mut cs := []
  while (← peek) ≠ "\n" do
    let c ← next
    unless isName c && (c.get 0).isUpper do throw "another form of type"
    let mut l := []
    if (← peek) == "(" then
      let _ ← next
      while (← peek) ≠ ")" do
        let st ← get
        let _ ← next
        if (← peek) == ":" then let _ ← next else set st
        l := l ++ [← type_]
        if (← peek) == "," then let _ ← next
      want ")"
    cs := cs ++ [(c, l)]
    if (← peek) == "|" then let _ ← next else if (← peek) ≠ "\n" then throw "another form of type"
  match cs with
  | [(c, [])] => return (n, { params := ps, alias_ := some (.mk c []) })
  | _ => return (n, { params := ps, cons := cs })

def decls (src : String) (ls : List String := tokens src) : List (String × Decl) := Id.run do
  let mut out := built; let mut cur : List String := []
  for w in ls ++ ["\n"] do
    if w == "\n" then
      let c := cur.reverse
      let c := c.dropWhile fun w => ["pub", "priv", "unsafe"].contains w
      -- `fn f[T](..)`: what stands for a type is no parameter
      let c := if c[0]? == some "fn" && c[2]? == some "[" then c.take 2 ++ ((c.drop 2).dropWhile (· != "]")).drop 1 else c
      if c.head? == some "type" then if let .ok (d, _) := decl.run (c ++ ["\n"]) then out := d :: out
      cur := []
    else cur := w :: cur
  return out

partial def Ty.put (m : List (String × Ty)) : Ty → Ty
  | .mk n [] => (m.lookup n).getD (.mk n [])
  | .mk n l => .mk n (l.map (Ty.put m))

/-! ## Values -/
inductive V where
  /-- a whole number, or a truth value as 0 and 1 -/
  | num (s : Sum)
  /-- any other value, by the number that stands for it -/
  | code (c : T) (t : Ty)
  | recd (l : List (String × V)) (t : Ty)
  | con (n : String) (l : List V) (t : Ty)
  deriving Inhabited

structure Ctx where
  types : List (String × Decl)
  /-- functions read, that are functions of what they are given -/
  fns : List Fun
  /-- the ones whose body takes the place of a call -/
  plain : List Fun
  /-- whether a call on a value with its constructor in plain sight is opened -/
  onCon : Bool := true
  /-- whether a long value gets a name -/
  short : Bool := false
  /-- functions that may read or change the world outside, by how many things they are given and what they give -/
  effects : List (String × Nat × Ty) := []
  /-- a function whose calls are written down among what holds on a way, as `#c` and what it is given -/
  watch : Option String := none
  /-- whether the ways on which a condition is true are one way, that says so of one of them; and the ways on which it is false -/
  merged : Bool := false
  /-- whether a value with no type written may be of every kind in a sum or a comparison of size (`true`), or is read as a number there -/
  every : Bool := false
  /-- the constants of the file that are made when the program begins, in their order -/
  made : List String := []
  /-- whether what is written in two arms has a type only when both have it -/
  strict : Bool := false
  /-- functions whose answer is always `Ok(..)` or `Err(..)`: `resultsOf` -/
  results : List String := []
  /-- whether `a > b` is `b < a`, and `a >= b` is `b <= a`, of values that are ordered by the runtime: so it is from Lume 1.3 on, where a number that is no number is ordered with nothing -/
  turned : Bool := false
  /-- whether a value that is one of a few, by what holds, gets a name where it is made (`oneValue`) -/
  aside : Bool := false

/-- Whether an expression always gives `Ok(..)` or `Err(..)`. -/
partial def isResult (fs : List String) : E → Bool
  | .call f _ => f == "__lume_ok" || f == "Ok" || f == "Err" || f == "ctfail" || fs.contains f
  | .ite _ a b => isResult fs a && isResult fs b
  | .let_ _ _ b => isResult fs b
  | .mtch _ l => !l.isEmpty && l.all fun (_, _, b) => isResult fs b
  | _ => false
/-- The functions whose answer always is one. A call of the function itself is taken for one: every run ends on a way without that call. -/
def resultsOf (fs : List Fun) : List String := (fs.filter fun f => isResult [f.name] f.body).map (·.name)
/-- Whether an expression always gives `Some(..)` or `None`, and the functions whose answer always is one: they stand in the same list with a `?` before the name. -/
partial def isOption (fs : List String) : E → Bool
  | .call f _ => f == "__lume_some" || f == "Some" || f == "None" || f == "ctfail" || fs.contains f
  | .var v => v == "None"
  | .ite _ a b => isOption fs a && isOption fs b
  | .let_ _ _ b => isOption fs b
  | .mtch _ l => !l.isEmpty && l.all fun (_, _, b) => isOption fs b
  | _ => false
def optionsOf (fs : List Fun) : List String := (fs.filter fun f => isOption [f.name] f.body).map ("?" ++ ·.name)
/-- Whether a text is a call of one of them, or is `Ok(..)` or `Err(..)` itself; `__lume_ok` gives back what it is given then. -/
def isResultOf (fs : List String) (t : String) : Bool := t.startsWith "(F_" && (let g := (t.drop 3).takeWhile (· != ' '); g == "con_Ok" || g == "con_Err" || fs.contains g)
/-- The same of `Some(..)` and `None`, for `__lume_some`. -/
def isOptionOf (fs : List String) (t : String) : Bool := t.startsWith "(F_" && (let g := (t.drop 3).takeWhile (· != ' '); g == "con_Some" || g == "con_None" || fs.contains ("?" ++ g))

/-- Ways that end in the same number, as one. What is only the meaning of a name is said on its own. -/
def oneWay (l : List (List T × Int)) : Option (List T) :=
  let def_ (h : T) := (h.startsWith "(d" || h.startsWith "(u") && (match h.splitOn " = " with | d :: _ => (d.drop 2).all Char.isDigit | [] => false)
  match l with
  | [] => none
  | [(h, _)] => some h
  | l => if l.any fun (h, _) => h.any (·.startsWith "#") then none else
    let ands (h : List T) : T := match h.filter (!def_ ·) with | [] => "True" | h => "(" ++ " ∧ ".intercalate h ++ ")"
    some (((l.flatMap (·.1)).filter def_).eraseDups ++ ["(" ++ " ∨ ".intercalate (l.map fun (h, _) => ands h) ++ ")"])

/-- The parts of `(a ∨ b ∨ ..)` or `(a ∧ b ∧ ..)`: what stands between the signs that are in no other brackets. -/
def partsBy (op : Char) (t : T) : List T := Id.run do
  if !t.startsWith "(" || !t.endsWith ")" then return [t]
  let mut d := 0; let mut now := ""; let mut out := #[]
  for c in ((t.drop 1).dropRight 1).toList do
    if c == '(' then d := d + 1
    if c == ')' then
      -- the first bracket is not closed by the last one
      if d == 0 then return [t]
      d := d - 1
    if c == op && d == 0 then out := out.push now.trim; now := "" else now := now.push c
  return if out.isEmpty then [t] else (out.push now.trim).toList
/-- Whether the first bracket of a text is closed by its last one. -/
def closed (t : T) : Bool := t.startsWith "(" && t.endsWith ")" && Id.run do
  let mut d := 0; let mut k := 0; let n := t.length
  for c in t.toList do
    k := k + 1
    if c == '(' then d := d + 1
    if c == ')' then d := d - 1
    if d == 0 && k < n then return false
  return true
/-- A thing that is asked as the ways in which it holds, each a list of things with no `∨` between them. -/
partial def waysToHold (t : T) : List (List T) :=
  if t.startsWith "(¬" then [[t]] else
  match partsBy '∨' t with
  | [_] => match partsBy '∧' t with
    | [_] => let x := (t.drop 1).dropRight 1; if closed t && closed x then waysToHold x else [[t]]
    | l => l.foldl (fun out x => let ws := waysToHold x; if out.length * ws.length > 32 then [[t]] else out.flatMap fun h => ws.map (h ++ ·)) [[]]
  | l => l.flatMap waysToHold

def unknown : Ty := .mk "?" []
def intT : Ty := .mk "int" []
def listOf (t : Ty) : Ty := .mk "list" [t]

/-- Types that say what their values are: these, and the ones that the file states. Of any other name (`any`, a letter for a type) a value may be of every kind. -/
def said : List String := ["int", "bool", "str", "f64", "dec", "list", "fn", "tuple", "{}", "#", ""]

partial def valueOf (cx : Ctx) (t : Ty) (c : T) : V :=
  match t with
  | .mk "int" [] | .mk "bool" [] => .num (.name c)
  | .mk n l => match cx.types.lookup n with
    | some d => match d.alias_ with
      | some a => if a == t then .code c t else valueOf cx (Ty.put (d.params.zip l) a) c
      | none => .code c t
    | none => .code c (if said.contains n then t else unknown)

/-- A text as a number: another text, another number. -/
partial def bytes : List Char → List Nat
  | '\\' :: 'x' :: a :: b :: r => (hex a * 16 + hex b) :: bytes r
  | '\\' :: a :: b :: c :: r =>
    if a.isDigit && b.isDigit && c.isDigit then ((a.toNat - 48) * 64 + (b.toNat - 48) * 8 + (c.toNat - 48)) :: bytes r else one a :: bytes (b :: c :: r)
  | '\\' :: a :: r => one a :: bytes r
  | c :: r => (String.toUTF8 c.toString).toList.map (·.toNat) ++ bytes r
  | [] => []
where
  one (a : Char) : Nat := match a with | 'n' => 10 | 't' => 9 | 'r' => 13 | '0' => 0 | 'e' => 27 | 'b' => 8 | 'f' => 12 | a => a.toNat
  hex (a : Char) : Nat := if a.isDigit then a.toNat - 48 else (a.toLower.toNat - 87)
/-- The number that some digits are, also when they are very many: by halves. -/
partial def digits (s : Substring) : Nat :=
  let n := s.bsize
  if n < 40 then s.foldl (fun k c => k * 10 + (c.toNat - 48)) 0 else let h := n / 2; digits (s.take h) * 10 ^ (n - h) + digits (s.drop h)
def digits? (s : String) : Option Nat := if !s.isEmpty && s.all (·.isDigit) then some (digits s.toSubstring) else none
/-- A number written out, in halves when it is long. -/
partial def written (n : Nat) : String :=
  if n.log2 < 400 then toString n else
  let k := n.log2 * 3 / 20
  let low := written (n % 10 ^ k)
  written (n / 10 ^ k) ++ "".pushn '0' (k - low.utf8ByteSize) ++ low
def signed? (s : String) : Option Int := if s.startsWith "-" then (digits? (s.drop 1)).map fun n => -(n : Int) else (digits? s).map fun n => (n : Int)
/-- The number that some bytes are, in halves too. -/
partial def bytesNumber (l : Array Nat) (a b : Nat) : Nat :=
  if b - a < 32 then (l.extract a b).foldl (fun n x => n * 256 + x) 0 else let h := (a + b) / 2; bytesNumber l a h * 256 ^ (b - h) + bytesNumber l h b
/-- The numbers of texts are past the ones of 64 bits. -/
def bytesCode (l : List Nat) : T := s!"({written (bytesNumber l.toArray 0 l.length + 256 ^ l.length + 18446744073709551616)} : Int)"
def textCode (s : String) : T := bytesCode (bytes (plainText ((s.drop 1).dropRight 1).toList))
where
  /-- in a text of the source a brace is written twice -/
  plainText : List Char → List Char
    | '\\' :: a :: r => '\\' :: a :: plainText r
    | '{' :: '{' :: r => '{' :: plainText r
    | '}' :: '}' :: r => '}' :: plainText r
    | c :: r => c :: plainText r
    | [] => []

/-- The two parts of `(F_cat x y)`. Only `x` is gone through: `y` is the rest. -/
def cutCat (t : T) : Option (T × T) := Id.run do
  let start : String.Pos := ⟨7⟩; let mut p := start; let mut d := 0
  while p < t.endPos do
    let c := t.get p
    if c == '(' then d := d + 1 else if c == ')' then d := d - 1
    else if c == ' ' && d == 0 then return some (t.extract start p, t.extract (t.next p) ⟨t.endPos.byteIdx - 1⟩)
    p := t.next p
  return none

/-- One text after another. It is the same however the parts are put together, so it is written from the right, and texts that are known become one. -/
partial def catT (a b : T) : T :=
  let lit (t : T) : Option Nat := if t.startsWith "(" && t.endsWith " : Int)" then digits? ((t.drop 1).dropRight 7) else none
  let two (t : T) : Option (T × T) := if t.startsWith "(F_cat " then cutCat t else none
  let base := 18446744073709551616
  -- the bytes of a known text are the digits after a first 1
  let size (n : Nat) : Nat := n.log2 / 8
  let join (x y : Nat) : T := let y := y - base; s!"({written ((x - base) * 256 ^ size y + (y - 256 ^ size y) + base)} : Int)"
  match two a with
  | some (x, y) => catT x (catT y b)
  | none => match lit a, lit b, two b with
    | some x, some y, _ => join x y
    | some x, none, some (y, z) => if x == base + 1 then b else match lit y with | some y => s!"(F_cat {join x y} {z})" | none => s!"(F_cat {a} {b})"
    | some x, none, none => if x == base + 1 then b else s!"(F_cat {a} {b})"
    | none, some y, _ => if y == base + 1 then a else s!"(F_cat {a} {b})"
    | _, _, _ => s!"(F_cat {a} {b})"

/-- Whether two of these cannot be together, as they are written: `(a = 1)` with `(a ≠ 1)` or with `(a = 2)`. -/
def clash (l : List T) : Bool :=
  let eqs := l.filterMap fun h => match h.splitOn " = " with | [a, b] => if a.contains '∨' || a.contains '∧' then none else some (a, b) | _ => none
  let nes := l.filterMap fun h => match h.splitOn " ≠ " with | [a, b] => some (a, b) | _ => none
  let isNum (b : T) := (!b.isEmpty && (b.dropRight 1).all (·.isDigit))
  eqs.any fun (a, b) => nes.contains (a, b) || (isNum b && eqs.any fun (c, d) => a == c && b != d && isNum d)

partial def codeOf : V → T
  | .num s => s.text
  | .code c _ => c
  | .recd l _ => let l := l.toArray.qsort (fun a b => a.1 < b.1) |>.toList; s!"(F_mk_{"_".intercalate (l.map (·.1))} {" ".intercalate (if l.isEmpty then ["0"] else l.map fun (_, v) => codeOf v)})"
  | .con n l _ => s!"(F_con_{n} {" ".intercalate (if l.isEmpty then ["0"] else l.map codeOf)})"

/-- Of a value that is a function, what it takes with it and which one it is: this is all that a call through the value looks at. -/
def madeText (t : T) : List T :=
  if t.startsWith "(F_mk___env___fn_id " then match (callsIn t).find? fun (f, xs) => t == s!"({f} {" ".intercalate xs})" with
    | some (_, [a, b]) => [a, b]
    | _ => [s!"(F_fld___env {t})", s!"(F_fld___fn_id {t})"]
  else [s!"(F_fld___env {t})", s!"(F_fld___fn_id {t})"]
def madeOf : V → List T
  | .recd l t => match l.lookup "__env", l.lookup "__fn_id" with | some a, some b => [codeOf a, codeOf b] | _, _ => madeText (codeOf (.recd l t))
  | x => madeText (codeOf x)

def isNum : V → Bool | .num _ => true | _ => false
/-- With no type written, a value in a sum or a comparison of size is a number. -/
def asNum : V → Except String Sum
  | .num s => .ok s
  | .code c (.mk "?" []) => .ok (.name c)
  | _ => .error "a value that is not a number where a number is asked for"

/-- When the time that a function has is over. -/
initialize until_ : IO.Ref Nat ← IO.mkRef 0
/-- A written number. -/
def literal? (t : T) : Option Int := if t.startsWith "(" && t.endsWith " : Int)" then signed? ((t.drop 1).dropRight 7) else none
/-- `(a < b)`, `(a = b)` and their like, in its parts; a 0 is written in one way. Read in one go, and nothing for what is no such text. -/
def relationIn (t : T) : Option (T × Char × T) := Id.run do
  if t.get 0 != '(' then return none
  let mut d : Int := 0; let mut p : String.Pos := 0; let mut at_ : Option (String.Pos × Char) := none
  while p < t.endPos do
    let c := t.get p
    if c == '(' then d := d + 1
    else if c == ')' then
      d := d - 1
      if d == 0 && t.next p < t.endPos then return none
    else if d == 1 then
      if c == '∨' || c == '∧' || c == '¬' || c == '→' then return none
      if c == '=' || c == '≠' || c == '<' || c == '≥' || c == '≤' || c == '>' then
        if at_.isSome then return none
        at_ := some (p, c)
    p := t.next p
  let some (q, c) := at_ | return none
  let zero (x : T) : T := if x == "((0 : Int))" then "0" else x
  let n := t.next (t.next q)
  if d != 0 || t.get (t.prev q) != ' ' || t.get (t.next q) != ' ' then return none
  return some (zero (t.extract (t.next 0) (t.prev q)), c, zero (t.extract n (t.prev t.endPos)))
@[noinline] def relationSeen (t : T) : IO (Option (T × Char × T)) := do
  if let some r := (← LumeAsm.readAlready.get).get? t then return r
  let r := relationIn t
  LumeAsm.readAlready.modify fun m => (if m.size > 100000 then {} else m).insert t r
  return r
unsafe def relationKept (t : T) : Option (T × Char × T) :=
  if t.utf8ByteSize < 80 then relationIn t else match unsafeIO (relationSeen t) with | .ok r => r | .error _ => relationIn t
@[implemented_by relationKept] def relation? (t : T) : Option (T × Char × T) := relationIn t
def related (a : T) (c : Char) (b : T) : T := s!"({a} {c} {b})"
/-- The one that cannot be together with the other. -/
def opposite (c : Char) : Char := match c with | '=' => '≠' | '≠' => '=' | '<' => '≥' | '≥' => '<' | '≤' => '>' | _ => '≤'
def opposite? (t : T) : Option T := (relation? t).map fun (a, c, b) => related a (opposite c) b
def plainly (t : T) : Option T := (relation? t).map fun (a, c, b) => related a c b
def numberIn (k : T) : Option Int := match signed? k with | some n => some n | none => (literal? k).orElse fun _ => literal? ((k.drop 1).dropRight 1)
/-- With a written number: what is held against it, the least and the greatest that it can be. -/
def boundsOf? : T × Char × T → Option (T × Option Int × Option Int) := fun (a, c, b) => do
  if b.length > 26 then none
  let k ← numberIn b
  match c with
  | '<' => some (a, none, some (k - 1)) | '≤' => some (a, none, some k) | '>' => some (a, some (k + 1), none) | '≥' => some (a, some k, none) | '=' => some (a, some k, some k) | _ => none
def bounds? (t : T) : Option (T × Option Int × Option Int) := (relation? t).bind boundsOf?
def tighter (l m : Option Int × Option Int) : Option Int × Option Int :=
  ((match l.1, m.1 with | some a, some b => some (max a b) | none, b => b | a, none => a), (match l.2, m.2 with | some a, some b => some (min a b) | none, b => b | a, none => a))
def noneBetween (l : Option Int × Option Int) : Bool := match l with | (some a, some b) => a > b | _ => false
/-- Whether no number is all that these say of it: each of the new ones is held against all that speak of the same value. -/
def outOfRange (known new : List T) : Bool :=
  let l := new.filterMap bounds?
  !l.isEmpty && (let k := known.filterMap bounds? ++ l
    l.any fun (a, _) => noneBetween (k.foldl (fun m (b, n) => if a == b then tighter m n else m) (none, none)))

abbrev Ways (α : Type) := List (List T × α)
def cap (l : Ways α) : Except String (Ways α) := if l.length > 3000 then .error "too many ways through the source" else .ok l
/-- The state of the world outside is a value too: `w0` at the start, `(W_f a w)` after the call `f(a)` in the state `w`. Among what holds on a way, `#w` and a
    state say in what state the way ends. -/
def worldOf (h : List T) : Option T := (h.reverse.find? (·.startsWith "#w")).map (·.drop 2)
def after (env : List (String × V)) (h : List T) : List (String × V) := match worldOf h with | some w => ("#w", .code w (.mk "#" [])) :: env | none => env
def each (env : List (String × V)) (l : Ways α) (f : List (String × V) → α → Except String (Ways β)) : Except String (Ways β) := do
  let mut out : List (Ways β) := []; let mut parts : Std.HashMap T (Option (T × Char × T)) := {}
  for (h, x) in l do
    let ways ← f (after env h) x
    if h.isEmpty || ways.length < 2 then out := ways.map (fun (g, y) => (h ++ g, y)) :: out else
      -- what is known until here is read once
      for t in h do if !parts.contains t then parts := parts.insert t (relation? t)
      let old := parts
      let said := h.filterMap fun t => (old.get? t).bind id
      let known : Std.HashSet T := said.foldl (fun m (a, c, b) => m.insert (related a c b)) {}
      let ranges := said.filterMap boundsOf?
      -- the same conditions come again for each of the ways before
      for (g, _) in ways do for t in g do if !parts.contains t then parts := parts.insert t (relation? t)
      let now := parts
      let no (g : List T) : Bool := let q := g.filterMap fun t => (now.get? t).bind id
        (q.any fun (a, c, b) => known.contains (related a (opposite c) b)) || (let l := q.filterMap boundsOf?; !l.isEmpty && l.any fun (a, _) => noneBetween ((ranges ++ l).foldl (fun m (b, n) => if a == b then tighter m n else m) (none, none)))
      out := ((ways.filter fun (g, _) => g.isEmpty || !no g).map fun (g, y) => (h ++ g, y)) :: out
  cap out.reverse.flatten

/-- Builtins with no effect, and what they give. -/
def builtins : List (String × Ty) := [("count", intT), ("str", .mk "str" []), ("bit_and", intT), ("bit_or", intT), ("bit_xor", intT), ("ct_eq", intT), ("ct_select", intT), ("bit_shl", intT),
  ("bit_shr", intT), ("slice", unknown), ("at", unknown), ("lidx", unknown), ("__lume_text", .mk "str" []), ("__lume_rec_update", unknown), ("contains", .mk "bool" []), ("starts_with", .mk "bool" []), ("ends_with", .mk "bool" []), ("__lume_isty", intT),
  ("chr", .mk "str" []), ("ord", intT), ("ord_at", intT), ("slicen", unknown), ("ctfail", unknown), ("toint", intT), ("f64", .mk "f64" []), ("f64_sqrt", .mk "f64" []), ("f64_pow", .mk "f64" []), ("f64_log", .mk "f64" []), ("f64_log10", .mk "f64" []), ("f64_exp", .mk "f64" []),
  ("f64_abs", .mk "f64" []), ("f64_sin", .mk "f64" []), ("f64_cos", .mk "f64" []), ("f64_floor", .mk "f64" []), ("f64_ceil", .mk "f64" []), ("f64_round", .mk "f64" []),
  ("f64_atan2", .mk "f64" []), ("f64_from_bits", .mk "f64" []), ("f64_int", intT), ("f64_bits", intT), ("f64_is_nan", .mk "bool" []), ("f64_str", .mk "str" []), ("__lume_kind", intT)]

/-- What is written so that it is true or false, and no number. -/
partial def saysTruth (cx : Ctx) : E → Bool
  | .tru _ | .not _ => true
  | .bin o _ _ => ["and", "or", "==", "!=", "<", "<=", ">", ">="].contains o
  | .let_ _ _ b => saysTruth cx b
  | .ite _ a b => saysTruth cx a && saysTruth cx b
  | .call f _ => match cx.fns.find? (·.name == f) with | some g => g.ret == .mk "bool" [] | none => builtins.lookup f == some (.mk "bool" [])
  | _ => false


def consOf (cx : Ctx) (c : String) : Option (String × Decl) := cx.types.find? fun (_, d) => d.cons.any (·.1 == c)

/-- An operation on the bits of two written numbers, worked out. -/
def onBits (f : String) (x y : Int) : Option Int :=
  let u (x : Int) : Nat := (x % 18446744073709551616).toNat
  let s (n : Nat) : Int := if n < 9223372036854775808 then n else (n : Int) - 18446744073709551616
  if x < -9223372036854775808 || x > 9223372036854775807 || y < -9223372036854775808 || y > 9223372036854775807 then none else
  match f with
  | "bit_and" => some (s (u x &&& u y)) | "bit_or" => some (s (u x ||| u y)) | "bit_xor" => some (s (u x ^^^ u y))
  | "bit_shl" => if 0 ≤ y && y < 63 && 0 ≤ x && x * 2 ^ y.toNat < 4611686018427387904 then some (x * 2 ^ y.toNat) else none
  | "bit_shr" => if 0 ≤ y && y < 63 && 0 ≤ x then some (x / 2 ^ y.toNat) else none
  | _ => none

/-- A written number, and the name of a long value: the same one wherever the same value is written. Who uses it has to check that no name is given to two values. -/
def longName (x : Sum) : Option (T × T) := let t := x.text; if t.length > 200 && !t.startsWith "(F_" && (literal? t).isNone then some (s!"d{hash t}", t) else none

/-- The quotient. Of a number and its opposite the quotients are opposite, so for a written divisor the one with a first part that is not negative is used. -/
def quotS (x y : Sum) : Sum :=
  if let (some a, some b) := (x.lit?, y.lit?.filter (· ≠ 0)) then .ofInt (a.tdiv b) else
  if y.lit?.isSome && (match x.ts with | (_, c) :: _ => c < 0 | [] => false) then (Sum.name s!"(tdiv {(x.scale (-1)).text} {y.text})").scale (-1) else .name s!"(tdiv {x.text} {y.text})"

/-- An operator of two values that may be of every kind, by the name it has here, and what is known of it: of two whole numbers it is the one of numbers. -/
def ofOp : List (String × String) := [("+", "plus"), ("-", "fminus"), ("*", "ftimes"), ("/", "fover"), ("%", "frest"), ("neg", "fneg")]
def written? (t : T) : Option Int := (literal? t).orElse fun _ => (signed? t).orElse fun _ => if t.startsWith "((" && t.endsWith "))" then literal? ((t.drop 1).dropRight 1) else none
def sumOf (t : T) : Sum := match written? t with | some n => .ofInt n | none => .name t
def opFact (f : T) (xs : List T) : Option T :=
  match xs with
  | [a, b] =>
    let (x, y) := (sumOf a, sumOf b)
    let no := s!"¬ {fitsT a} ∨ ¬ {fitsT b}"
    let v := s!"({f} {a} {b})"
    match f with
    | "F_plus" => some s!"({no} ∨ {v} = {(x.add y).text})"
    | "F_fminus" => some s!"({no} ∨ {v} = {(x.sub y).text})"
    | "F_ftimes" => some s!"({no} ∨ {v} = {(x.mul y).text})"
    | "F_fover" => some s!"({no} ∨ {y.text} = 0 ∨ {v} = {(quotS x y).text})"
    | "F_frest" => some s!"({no} ∨ {y.text} = 0 ∨ {v} = {(x.sub (y.mul (quotS x y))).text})"
    -- a number that is moved by no bit is the same; with both written the answer can be worked out
    | "F_bit_shl" | "F_bit_shr" | "F_bit_and" | "F_bit_or" | "F_bit_xor" => match x.lit?, y.lit? with
      | some m, some n => (onBits (f.drop 2) m n).map fun r => s!"({v} = {(Sum.ofInt r).text})"
      | _, some 0 => if f == "F_bit_shl" || f == "F_bit_shr" then some s!"({no} ∨ {v} = {x.text})" else none
      | _, _ => none
    | "F_forder" => some s!"({no} ∨ ({a} < {b} ∧ {v} < 0) ∨ ({a} = {b} ∧ {v} = 0) ∨ ({a} > {b} ∧ {v} > 0))"
    | _ => none
  | [a] => if f == "F_fneg" then some s!"(¬ {fitsT a} ∨ ({f} {a}) = {((sumOf a).scale (-1)).text})" else none
  | _ => none

/-- A state of the world outside, with a name when it is long: the state, and what the name stands for. -/
def stateName (t : T) : List T := if t.length > 120 then [s!"(u{hash t} = {t})", s!"#wu{hash t}"] else [s!"#w{t}"]

/-- What a call gives, where it is so long to write that it gets a name too: every value has in it all that came before, and what is used twice is written twice. -/
def longCall (c : T) : Option T := if c.utf8ByteSize > 1500 then some s!"u{hash c}" else none

/-- What a function that is done in place is given: what stands for an `f64` is made one. -/
def asGiven (g : Fun) (xs : List V) : List V := if g.types.length != xs.length then xs else (g.types.zip xs).map fun (t, x) =>
  if t != .mk "f64" [] then x else match x with
    | .code c (.mk "?" []) => .code s!"(F_f64 {c})" (.mk "f64" [])
    -- and so is a number that is written with a point
    | x => if (codeOf x).startsWith "(F_mk_coefficient_precision_scale " then .code s!"(F_f64 {codeOf x})" (.mk "f64" []) else x

/-- What `lumec` knows by the name to give a list. -/
def listGivers : List String := ["__lume_rev", "Cons", "__lume_p_range", "__lume_p_range1", "__lume_p_enumerate", "__lume_p_to_list", "__lume_p_keys", "__lume_p_list"]
/-- A value that is one of a few, by what holds, under one name, `F_if<number>`. What the name stands for is written down in the way itself, as `#b`: on each of the ways the value there.
    The conditions of two ways are never true together, so there is always such a value; where none of them is true nothing is said of it. -/
def oneValue (cx : Ctx) (env : List (String × V)) (l : Ways V) : Ways V := Id.run do
  if !cx.aside || l.length < 2 || l.length > 12 || l.any (fun (h, _) => h.any fun t => t.startsWith "#" && !t.startsWith "#b" && !t.startsWith "#w") then return l
  let t? : Option (Option Ty) := if l.all fun (_, v) => match v with | .num _ => true | _ => false then some none else
    let ts := l.map fun (_, v) => match v with | .num _ => none | .code _ t | .recd _ t | .con _ _ t => some t
    if ts.any (·.isNone) then none else some (some (if ts.all (· == ts.headD none) then (ts.headD none).getD unknown else unknown))
  let some t := t? | return l
  -- the state of the world after each of them
  let before := match env.lookup "#w" with | some (.code w _) => w | _ => "w0"
  let worlds := l.map fun (h, _) => (worldOf h).getD before
  -- what is said whichever way it is stays said
  let first := (l.headD ([], default)).1
  let aside (h : T) : Bool := h.startsWith "#b" || ((h.startsWith "(d" || h.startsWith "(u") && (match h.splitOn " = " with | d :: _ :: _ => (d.drop 2).all Char.isDigit && d.length > 4 | _ => false)) || (!h.startsWith "#" && first.contains h && l.all fun (g, _) => g.contains h)
  let whens := l.map fun (h, _) => h.filter fun t => !aside t && !t.startsWith "#w"
  if whens.any (·.isEmpty) then return l
  let pick (vs : List T) : T × List T :=
    if vs.all (· == vs.headD "") then (vs.headD "", []) else
      let text := "\x01".intercalate ((whens.zip vs).map fun (h, v) => "\x02".intercalate (v :: h))
      let c := s!"(F_if{hash text} 0)"
      (c, [s!"#b{c}\x01{text}"])
  let (c, m) := pick (l.map fun (_, v) => codeOf v)
  let (u, n) := pick worlds
  let v := if m.isEmpty then (l.headD ([], default)).2 else match t with | none => .num (.name c) | some t => .code c t
  return [((l.flatMap fun (h, _) => h.filter aside).eraseDups ++ m ++ n ++ (if u == before then [] else ["#w" ++ u]), v)]
/-- What such a name stands for, read again. -/
def oneOf? (h : T) : Option (T × List (List T × T)) := if !h.startsWith "#b" then none else match (h.drop 2).splitOn "\x01" with
  | c :: l => some (c, l.map fun w => let p := w.splitOn "\x02"; (p.drop 1, p.headD ""))
  | [] => none
partial def eval (cx : Ctx) (deep : Nat) (env : List (String × V)) : E → Except String (Ways V)
  | .num n => return [([], .num (.ofInt n))]
  | .tru b => return [([], .num (.ofInt (if b then 1 else 0)))]
  -- `{x}` in a text is a value; `{` before something that begins no value is only a sign
  | .str s => return [([], .code (textCode s) (.mk "str" []))]
  | .var v => match env.lookup v with
    | some t => return [([], t)]
    | none => match consOf cx v with
      | some (n, d) => return [([], .con v [] (.mk n (d.params.map fun _ => unknown)))]
      | none => if v == "Nil" then return [([], .con "Nil" [] (listOf unknown))] else if cx.made.contains v then return [([], .code s!"(F_the_{v} 0)" unknown)] else throw s!"the name {v}"
  | .not a => do each env (← eval cx deep env a) fun env x => do
      let x ← asNum x
      if x.lit?.isNone && !saysTruth cx a then return [([s!"({x.text} = 0)"], .num (.ofInt 1)), ([s!"({x.text} ≠ 0)"], .num (.ofInt 0))]
      return [([], .num ((Sum.ofInt 1).sub x))]
  | .let_ v a b => do each env (oneValue cx env (← eval cx deep env a)) fun env x => eval cx deep ((v, x) :: env) b
  -- what a loop goes over: a list as it is, anything else as the list that the library makes of it
  -- of these `lumec` knows by the name that they are lists
  | .call "__lume_iter" [a] =>
    let isList := match a with | .call f _ => listGivers.contains f | _ => false
    if isList then eval cx deep env a else do each env (← eval cx deep env a) fun env x => do
      let list := match x with | .con c _ _ => c == "Nil" || c == "Cons" | .code _ (.mk "list" _) => true | _ => false
      if list then return [([], x)] else eval cx deep (("#it", x) :: env) (.call "__lume_p_list" [.var "#it"])
  -- asked the other way round: nothing has to be known of what `not` is asked of
  | .ite (.not c) a b => eval cx deep env (.ite c b a)
  | .ite c a b => do
    let l ← eval cx deep env c
    let nums := l.filterMap fun (h, x) => match x with | .num s => s.lit?.map (h, ·) | _ => none
    let l : Ways V := if cx.merged && l.length > 2 && nums.length == l.length then
        let (t, f) := nums.partition (·.2 ≠ 0)
        match oneWay t, oneWay f with
        | some g, some h => [(g, .num (.ofInt 1)), (h, .num (.ofInt 0))]
        | some g, none => if f.isEmpty then [(g, .num (.ofInt 1))] else l
        | none, some h => if t.isEmpty then [(h, .num (.ofInt 0))] else l
        | _, _ => l
      else l
    each env l fun env x => do
      let x ← asNum x
      match x.lit? with
      | some k => eval cx deep env (if k ≠ 0 then a else b)
      | none => return (← eval cx deep env a).map (fun (g, y) => (s!"({x.text} ≠ 0)" :: g, y)) ++ (← eval cx deep env b).map fun (g, y) => (s!"({x.text} = 0)" :: g, y)
  | .bin o a b => do
    if o == "and" || o == "or" then
      let stop : Int := if o == "and" then 0 else 1
      let (a, no) := match a with | .not c => (c, true) | _ => (a, false)
      each env (← eval cx deep env a) fun env x => do
        let x ← asNum x
        -- what stands last is a truth value too: of a number, whether it is not 0
        let rest := fun (h : List T) => do
          if saysTruth cx b then return (← eval cx deep env b).map fun (g, y) => (h ++ g, y)
          let mut out : Ways V := []
          for (g, y) in ← eval cx deep env b do
            let y ← asNum y
            out := out ++ match y.lit? with
              | some k => [(h ++ g, .num (.ofInt (if k ≠ 0 then 1 else 0)))]
              | none => [(h ++ g ++ [s!"({y.text} ≠ 0)"], .num (.ofInt 1)), (h ++ g ++ [s!"({y.text} = 0)"], .num (.ofInt 0))]
          return out
        match x.lit? with
        | some k => if (decide (k ≠ 0) != no) == (o == "or") then return [([], .num (.ofInt stop))] else rest []
        | none =>
          let (s, g) := if (o == "and") != no then ("=", "≠") else ("≠", "=")
          return ([s!"({x.text} {s} 0)"], .num (.ofInt stop)) :: (← rest [s!"({x.text} {g} 0)"])
    else each env (oneValue cx env (← eval cx deep env a)) fun env x => do each env (oneValue cx env (← eval cx deep env b)) fun _ y => do
      let two (h g : T) : Ways V := [([h], .num (.ofInt 1)), ([g], .num (.ofInt 0))]
      -- of two that are written it is plain which way it is
      let sure (b : Bool) : Ways V := [([], .num (.ofInt (if b then 1 else 0)))]
      let written_ (v : V) : Option Int := match v with | .num s => s.lit? | .code c _ => literal? c | _ => none
      let real' (v : V) : Bool := match v with | .recd l _ => l.any (·.1 == "coefficient") | .code _ (.mk t []) => t == "f64" || t == "dec" | _ => false
      let any_ (v : V) : Bool := cx.every && (match v with | .code _ (.mk "?" []) => true | _ => false)
      let text (v : V) : Bool := match v with | .code _ (.mk "str" []) => true | _ => false
      if (real' x || real' y) && ["==", "!="].contains o || (real' x || real' y || ((any_ x || any_ y) && !text x && !text y)) && ["<", "<=", ">", ">="].contains o then
        -- `F_fsame` is 1 or 0 and `F_forder` has the sign that the comparison of the runtime gives
        let e := s!"(F_fsame {codeOf x} {codeOf y})"; let c := s!"(F_forder {codeOf x} {codeOf y})"
        if cx.turned && (o == ">" || o == ">=") then
          let c := s!"(F_forder {codeOf y} {codeOf x})"
          return if o == ">" then two s!"({c} < 0)" s!"({c} ≥ 0)" else two s!"({c} ≤ 0)" s!"({c} > 0)"
        return match o with
          | "==" => two s!"({e} = 1)" s!"({e} = 0)" | "!=" => two s!"({e} = 0)" s!"({e} = 1)"
          | "<" => two s!"({c} < 0)" s!"({c} ≥ 0)" | "<=" => two s!"({c} ≤ 0)" s!"({c} > 0)" | ">" => two s!"({c} > 0)" s!"({c} ≤ 0)" | _ => two s!"({c} ≥ 0)" s!"({c} < 0)"
      -- the order of two texts is the one that the runtime gives
      if (text x || text y) && ["<", "<=", ">", ">="].contains o then
        if cx.turned && (o == ">" || o == ">=") then
          let c := s!"(F_torder {codeOf y} {codeOf x})"
          return if o == ">" then two s!"({c} < 0)" s!"({c} ≥ 0)" else two s!"({c} ≤ 0)" s!"({c} > 0)"
        let c := s!"(F_torder {codeOf x} {codeOf y})"
        return match o with | "<" => two s!"({c} < 0)" s!"({c} ≥ 0)" | "<=" => two s!"({c} ≤ 0)" s!"({c} > 0)" | ">" => two s!"({c} > 0)" s!"({c} ≤ 0)" | _ => two s!"({c} ≥ 0)" s!"({c} < 0)"
      if o == "==" || o == "!=" then
        unless isNum x == isNum y || (match x, y with | .code _ (.mk "?" []), _ | _, .code _ (.mk "?" []) => true | _, _ => false) do throw "two values of different types compared"
        let e := s!"({codeOf x} = {codeOf y})"; let n := s!"({codeOf x} ≠ {codeOf y})"
        if let (some a, some b) := (written_ x, written_ y) then return sure ((a == b) == (o == "=="))
        return if o == "==" then two e n else two n e
      -- numbers with a point: what the runtime makes of the two
      let real (v : V) : Bool := match v with | .recd l _ => l.any (·.1 == "coefficient") | .code _ (.mk t []) => t == "f64" || t == "dec" | _ => false
      -- a record whose type has its own meaning for an operator
      let own (v : V) : Bool := match v with | .recd l _ => !l.any (·.1 == "coefficient") | .code _ (.mk n _) => (match cx.types.lookup n with | some d => !d.fields.isEmpty | none => false) | _ => false
      if (real x || real y || own x || own y || ((any_ x || any_ y) && !text x && !text y)) && ["+", "-", "*", "/", "%", "neg"].contains o then
        let two' := if o == "neg" then codeOf y else s!"{codeOf x} {codeOf y}"
        -- of a number with a point, `-x` is `0 - x`
        if o == "neg" && real y then return [([], .code s!"(F_fminus {codeOf x} {codeOf y})" (.mk "f64" []))]
        let t : Ty := if own x || own y || !(real x || real y) then unknown else .mk "f64" []
        return [([], .code s!"(F_{(ofOp.lookup o).getD "?"} {two'})" t)]
      if o == "+%" || o == "-%" || o == "*%" then
        return [([], .num (.name s!"(F_{if o == "+%" then "wadd" else if o == "-%" then "wsub" else "wmul"} {codeOf x} {codeOf y})"))]
      if o == "+" && !(isNum x || isNum y) then
        let t := match x, y with | .code _ (.mk "str" []), _ | _, .code _ (.mk "str" []) => Ty.mk "str" [] | _, _ => .mk "" []
        -- the sum of two numbers, or one text after the other: which of the two is not known
        if t == .mk "" [] then return [([], .code s!"(F_plus {codeOf x} {codeOf y})" unknown)]
        return [([], .code (catT (codeOf x) (codeOf y)) t)]
      let x ← asNum x; let y ← asNum y
      let named (h : List T) (r : Sum) : Ways V := match if cx.short then longName r else none with
        | some (d, t) => [(h ++ [s!"({d} = {t})"], .num (.name d))]
        | none => [(h, .num r)]
      let sum (r : Sum) : Ways V := named (match r.lit? with | some k => if -9223372036854775808 ≤ k && k < 9223372036854775808 then [] else [fits r] | none => [fits r]) r
      let cmp (s n : T) := two s!"({x.text} {s} {y.text})" s!"({x.text} {n} {y.text})"
      -- beside the machine code both sides are written with the same one of the two; of a contract the quotient is asked for as it is written
      let q := if cx.short then quotS x y else .name s!"(tdiv {x.text} {y.text})"
      if let (some a, some b) := (x.lit?, y.lit?) then match o with
        | "<" => return sure (a < b) | "<=" => return sure (a ≤ b) | ">" => return sure (a > b) | ">=" => return sure (a ≥ b) | _ => pure ()
      let whole_ : List T := match y.lit? with | some k => if k ≠ 0 then [] else [s!"({y.text} ≠ 0)"] | none => [s!"({y.text} ≠ 0)"]
      match o with
      | "+" => return sum (x.add y) | "-" | "neg" => return sum (x.sub y) | "*" => return sum (x.mul y)
      | "/" => return named whole_ q
      | "%" => return named whole_ (x.sub (y.mul q))
      | "<" => return cmp "<" "≥" | "<=" => return cmp "≤" ">" | ">" => return cmp ">" "≤" | ">=" => return cmp "≥" "<"
      | _ => throw s!"the operator {o}"
  | .field e f => do
    each env (← eval cx deep env e) fun env x => match x with
      | .recd l _ => match l.lookup f with | some v => return [([], v)] | none => throw s!"the field {f}"
      | .code c t => do return [([], ← fieldOf t c f)]
      | _ => throw s!"the field {f}"
  | .rec_ l => do
    let ks := l.map (·.1)
    -- the type that has these fields, in the order it states them
    let d := cx.types.find? fun (_, d) => !d.fields.isEmpty && d.fields.length == ks.length && d.fields.all (fun (f, _) => ks.contains f)
    let l := match d with | some (_, d) => d.fields.filterMap fun (f, _) => l.find? (·.1 == f) | none => l
    let t := match d with | some (n, d) => Ty.mk n (d.params.map fun _ => unknown) | none => .mk "{}" []
    return (← many l).map fun (h, l) => (h, .recd l t)
  | .upd e l => do
    each env (← eval cx deep env e) fun env x => do
      let (old, t) ← match x with
        | .recd l t => pure (l, t)
        | .code c t@(.mk n _) => match cx.types.lookup n with
          | some d => if d.fields.isEmpty then throw "a change of a value that is no record" else pure (← d.fields.mapM fun (f, _) => do return (f, ← fieldOf t c f), t)
          -- which fields it has is known only when it runs: the runtime makes the new one
          | none => return (← many l env).map fun (h, new) => (h, .code s!"(F___lume_rec_update {c} {codeOf (.recd new unknown)})" unknown)
        | _ => throw "a change of a value that is no record"
      for (f, _) in l do if (old.lookup f).isNone then throw s!"the field {f}"
      return (← many l env).map fun (h, new) => (h, .recd (old.map fun (f, v) => (f, (new.lookup f).getD v)) t)
  | .list l => do
    return (← many (l.map ("", ·))).map fun (h, l) => (h, l.foldr (fun (_, x) t => .con "Cons" [x, t] (listOf unknown)) (.con "Nil" [] (listOf unknown)))
  | .mtch e l => do each env (← eval cx deep env e) fun env x => arms env l x []
  | .call f l => do
    each env (← many (l.map ("", ·))) fun env xs => do
      let xs := xs.map (·.2)
      let xs := match (cx.fns ++ cx.plain).find? (·.name == f) with
        | some g => if xs.length < g.params.length then xs ++ (g.defaults.drop xs.length).filterMap fun d => d.bind fun d => (match d with | .num n => some (.num (.ofInt n)) | .tru b => some (.num (.ofInt (if b then 1 else 0))) | .str s => some (.code (textCode s) (.mk "str" [])) | d => (match eval { cx with watch := none } 0 [] d with | .ok [([], v)] => some v | _ => none)) else xs
        | none => xs
      let mark : List T := if cx.watch == some f then ["#c" ++ "\t".intercalate (xs.map codeOf)] else []
      (·.map fun (h, x) => (mark ++ h, x)) <$> do
      if f == "Cons" && xs.length == 2 then return [([], .con "Cons" xs (listOf unknown))]
      -- it marks a truth value for who prints it; the value is the same
      if f == "__lume_bool" then if let [x] := xs then return [([], x)]
      if (consOf cx f).isNone then if let some d := cx.types.lookup f then if !d.fields.isEmpty && d.fields.length == xs.length then
        return [([], .recd (d.fields.map (·.1) |>.zip xs) (.mk f (d.params.map fun _ => unknown)))]
      if let some (n, d) := consOf cx f then return [([], .con f xs (.mk n (d.params.map fun _ => unknown)))]
      -- the same operation by its other name
      let f := match f with | "bv_and" => "bit_and" | "bv_or" => "bit_or" | "bv_xor" => "bit_xor" | "bv_shl" => "bit_shl" | "bv_shr" => "bit_shr" | f => f
      if let [.num x, .num y] := xs then if let (some x, some y) := (x.lit?, y.lit?) then if let some n := onBits f x y then return [([], .num (.ofInt n))]
      -- a number with a point is what it is made into
      if f == "f64" then if let [.code c (.mk "f64" [])] := xs then return [([], .code c (.mk "f64" []))]
      -- a thing of a list that is in plain sight
      if f == "lidx" then if let [.con "Cons" [h, _] _, .num i] := xs then if i.lit? == some 0 then return [([], h)]
      if f == "@apply" then
        let g :: xs := xs | throw "a call of nothing"
        let w := match env.lookup "#w" with | some (.code w _) => w | _ => "w0"
        let l := " ".intercalate (madeOf g ++ xs.map codeOf ++ [w])
        return [(if cx.short then stateName s!"(W_apply{xs.length} {l})" else [s!"#w(W_apply{xs.length} {l})"], .code s!"(F_apply{xs.length} {l})" unknown)]
      if let some g := env.lookup f then
        -- a function in a value: what it gives, and what it does to the world, is of it, of what it is given and of the state
        let w := match env.lookup "#w" with | some (.code w _) => w | _ => "w0"
        let l := " ".intercalate (madeOf g ++ xs.map codeOf ++ [w])
        return [(if cx.short then stateName s!"(W_apply{xs.length} {l})" else [s!"#w(W_apply{xs.length} {l})"], .code s!"(F_apply{xs.length} {l})" unknown)]
      if f.startsWith "@" then throw "a function that is made here"
      if f == "__lume_ok" then if let [x] := xs then if isResultOf cx.results (codeOf x) then return [([], x)]
      if f == "__lume_some" then if let [x] := xs then if isOptionOf cx.results (codeOf x) then return [([], x)]
      let made (n : String) (t : Ty) : V := valueOf cx t s!"(F_{n} {" ".intercalate (if xs.isEmpty then ["0"] else xs.map codeOf)})"
      if let some g := if deep > 0 then cx.plain.find? (·.name == f) else none then
        if g.params.length ≠ xs.length then throw s!"{f} with another number of things"
        return ← eval cx (deep - 1) (g.params.zip (asGiven g xs) ++ env.filter (·.1 == "#w")) g.body
      match cx.fns.find? (·.name == f) with
      | some g =>
        if g.params.length ≠ xs.length then throw s!"{f} with another number of things"
        -- a function that calls itself is opened only on a value whose constructor is in plain sight
        if deep > 0 && (cx.plain.any (·.name == f) || cx.onCon && xs.any fun x => match x with | .con .. => true | _ => false) then
          let xs := asGiven g xs
          return ← eval cx (deep - 1) (g.params.zip xs ++ env.filter (·.1 == "#w")) g.body
        return called [] (made f g.ret)
      | none => if let some (n, t) := cx.effects.lookup f then
          if n ≠ xs.length then throw s!"{f} with another number of things"
          let w := match env.lookup "#w" with | some (.code w _) => w | _ => "w0"
          let l := " ".intercalate (xs.map codeOf ++ [w])
          return called (if cx.short then stateName s!"(W_{f} {l})" else [s!"#w(W_{f} {l})"]) (valueOf cx t s!"(F_{f} {l})")
        match f, xs with
        | "ctfail", _ => return []
        | "slicen", [a, _, b, c] => return [([], valueOf cx (match a with | .code _ t => t | _ => unknown) s!"(F_slice {codeOf a} {codeOf b} {codeOf c})")]
        | "ord_at", [a, b] => return [([], .num (.name s!"(F_ord (F_at {codeOf a} {codeOf b}))"))]
        | "count", [.con n l _] =>
          if n == "Nil" then return [([], .num (.ofInt 0))]
          if n == "Cons" then
            let c := s!"(F_count {codeOf (l.getD 1 default)})"
            return [([s!"({c} ≥ 0)"], .num ((Sum.name c).add (.ofInt 1)))]
          throw "the length of a value"
        | "count", [x] => let c := s!"(F_count {codeOf x})"; return [([s!"({c} ≥ 0)"], .num (.name c))]
        | "abs", [x] => let x ← asNum x; return [([s!"({x.text} ≥ 0)"], .num x), ([s!"({x.text} < 0)"], .num (x.scale (-1)))]
        | _, _ =>
          let some t := builtins.lookup f | throw s!"the call {f}"
          let of (t : Ty) : V := if f == "lidx" then
              valueOf cx (match t with | .mk "list" [t] => t | _ => unknown) (((match xs with | [x, .num k] => k.lit?.bind fun k => if k < 0 then none else thingAt (codeOf x) k.toNat | _ => none)).getD s!"(F_lidx {" ".intercalate (xs.map codeOf)})")
            else made f t
          return called [] (of (if f == "slice" || f == "lidx" then (match xs with | .code _ t :: _ => t | _ => t)
            -- a character of a text is a text
            else if f == "at" then (match xs with | .code _ (.mk "str" []) :: _ => .mk "str" [] | _ => t) else t))
where
  called (h : List T) (v : V) : Ways V :=
    let name (c : T) : Option (T × T) := if cx.short then (longCall c).map (·, c) else none
    match v with
    | .code c t => match name c with | some (u, c) => [(h ++ [s!"({u} = {c})"], .code u t)] | none => [(h, v)]
    | .num s => match name s.text with | some (u, c) => if c.startsWith "(F_" then [(h ++ [s!"({u} = {c})"], .num (.name u))] else [(h, v)] | none => [(h, v)]
    | v => [(h, v)]
  many (l : List (String × E)) (env : List (String × V) := env) : Except String (Ways (List (String × V))) := do
    let mut ways : Ways (List (String × V)) := [([], [])]
    for (f, a) in l do
      let old := ways
      ways := []
      for (h, xs) in old do
        ways := ways ++ (oneValue cx (after env h) (← eval cx deep (after env h) a)).map fun (g, x) => (h ++ g, xs ++ [(f, x)])
      ways ← cap ways
    return ways
  fieldOf (t : Ty) (c : T) (f : String) : Except String V :=
    match t with
    | .mk n l => match cx.types.lookup n with
      | some d => match d.fields.lookup f with
        | some u => .ok (valueOf cx (Ty.put (d.params.zip l) u) s!"(F_fld_{f} {c})")
        | none => .error s!"the field {f}"
      | none => .ok (.code s!"(F_fld_{f} {c})" unknown)
  /-- The arms one after the other; `no` says that the ones before were not taken. -/
  arms (env : List (String × V)) (l : List (String × List String × E)) (x : V) (no : List T) : Except String (Ways V) := do
    let (p, xs, e) :: rest := l | return []
    let more (h : T) := arms env rest x (no ++ [h])
    let take (h : List T) (env : List (String × V)) := do return (← eval cx deep env e).map fun (g, y) => (no ++ h ++ g, y)
    if p == "_" then return ← take [] env
    if (p.get 0).isLower && xs.isEmpty && p ≠ "true" && p ≠ "false" then return ← take [] ((p, x) :: env)
    if let some n := p.toNat? then
      let c ← asNum x
      return (← take [s!"({c.text} = {n})"] env) ++ (← more s!"({c.text} ≠ {n})")
    if p == "true" || p == "false" then
      let c ← asNum x
      let (a, b) := if p == "true" then ("≠", "=") else ("=", "≠")
      return (← take [s!"({c.text} {a} 0)"] env) ++ (← more s!"({c.text} {b} 0)")
    if p.startsWith "\"" then return (← take [s!"({codeOf x} = {textCode p})"] env) ++ (← more s!"({codeOf x} ≠ {textCode p})")
    if !xs.all patPlain then
      -- a pattern in a pattern: all its questions one after the other, and for each the way where it is the first that says no
      let (yes, nos) ← test s!"{p}({", ".intercalate xs})" x
      let mut out ← (match yes with | some (h, bs) => if clash (no ++ h) then return [] else take h (bs ++ env) | none => return [])
      for h in nos do if !clash (no ++ h) then out := out ++ (← arms env rest x (no ++ h.filter (!no.contains ·)))
      return out
    match x with
    | .con n l _ => if n == p then
                      if l.length ≠ xs.length then throw s!"{p} with another number of parts"
                      take [] ((xs.zip l) ++ env)
                    else arms env rest x no
    | .code c t =>
      -- the name of a record type: whether the value is one is asked by the name, and its fields are the parts
      if let some d := (cx.types.lookup p).filter fun d => d.cons.isEmpty && !d.fields.isEmpty && d.fields.length == xs.length then
        -- in the code a record type is told by the names of its fields, not by its own
        let q := s!"(F___lume_isty {c} {textCode ("\"," ++ ",".intercalate (d.fields.map (·.1)) ++ ",\"")})"
        return (← take [s!"({q} = 1)"] ((xs.zip (d.fields.map fun (g, u) => valueOf cx u s!"(F_fld_{g} {c})")) ++ env)) ++ (← more s!"({q} ≠ 1)")
      let (k, parts, size) ← shape p c t
      if parts.length ≠ xs.length then throw s!"{p} with another number of parts"
      return (← take (s!"((F_tag {c}) = {k})" :: size) ((xs.zip parts) ++ env)) ++ (← more s!"((F_tag {c}) ≠ {k})")
    | _ => throw s!"the constructor {p} against a number or a record"
  /-- Which constructor of its type `p` is, what its parts are in a value, and what is known of their lengths. -/
  shape (p : String) (c : T) (t : Ty) : Except String (Nat × List V × List T) := do
    -- the constructors of its type, or of the type that has this one
    let (cons, ps, ts) ← (do
      if p == "Nil" || p == "Cons" then
        let e := match t with | .mk "list" [e] => e | _ => unknown
        return ([("Nil", []), ("Cons", [e, listOf e])], [], [])
      let .mk n l := t
      match cx.types.lookup n with
      | some d => if d.cons.isEmpty then throw s!"a match on a value of the type {n}" else return (d.cons, d.params, l)
      | none => match consOf cx p with
        | some (_, d) => if t == unknown then return (d.cons, d.params, d.params.map fun _ => unknown) else throw s!"a match on a value of the type {n}"
        | none => throw s!"the constructor {p}" : Except String (List (String × List Ty) × List String × List Ty))
    let some k := cons.findIdx? (·.1 == p) | throw s!"the constructor {p}"
    let as := ((cons.lookup p).getD []).map (Ty.put (ps.zip ts))
    let parts := (List.range as.length).zip as |>.map fun (i, a) => valueOf cx a s!"(F_part_{p}_{i} {c})"
    let size := if p == "Nil" then [s!"((F_count {c}) = 0)"] else if p == "Cons" then
      [s!"((F_count {c}) = (F_count {codeOf (parts.getD 1 default)}) + 1)", s!"((F_count {codeOf (parts.getD 1 default)}) ≥ 0)"] else []
    return (k, parts, size)
  /-- A pattern against a value: what has to hold for it to fit and the names it gives (nothing when it cannot fit), and the ways where it does not. -/
  test (q : String) (x : V) : Except String (Option (List T × List (String × V)) × List (List T)) := do
    if q == "_" then return (some ([], []), [])
    if patPlain q then return (some ([], [(q, x)]), [])
    let one (h g : T) : Option (List T × List (String × V)) × List (List T) := (some ([h], []), [[g]])
    if let some n := q.toNat? then
      let c ← asNum x
      return match c.lit? with | some k => if k == n then (some ([], []), []) else (none, [[]]) | none => one s!"({c.text} = {n})" s!"({c.text} ≠ {n})"
    if q == "true" || q == "false" then
      let c ← asNum x
      let (a, b) := if q == "true" then ("≠", "=") else ("=", "≠")
      return match c.lit? with | some k => if (k ≠ 0) == (q == "true") then (some ([], []), []) else (none, [[]]) | none => one s!"({c.text} {a} 0)" s!"({c.text} {b} 0)"
    if q.startsWith "\"" then return one s!"({codeOf x} = {textCode q})" s!"({codeOf x} ≠ {textCode q})"
    -- `Name(a, b)`: the parts at the outer brackets
    let ws := (LumeAsm.words q.toList "" #[]).toList
    let p := ws.headD "?"
    let subs : List String := Id.run do
      let mut out := []; let mut d := 0; let mut cur := ""
      for w in ws.drop 1 do
        if w == "(" then d := d + 1; if d == 1 then continue
        if w == ")" then d := d - 1; if d == 0 then break
        if w == "," && d == 1 then out := out ++ [cur]; cur := "" else cur := cur ++ w
      return if cur.isEmpty then out else out ++ [cur]
    let (h, parts, nos) ← (match x with
      | .con n l _ => if n == p then return ([], l, []) else return ([], [], [[]])
      | .code c t => do
        let (k, parts, size) ← shape p c t
        return (s!"((F_tag {c}) = {k})" :: size, parts, [[s!"((F_tag {c}) ≠ {k})"]])
      | _ => throw s!"the constructor {p} against a number or a record" : Except String (List T × List V × List (List T)))
    if nos == [[]] then return (none, [[]])
    if parts.length ≠ subs.length then throw s!"{p} with another number of parts"
    let mut yes : Option (List T × List (String × V)) := some (h, []); let mut nos := nos
    for (r, v) in subs.zip parts do
      let some (h, bs) := yes | break
      let (y, ns) ← test r v
      nos := nos ++ ns.map (h ++ ·)
      yes := y.map fun (g, b) => (h ++ g, bs ++ b)
    return (yes, nos)

/-! ## What is a function of what it is given -/
partial def callsOf : E → List String
  | .num _ | .var _ | .tru _ | .str _ => []
  | .bin _ a b | .let_ _ a b => callsOf a ++ callsOf b
  | .not a | .field a _ => callsOf a
  | .ite a b c => callsOf a ++ callsOf b ++ callsOf c
  | .call f l => f :: l.flatMap callsOf
  | .list l => l.flatMap callsOf
  | .rec_ l => l.flatMap fun (_, e) => callsOf e
  | .upd e l => callsOf e ++ l.flatMap fun (_, e) => callsOf e
  | .mtch e l => callsOf e ++ l.flatMap fun (_, _, e) => callsOf e
partial def free (b : List String) : E → List String
  | .num _ | .tru _ | .str _ => []
  | .var v => if b.contains v then [] else [v]
  | .bin _ a c => free b a ++ free b c
  | .let_ v a c => free b a ++ free (v :: b) c
  | .not a | .field a _ => free b a
  | .ite a c d => free b a ++ free b c ++ free b d
  | .call f l => (if b.contains f then [f] else []) ++ l.flatMap (free b)
  | .list l => l.flatMap (free b)
  | .rec_ l => l.flatMap fun (_, e) => free b e
  | .upd e l => free b e ++ l.flatMap fun (_, e) => free b e
  | .mtch e l => free b e ++ l.flatMap fun (p, xs, e) => free ((if (p.get 0).isLower then [p] else []) ++ xs.flatMap patVars ++ b) e

/-- The functions read whose bodies speak of nothing but their parameters, constructors, builtins with no effect, and each other. -/
def pure_ (types : List (String × Decl)) (fs : List Fun) : List Fun := Id.run do
  let con (c : String) := c == "Nil" || c == "Cons" || types.any fun (_, d) => d.cons.any (·.1 == c)
  let mut l := (fs.filter fun f => !f.law && (free f.params f.body).all con).map fun f => (f, (callsOf f.body).eraseDups.filter fun c => !(con c || c == "abs" || (builtins.lookup c).isSome))
  for _ in [0:fs.length] do
    let ns := l.foldl (fun (s : Std.HashSet String) (f, _) => s.insert f.name) {}
    let m := l.filter fun (_, cs) => cs.all ns.contains
    if m.length == l.length then break
    l := m
  return l.map (·.1)

/-! ## The claims -/
def deepest : Nat := 3

/-- What is known of the calls left in some texts: where the `requires` of the function hold, so do its `ensures`. -/
def callFacts (cx : Ctx) (calls : List (T × List T)) : Except String (List T) := do
  let mut out := []
  for (n, xs) in calls.eraseDups do
    let some f := cx.fns.find? (fun f => s!"F_{f.name}" == n) | continue
    let env := (f.params.zip (f.types.zip xs)).map fun (p, t, x) => (p, valueOf cx t x)
    let r := valueOf cx f.ret s!"({n} {" ".intercalate xs})"
    for e in f.ens do
      -- `requires` false, or `ensures` true, on the ways where they have a value; what is not read is not used
      let ways := do
        let mut ways : List (List T) := [[]]
        for q in f.req do
          ways := (← eval cx deepest env q).flatMap fun (h, x) => ways.map fun w => w ++ h ++ [s!"({codeOf x} ≠ 0)"]
        return (ways, ← eval cx deepest (("result", r) :: env) e)
      if let .ok (ways, es) := (ways : Except String _) then
        for w in ways do
          for (h, x) in es do
            out := out ++ [s!"({" ∨ ".intercalate ((w ++ h).map (fun h => s!"(¬ {h})") ++ [s!"({codeOf x} ≠ 0)"])})"]
  return out

/-- `const NAME = ..` of something that is no written number or text: made when the program begins, in the order of the file. -/
def constants (src : String) (ls : List String := tokens src) (texts : Bool := false) : List String := Id.run do
  let mut out := []; let mut cur : List String := []
  for w in ls ++ ["\n"] do
    if w == "\n" then
      match cur.reverse with
      | "pub" :: "const" :: n :: "=" :: r | "priv" :: "const" :: n :: "=" :: r | "const" :: n :: "=" :: r => if r.length > 1 || texts && (r.headD "").startsWith "\"" then out := n :: out
      | "pub" :: "const" :: n :: ":" :: _ | "priv" :: "const" :: n :: ":" :: _ | "const" :: n :: ":" :: _ => out := n :: out
      | _ => pure ()
      cur := []
    else cur := w :: cur
  return out.reverse

/-- How many parameters each function of the file has, read or not. -/
def headers (src : String) (ls : List String := tokens src) : List (String × Nat) := Id.run do
  let mut out := []; let mut cur : List String := []
  for w in ls ++ ["\n"] do
    if w == "\n" then
      let c := cur.reverse
      let c := c.dropWhile fun w => ["pub", "priv", "unsafe"].contains w
      -- `fn f[T](..)`: what stands for a type is no parameter
      let c := if c[0]? == some "fn" && c[2]? == some "[" then c.take 2 ++ ((c.drop 2).dropWhile (· != "]")).drop 1 else c
      if c.head? == some "fn" && c[2]? == some "(" then
        let mut d := 0; let mut n := 0; let mut any_ := false
        for x in c.drop 2 do
          if ["(", "[", "{"].contains x then d := d + 1
          else if [")", "]", "}"].contains x then
            d := d - 1
            if d = 0 then break
          else if x == "," && d = 1 then n := n + 1
          else any_ := true
        out := (c.getD 1 "?", if any_ then n + 1 else 0) :: out
      cur := []
    else cur := w :: cur
  return out

/-- The calls with how many things they are given. -/
partial def callsWith : E → List (String × Nat)
  | .num _ | .var _ | .tru _ | .str _ => []
  | .bin _ a b | .let_ _ a b => callsWith a ++ callsWith b
  | .not a | .field a _ => callsWith a
  | .ite a b c => callsWith a ++ callsWith b ++ callsWith c
  | .call f l => (f, l.length) :: l.flatMap callsWith
  | .list l => l.flatMap callsWith
  | .rec_ l => l.flatMap fun (_, e) => callsWith e
  | .upd e l => callsWith e ++ l.flatMap fun (_, e) => callsWith e
  | .mtch e l => callsWith e ++ l.flatMap fun (_, _, e) => callsWith e

/-- The constructors in a pattern that stands in a pattern. -/
partial def inPat (t : String) : List (String × Nat) :=
  match t.splitOn "(" with
  | [n] => if !n.isEmpty && (n.get 0).isUpper then [(n, 0)] else []
  | n :: r =>
    -- its parts, at the commas that stand in no brackets
    let cs := ("(".intercalate r).dropRight 1
    let (l, a, _) := cs.toList.foldl (fun (l, a, d) c => if c == ',' && d == 0 then (l ++ [a.trim], "", d) else (l, a.push c, if c == '(' then d + 1 else if c == ')' then d - 1 else d)) (([] : List String), "", (0 : Int))
    let xs := l ++ (if a.trim.isEmpty then [] else [a.trim])
    if n.isEmpty || !(n.get 0).isUpper then [] else (n, xs.length) :: xs.flatMap inPat
  | [] => []

/-- The constructors in what is written, with how many parts. -/
partial def consIn : E → List (String × Nat)
  | .num _ | .tru _ | .str _ => []
  | .var v => if (v.get 0).isUpper then [(v, 0)] else []
  | .bin _ a b | .let_ _ a b => consIn a ++ consIn b
  | .not a | .field a _ => consIn a
  | .ite a b c => consIn a ++ consIn b ++ consIn c
  | .call f l => (if (f.get 0).isUpper then [(f, l.length)] else []) ++ l.flatMap consIn
  | .list l => l.flatMap consIn
  | .rec_ l => l.flatMap fun (_, e) => consIn e
  | .upd e l => consIn e ++ l.flatMap fun (_, e) => consIn e
  | .mtch e l => consIn e ++ l.flatMap fun (p, xs, e) => (if (p.get 0).isUpper then [(p, xs.length)] else []) ++ xs.flatMap inPat ++ consIn e

/-- The names that values are taken apart by. -/
partial def armsIn : E → List String
  | .mtch e l => armsIn e ++ l.map (·.1) ++ l.flatMap fun (_, xs, e) => (xs.flatMap inPat).map (·.1) ++ armsIn e
  | .let_ _ a b | .bin _ a b => armsIn a ++ armsIn b
  | .not a | .field a _ => armsIn a
  | .ite a b c => armsIn a ++ armsIn b ++ armsIn c
  | .call _ l | .list l => l.flatMap armsIn
  | .rec_ l => l.flatMap fun (_, e) => armsIn e
  | .upd e l => armsIn e ++ l.flatMap fun (_, e) => armsIn e
  | _ => []

/-- The constructors that no type states are put together in one type, of which nothing is known but them. Only names that are taken apart somewhere: the others
    may be constants. -/
def loose (types : List (String × Decl)) (read : List Fun) (made : String → Bool := fun _ => false) : List (String × Decl) :=
  let all := (read.flatMap fun f => consIn f.body).eraseDups.filter fun (n, _) => (types.lookup n).isNone && n ≠ "Nil" && n ≠ "Cons" && !types.any fun (_, d) => d.cons.any (·.1 == n)
  let good := all.filter fun (n, k) => (k > 0 || n.startsWith "Lume" || made n || read.any fun f => (armsIn f.body).contains n) && !all.any fun (m, j) => m == n && j ≠ k
  if good.isEmpty then [] else [("constructors", { cons := good.map fun (n, k) => (n, List.replicate k unknown) })]

/-- All that is called and is not a function of what it is given, as far as is known: the functions of the file that are not in `pure`, and what is of the runtime. -/
def effectsOf (types : List (String × Decl)) (src : String) (read pure : List Fun) (ls : List String := tokens src) : List (String × Nat × Ty) :=
  let own := (headers src ls).filterMap fun (n, k) => if pure.any (·.name == n) then none else some (n, k, ((read.find? (·.name == n)).map (·.ret)).getD unknown)
  let con (c : String) := c == "Nil" || c == "Cons" || types.any fun (_, d) => d.cons.any (·.1 == c)
  let calls := (read.flatMap fun f => callsWith f.body).eraseDups.filter fun (n, _) => !(con n || n == "abs" || (builtins.lookup n).isSome || read.any (·.name == n) || own.any (·.1 == n))
  own ++ calls.filterMap fun (n, k) => if calls.any fun (m, j) => m == n && j ≠ k then none else some (n, k, (answers.lookup n).getD unknown)
where
  /-- what kind of value these of the runtime give -/
  answers : List (String × Ty) := [("buf_get", intT), ("buf_len", intT), ("buf_get_u64le", intT), ("os_monotonic_ns", intT), ("os_unix_time", intT), ("os_getpid", intT), ("buf_to_str", .mk "str" [])]

partial def ands : E → List E | .bin "and" a b => ands a ++ ands b | e => [e]

/-- The type of a value that comes from the one or from the other; `!` is the type of what gives no value. -/
def either (a b : Ty) : Ty := if a == b || b == .mk "!" [] then a else if a == .mk "!" [] then b else match a, b with
  | .mk "list" _, .mk "list" _ => listOf unknown
  | _, _ => unknown

/-- The type of what is written, as far as it can be seen. -/
partial def typeOf (cx : Ctx) (env : List (String × Ty)) : E → Ty
  | .num _ => intT | .tru _ | .not _ => .mk "bool" [] | .str _ => .mk "str" []
  | .var v => (env.lookup v).getD (match consOf cx v with | some (n, d) => .mk n (d.params.map fun _ => unknown) | none => if v == "Nil" then listOf unknown else unknown)
  | .bin o a b =>
    if ["and", "or", "==", "!=", "<", "<=", ">", ">="].contains o then .mk "bool" []
    else if [typeOf cx env a, typeOf cx env b].any fun t => match t with | .mk n _ => (match cx.types.lookup n with | some d => !d.fields.isEmpty | none => false) then unknown
    else if [typeOf cx env a, typeOf cx env b].any fun t => t == .mk "f64" [] || t == .mk "dec" [] then .mk "f64" []
    else if cx.every && [typeOf cx env a, typeOf cx env b].any fun t => match t with | .mk "int" [] | .mk "bool" [] | .mk "str" [] => false | _ => true then
      (if o == "+" && [typeOf cx env a, typeOf cx env b].contains (.mk "str" []) then .mk "str" [] else unknown)
    else if o == "+" then let s := typeOf cx env a; if s == unknown then typeOf cx env b else s
    else intT
  | .ite _ a b => if cx.strict then either (typeOf cx env a) (typeOf cx env b) else let s := typeOf cx env a; if s == unknown then typeOf cx env b else s
  | .let_ v a b => typeOf cx ((v, typeOf cx env a) :: env) b
  | .call f l =>
    if f == "Cons" then listOf unknown else
    if cx.strict && f == "ctfail" then .mk "!" [] else
    match cx.fns.find? (·.name == f) with
    | some g => g.ret
    | none => match consOf cx f with
      | some (n, d) => .mk n (d.params.map fun _ => unknown)
      | none => if f == "slice" then (match l with | a :: _ => typeOf cx env a | [] => unknown) else if f == "lidx" then (match l with | a :: _ => (match typeOf cx env a with | .mk "list" [t] => t | _ => unknown) | [] => unknown) else if f == "abs" then intT else (builtins.lookup f).getD unknown
  | .field e f => match typeOf cx env e with
    | .mk n l => match cx.types.lookup n with
      | some d => match d.fields.lookup f with | some t => Ty.put (d.params.zip l) t | none => unknown
      | none => unknown
  | .list _ => listOf unknown
  | .rec_ l => if l.any (·.1 == "coefficient") then .mk "dec" [] else unknown
  | .upd _ _ => unknown
  | .mtch _ l => if cx.strict then l.foldl (fun t (p, xs, e) => either t (typeOf cx ((p :: xs.flatMap patVars).map (·, unknown) ++ env) e)) (.mk "!" []) else l.foldl (fun t (_, xs, e) => if t == unknown then typeOf cx ((xs.flatMap patVars).map (·, unknown) ++ env) e else t) unknown

/-- A function with no type written for what it gives has the one of its body. The compiler has checked that the ways through it give one type. -/
def inferred (cx : Ctx) (fs : List Fun) : List Fun := Id.run do
  let mut l := fs
  for _ in [0:8] do
    let cx := { cx with fns := l }
    let m := l.map fun f => if f.ret == unknown then { f with ret := typeOf cx (f.params.zip f.types) f.body } else f
    if m.map (·.ret) == l.map (·.ret) then break
    l := m
  -- and it is kept only where every way gives it, the calls being taken to give what is kept
  for _ in [0:fs.length + 1] do
    let cx := { cx with fns := l, strict := true }
    let m := (fs.zip l).map fun (o, f) => if o.ret == unknown && f.ret != unknown then
        let t := typeOf cx (f.params.zip f.types) f.body
        if t == f.ret || t == .mk "!" [] then f else { f with ret := match either t f.ret with | .mk "list" a => .mk "list" a | _ => unknown }
      else f
    if m.map (·.ret) == l.map (·.ret) then return l
    l := m
  return fs

inductive Verdict where | proven (n : Nat) | empty | bad (e : String) | left (e : String)

def judge (types : List (String × Decl)) (fns : List Fun) (effects : List (String × Nat × Ty)) (f : Fun) : CommandElabM Verdict := do
  let cx : Ctx := { types, fns, effects, plain := fns.filter fun g => g.name ≠ f.name && !(callsOf g.body).contains g.name }
  let ps := (f.params.zip f.types).map fun (p, t) => (p, valueOf cx t s!"n_{p}")
  let vars := f.params.map (s!"n_{·}") ++ ["w0"]
  let still (l : List T) := l.filter (!·.startsWith "#w")
  let quant (ts : List T) : List (String × Nat) := ((ts.flatMap callsIn).map fun (n, xs) => (if n.startsWith "W_" then n else n.drop 2, xs.length)).eraseDups.filter fun (n, _) => !["bit_and", "bit_or", "bit_xor"].contains n
  /- What there is to prove with these values for the parameters. -/
  let claims (ps : List (String × V)) : Except String (List (List T × T) × List (List T)) := do
    let mut pre : List (List T) := [[]]
    for q in f.req do
      pre := (← eval cx deepest ps q).flatMap fun (h, x) => pre.map fun w => w ++ h ++ [s!"({codeOf x} ≠ 0)"]
    let ends ← if f.law then pure [([], V.num (.ofInt 0))] else eval cx deepest ps f.body
    let mut out := []
    for w in pre do
      for (h, r) in ends do
        for e in (if f.law then [f.body] else f.ens) do
          for (g, x) in ← eval cx deepest (("result", r) :: ps) e do
            -- a way that ends in what is asked for has nothing left to prove
            let x ← asNum x
            if x.lit? ≠ some 1 then out := out ++ [(still (w ++ h ++ g), s!"({x.text} ≠ 0)")]
    if out.length > 2000 then throw "more than 2000 claims"
    return (out, pre.map still)
  /- Proves them, with `known` given. -/
  let all (vars : List String) (known : List T) (l : List (List T × T)) : CommandElabM (Option Verdict) := do
    for (h, g) in l do
      -- the facts of the calls, and of the calls that are in these facts
      let mut calls := (g :: known ++ h).flatMap callsIn
      let mut facts := []
      for _ in [0:2] do
        match callFacts cx calls with
        | .error e => return some (.left e)
        | .ok l => facts := l; calls := (calls ++ l.flatMap callsIn).eraseDups
      -- one statement with no arrow, so that the prover sees all of it at once
      let body := s!"({" ∨ ".intercalate ((facts ++ known ++ h).map (fun h => s!"(¬ {h})") ++ [g])})"
      if let .error e ← prove vars (quant [body]) body then
        -- what is said of the world outside may be true for a reason that is not seen here
        return some (if (body.splitOn "w0").length > 1 then .left "it speaks of a function that reads or changes the world outside" else .bad e)
    return none
  match claims ps with
  | .error e => return .left e
  | .ok (l, pre) =>
    let mut r ← all vars [] l
    if let some (.bad _) := r then
      -- two things that are not negative have a product that is not: each product is a theorem of its own before it is used
      let mut signs : List Sum := []
      for q in f.req.flatMap ands do
        if let .bin o a b := q then
          if let (.ok [(_, .num x)], .ok [(_, .num y)]) := (eval cx deepest ps a, eval cx deepest ps b) then
            match o with
            | ">=" => signs := signs ++ [x.sub y] | ">" => signs := signs ++ [(x.sub y).sub (.ofInt 1)]
            | "<=" => signs := signs ++ [y.sub x] | "<" => signs := signs ++ [(y.sub x).sub (.ofInt 1)]
            | _ => pure ()
      if signs.length ≤ 6 then
        let mut known := []
        for (x, i) in signs.zip (List.range signs.length) do
          for y in signs.drop i do
            if x.lit?.isSome || y.lit?.isSome then continue
            let p := s!"({(x.mul y).text} ≥ 0)"
            let t := s!"({x.text} ≥ 0) → ({y.text} ≥ 0) → {p}"
            if let .ok _ ← prove vars (quant [t]) t "(intros; lume_product)" then known := known ++ [s!"((¬ ({x.text} ≥ 0)) ∨ (¬ ({y.text} ≥ 0)) ∨ {p})"]
        if !known.isEmpty then if let none ← all vars known l then r := none
    if let some (.bad _) := r then if f.law then
      -- a law over a value that is built: proven of each constructor, with the law given of each part of the same type
      for (p, v) in ps do
        let .code _ t := v | continue
        let .mk n ts := t
        let cons := if n == "list" then [("Nil", []), ("Cons", [ts.headD unknown, t])] else
          match cx.types.lookup n with | some d => d.cons.map fun (c, l) => (c, l.map (Ty.put (d.params.zip ts))) | none => []
        if cons.isEmpty then continue
        let mut good := true
        for (c, tys) in cons do
          let names := (List.range tys.length).map fun i => s!"n_{p}_{i}"
          let parts := (tys.zip names).map fun (t, x) => valueOf cx t x
          let with_ (v : V) := ps.map fun (q, w) => if q == p then (q, v) else (q, w)
          let given : Except String (List T) := do
            let mut out := []
            for (t', x) in tys.zip parts do
              if t' == t then
                for (h, y) in ← eval cx deepest (with_ x) f.body do
                  out := out ++ [s!"({" ∨ ".intercalate ((still h).map (fun h => s!"(¬ {h})") ++ [s!"({codeOf y} ≠ 0)"])})"]
            return out
          match given, claims (with_ (.con c parts t)) with
          | .ok known, .ok (l, _) => if (← all (vars.filter (· ≠ s!"n_{p}") ++ names) known l).isSome then good := false
          | _, _ => good := false
          if !good then break
        if good then r := none; break
    if let some v := r then return v
    -- `requires` that nothing meets
    if !f.req.isEmpty then
      let mut none_ := true
      for w in pre do
        let body := s!"({" ∨ ".intercalate (w.map (fun h => s!"(¬ {h})") ++ ["False"])})"
        if let .error _ ← prove vars (quant [body]) body then none_ := false
      if none_ then return .empty
    return .proven l.length

/-- Does a function that calls itself end? In every call either one and the same parameter is a part of what it was, or a number made of the parameters, that is
    not negative, gets smaller. That such a function ends is the rule proven in LumeRules.lean. What is not shown is named. -/
def ends (types : List (String × Decl)) (fns : List Fun) (effects : List (String × Nat × Ty)) (f : Fun) : CommandElabM (Except String String) := do
  let cx : Ctx := { types, fns, effects, plain := fns.filter fun g => g.name ≠ f.name && !(callsOf g.body).contains g.name, onCon := false, watch := some f.name }
  let ps := (f.params.zip f.types).map fun (p, t) => (p, valueOf cx t s!"n_{p}")
  match eval cx 2 ps f.body with
  | .error e => return .error e
  | .ok ways =>
    let calls : List (List T × List T) := (ways.flatMap fun (h, _) => (List.range h.length).filterMap fun i =>
      let x := h.getD i ""
      if x.startsWith "#c" then some ((h.take i).filter (!·.startsWith "#"), (x.drop 2).splitOn "\t") else none).eraseDups
    if calls.isEmpty then return .error "no way through it is read that calls it"
    -- a part of a part of .. of the same parameter
    for (p, i) in f.params.zip (List.range f.params.length) do
      if calls.all fun (_, a) => let x := a.getD i ""; x.startsWith "(F_part_" && x.endsWith s!" n_{p}{String.mk (List.replicate ((x.toList.filter (· == '(')).length) ')')}" && !x.contains ',' && ((x.splitOn " ").length == (x.splitOn "(F_part_").length) then
        return .ok s!"{p} is taken apart"
    -- a number that gets smaller
    let nums := (ps.zip (List.range ps.length)).flatMap fun ((_, v), i) =>
      let size (c : T) := (s!"(F_count {c})", fun (a : List T) => s!"(F_count {a.getD i ""})")
      match v with
      | .num x => [(x.text, fun (a : List T) => a.getD i "")]
      | .code c (.mk "?" []) => [(c, fun (a : List T) => a.getD i ""), size c]
      | .code c _ => [size c] | _ => []
    let ones := nums.map fun (x, g) => (x, fun a => g a)
    let twos := nums.flatMap fun (x, g) => nums.filterMap fun (y, h) => if x == y then none else some (s!"({x} - {y})", fun a => s!"({g a} - {h a})")
    let said := []
    let vars := f.params.map (s!"n_{·}") ++ ["w0"]
    for (m, next) in said ++ ones ++ twos do
      let mut good := true
      for (h, a) in calls do
        let counts := (("(" ++ m ++ next a ++ ")").splitOn "(F_count ").length
        let _ := counts
        let pos := (callsIn (m ++ " " ++ next a)).filterMap fun (g, xs) => if g == "F_count" then some s!"(F_count {" ".intercalate xs}) ≥ 0" else none
        let body := s!"({" ∨ ".intercalate ((h ++ pos).map (fun h => s!"(¬ ({h}))") ++ [s!"(0 ≤ {m} ∧ {next a} < {m})"])})"
        let used := ((callsIn body).map fun (n, xs) => (if n.startsWith "W_" then n else n.drop 2, xs.length)).eraseDups.filter fun (n, _) => !["bit_and", "bit_or", "bit_xor"].contains n
        if let .error _ ← prove vars used body then good := false; break
      if good then return .ok s!"{(m.replace "n_" "").replace "F_" ""} gets smaller"
    return .error "no parameter that is taken apart, and no number that is seen to get smaller"

elab "#lume_source" : command => do
  let some s ← liftIO (IO.getEnv "LUME_SRC") | logInfo "LUME_SRC names the source"; return
  let only := ((← liftIO (IO.getEnv "LUME_ONLY")).getD "").splitOn "," |>.filter (· ≠ "")
  let src ← liftIO (IO.FS.readFile s)
  let ls := tokens src
  let all := funs src true ls
  let types := decls src ls
  let types := types ++ loose types (all.toList.filterMap fun (_, r) => match r with | .ok f => some f | .error _ => none)
  let fs := all.toList.filterMap fun (_, r) => match r with | .ok f => some f | .error _ => none
  let fns := pure_ types fs
  let effects := effectsOf types src fs fns ls
  let read := all.toList.filterMap fun (_, r) => match r with | .ok f => if f.law then none else some f | .error _ => none
  let mut end_ := 0; let mut endless := 0
  for f in read do
    if (!only.isEmpty && !only.contains f.name) || !(callsOf f.body).contains f.name then continue
    match ← ends types fns effects f with
    | .ok how => end_ := end_ + 1; logInfo m!"ends {f.name}: {how}"
    | .error e => endless := endless + 1; logInfo m!"not shown to end {f.name}: {e}"
  if end_ + endless > 0 then logInfo m!"{s}: {end_} functions that call themselves end, {endless} not shown"
  let mut ok := 0; let mut n := 0; let mut plain := 0; let mut bad := 0; let mut empty := 0; let mut left := 0
  for (name, r) in all do
    if !only.isEmpty && !only.contains name then continue
    match r with
    | .error e => left := left + 1; logInfo m!"left out {name}: {e}"
    | .ok f =>
      if !f.law && f.ens.isEmpty then plain := plain + 1; continue
      match ← judge types fns effects f with
      | .proven k => ok := ok + 1; n := n + k; logInfo m!"proven {name}, {k} claims"
      | .empty => empty := empty + 1; logError m!"EMPTY {name}: its requires can never hold"
      | .bad e => bad := bad + 1; logError m!"NOT PROVEN {name}: {e}"
      | .left e => left := left + 1; logInfo m!"left out {name}: {e}"
  logInfo m!"{s}: {ok} contracts and laws proven from the source on {n} claims, {bad} not proven, {empty} empty, {left} left out, {plain} functions say nothing"

end LumeSource

open LumeSource in
#lume_source
