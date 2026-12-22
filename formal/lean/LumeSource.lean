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
  let fb := " ".intercalate (fs.map fun (f, n) => s!"(F_{f} : {String.join (List.replicate n "Int → ")}Int)")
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

def decls (src : String) : List (String × Decl) := Id.run do
  let mut out := built; let mut cur : List String := []
  for w in (LumeAsm.words src.toList "" #[]).toList ++ ["\n"] do
    if w == "\n" then
      let c := cur.reverse
      let c := if c.head? == some "pub" then c.tail else c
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

def unknown : Ty := .mk "?" []
def intT : Ty := .mk "int" []
def listOf (t : Ty) : Ty := .mk "list" [t]

partial def valueOf (cx : Ctx) (t : Ty) (c : T) : V :=
  match t with
  | .mk "int" [] | .mk "bool" [] => .num (.name c)
  | .mk n l => match cx.types.lookup n with
    | some d => match d.alias_ with
      | some a => if a == t then .code c t else valueOf cx (Ty.put (d.params.zip l) a) c
      | none => .code c t
    | none => .code c t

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
/-- The numbers of texts are past the ones of 64 bits. -/
def bytesCode (l : List Nat) : T := s!"({l.foldl (fun n b => n * 256 + b) 1 + 18446744073709551616} : Int)"
def textCode (s : String) : T := bytesCode (bytes ((s.drop 1).dropRight 1).toList)

/-- One text after another. It is the same however the parts are put together, so it is written from the right, and texts that are known become one. -/
partial def catT (a b : T) : T :=
  let lit (t : T) : Option Nat := if t.startsWith "(" && t.endsWith " : Int)" then ((t.drop 1).dropRight 7).toNat? else none
  let two (t : T) : Option (T × T) := if t.startsWith "(F_cat " then match (callsIn t).getLast? with | some (_, [x, y]) => some (x, y) | _ => none else none
  let base := 18446744073709551616
  -- the bytes of a known text are the digits after a first 1
  let rec size (n : Nat) : Nat := if n < 256 then 0 else 1 + size (n / 256)
  let join (x y : Nat) : T := let y := y - base; s!"({(x - base) * 256 ^ size y + (y - 256 ^ size y) + base} : Int)"
  match two a with
  | some (x, y) => catT x (catT y b)
  | none => match lit a, lit b, two b with
    | some x, some y, _ => join x y
    | some x, none, some (y, z) => if x == base + 1 then b else match lit y with | some y => s!"(F_cat {join x y} {z})" | none => s!"(F_cat {a} {b})"
    | some x, none, none => if x == base + 1 then b else s!"(F_cat {a} {b})"
    | none, some y, _ => if y == base + 1 then a else s!"(F_cat {a} {b})"
    | _, _, _ => s!"(F_cat {a} {b})"

partial def codeOf : V → T
  | .num s => s.text
  | .code c _ => c
  | .recd l _ => let l := l.toArray.qsort (fun a b => a.1 < b.1) |>.toList; s!"(F_mk_{"_".intercalate (l.map (·.1))} {" ".intercalate (l.map fun (_, v) => codeOf v)})"
  | .con n l _ => s!"(F_con_{n} {" ".intercalate (if l.isEmpty then ["0"] else l.map codeOf)})"

def isNum : V → Bool | .num _ => true | _ => false
/-- With no type written, a value in a sum or a comparison of size is a number. -/
def asNum : V → Except String Sum
  | .num s => .ok s
  | .code c (.mk "?" []) => .ok (.name c)
  | _ => .error "a value that is not a number where a number is asked for"

abbrev Ways (α : Type) := List (List T × α)
def cap (l : Ways α) : Except String (Ways α) := if l.length > 512 then .error "too many ways through the source" else .ok l
def each (l : Ways α) (f : α → Except String (Ways β)) : Except String (Ways β) := do
  let mut out := []
  for (h, x) in l do out := out ++ (← f x).map fun (g, y) => (h ++ g, y)
  cap out

/-- Builtins with no effect, and what they give. -/
def builtins : List (String × Ty) := [("count", intT), ("str", .mk "str" []), ("bit_and", intT), ("bit_or", intT), ("bit_xor", intT), ("bit_shl", intT),
  ("bit_shr", intT), ("slice", unknown), ("at", unknown), ("contains", .mk "bool" []), ("starts_with", .mk "bool" []), ("ends_with", .mk "bool" []),
  ("chr", .mk "str" []), ("ord", intT)]

def consOf (cx : Ctx) (c : String) : Option (String × Decl) := cx.types.find? fun (_, d) => d.cons.any (·.1 == c)

partial def eval (cx : Ctx) (deep : Nat) (env : List (String × V)) : E → Except String (Ways V)
  | .num n => return [([], .num (.ofInt n))]
  | .tru b => return [([], .num (.ofInt (if b then 1 else 0)))]
  | .str s => if s.contains '{' then throw "a text with a value in it" else return [([], .code (textCode s) (.mk "str" []))]
  | .var v => match env.lookup v with
    | some t => return [([], t)]
    | none => match consOf cx v with
      | some (n, d) => return [([], .con v [] (.mk n (d.params.map fun _ => unknown)))]
      | none => if v == "Nil" then return [([], .con "Nil" [] (listOf unknown))] else throw s!"the name {v}"
  | .not a => do each (← eval cx deep env a) fun x => return [([], .num ((Sum.ofInt 1).sub (← asNum x)))]
  | .let_ v a b => do each (← eval cx deep env a) fun x => eval cx deep ((v, x) :: env) b
  | .ite c a b => do
    each (← eval cx deep env c) fun x => do
      let x ← asNum x
      match x.lit? with
      | some k => eval cx deep env (if k ≠ 0 then a else b)
      | none => return (← eval cx deep env a).map (fun (g, y) => (s!"({x.text} ≠ 0)" :: g, y)) ++ (← eval cx deep env b).map fun (g, y) => (s!"({x.text} = 0)" :: g, y)
  | .bin o a b => do
    if o == "and" || o == "or" then
      let stop : Int := if o == "and" then 0 else 1
      each (← eval cx deep env a) fun x => do
        let x ← asNum x
        let rest := fun (h : List T) => do return (← eval cx deep env b).map fun (g, y) => (h ++ g, y)
        match x.lit? with
        | some k => if (k ≠ 0) == (o == "or") then return [([], .num (.ofInt stop))] else rest []
        | none =>
          let (s, g) := if o == "and" then ("=", "≠") else ("≠", "=")
          return ([s!"({x.text} {s} 0)"], .num (.ofInt stop)) :: (← rest [s!"({x.text} {g} 0)"])
    else each (← eval cx deep env a) fun x => do each (← eval cx deep env b) fun y => do
      let two (h g : T) : Ways V := [([h], .num (.ofInt 1)), ([g], .num (.ofInt 0))]
      if o == "==" || o == "!=" then
        unless isNum x == isNum y || (match x, y with | .code _ (.mk "?" []), _ | _, .code _ (.mk "?" []) => true | _, _ => false) do throw "two values of different types compared"
        let e := s!"({codeOf x} = {codeOf y})"; let n := s!"({codeOf x} ≠ {codeOf y})"
        return if o == "==" then two e n else two n e
      if o == "+" && !(isNum x || isNum y) then
        let t := match x, y with | .code _ (.mk "str" []), _ | _, .code _ (.mk "str" []) => Ty.mk "str" [] | _, _ => .mk "" []
        -- the sum of two numbers, or one text after the other: which of the two is not known
        if t == .mk "" [] then return [([], .code s!"(F_plus {codeOf x} {codeOf y})" unknown)]
        return [([], .code (catT (codeOf x) (codeOf y)) t)]
      let x ← asNum x; let y ← asNum y
      let sum (r : Sum) : Ways V := [([fits r], .num r)]
      let cmp (s n : T) := two s!"({x.text} {s} {y.text})" s!"({x.text} {n} {y.text})"
      let q := Sum.name s!"(tdiv {x.text} {y.text})"
      match o with
      | "+" => return sum (x.add y) | "-" => return sum (x.sub y) | "*" => return sum (x.mul y)
      | "/" => return [([s!"({y.text} ≠ 0)"], .num q)]
      | "%" => return [([s!"({y.text} ≠ 0)"], .num (x.sub (y.mul q)))]
      | "<" => return cmp "<" "≥" | "<=" => return cmp "≤" ">" | ">" => return cmp ">" "≤" | ">=" => return cmp "≥" "<"
      | _ => throw s!"the operator {o}"
  | .field e f => do
    each (← eval cx deep env e) fun x => match x with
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
    each (← eval cx deep env e) fun x => do
      let (old, t) ← match x with
        | .recd l t => pure (l, t)
        | .code c t@(.mk n _) => match cx.types.lookup n with
          | some d => if d.fields.isEmpty then throw "a change of a value that is no record" else pure (← d.fields.mapM fun (f, _) => do return (f, ← fieldOf t c f), t)
          | none => throw "a change of a value whose type is not known"
        | _ => throw "a change of a value that is no record"
      for (f, _) in l do if (old.lookup f).isNone then throw s!"the field {f}"
      return (← many l).map fun (h, new) => (h, .recd (old.map fun (f, v) => (f, (new.lookup f).getD v)) t)
  | .list l => do
    return (← many (l.map ("", ·))).map fun (h, l) => (h, l.foldr (fun (_, x) t => .con "Cons" [x, t] (listOf unknown)) (.con "Nil" [] (listOf unknown)))
  | .mtch e l => do each (← eval cx deep env e) fun x => arms env l x []
  | .call f l => do
    each (← many (l.map ("", ·))) fun xs => do
      let xs := xs.map (·.2)
      if f == "Cons" && xs.length == 2 then return [([], .con "Cons" xs (listOf unknown))]
      if let some (n, d) := consOf cx f then return [([], .con f xs (.mk n (d.params.map fun _ => unknown)))]
      let made (n : String) (t : Ty) : V := valueOf cx t s!"(F_{n} {" ".intercalate (if xs.isEmpty then ["0"] else xs.map codeOf)})"
      match cx.fns.find? (·.name == f) with
      | some g =>
        if g.params.length ≠ xs.length then throw s!"{f} with another number of things"
        -- a function that calls itself is opened only on a value whose constructor is in plain sight
        if deep > 0 && (cx.plain.any (·.name == f) || cx.onCon && xs.any fun x => match x with | .con .. => true | _ => false) then return ← eval cx (deep - 1) (g.params.zip xs) g.body
        return [([], made f g.ret)]
      | none => match f, xs with
        | "count", [.con n l _] =>
          if n == "Nil" then return [([], .num (.ofInt 0))]
          if n == "Cons" then
            let c := s!"(F_count {codeOf (l.getD 1 default)})"
            return [([s!"({c} ≥ 0)"], .num ((Sum.name c).add (.ofInt 1)))]
          throw "the length of a value"
        | "count", [x] => let c := s!"(F_count {codeOf x})"; return [([s!"({c} ≥ 0)"], .num (.name c))]
        | "abs", [x] => let x ← asNum x; return [([s!"({x.text} ≥ 0)"], .num x), ([s!"({x.text} < 0)"], .num (x.scale (-1)))]
        | _, _ => match builtins.lookup f with
          | some t => return [([], made f t)]
          | none => throw s!"the call {f}"
where
  many (l : List (String × E)) : Except String (Ways (List (String × V))) := do
    let mut ways : Ways (List (String × V)) := [([], [])]
    for (f, a) in l do
      let m ← eval cx deep env a
      ways ← cap (ways.flatMap fun (h, xs) => m.map fun (g, x) => (h ++ g, xs ++ [(f, x)]))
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
    match x with
    | .con n l _ => if n == p then
                      if l.length ≠ xs.length then throw s!"{p} with another number of parts"
                      take [] ((xs.zip l) ++ env)
                    else arms env rest x no
    | .code c t =>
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
      if as.length ≠ xs.length then throw s!"{p} with another number of parts"
      let parts := (List.range as.length).zip as |>.map fun (i, a) => valueOf cx a s!"(F_part_{p}_{i} {c})"
      let size := if p == "Nil" then [s!"((F_count {c}) = 0)"] else if p == "Cons" then
        [s!"((F_count {c}) = (F_count {codeOf (parts.getD 1 default)}) + 1)", s!"((F_count {codeOf (parts.getD 1 default)}) ≥ 0)"] else []
      return (← take (s!"((F_tag {c}) = {k})" :: size) ((xs.zip parts) ++ env)) ++ (← more s!"((F_tag {c}) ≠ {k})")
    | _ => throw s!"the constructor {p} against a number or a record"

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
  | .mtch e l => free b e ++ l.flatMap fun (p, xs, e) => free ((if (p.get 0).isLower then [p] else []) ++ xs ++ b) e

/-- The functions read whose bodies speak of nothing but their parameters, constructors, builtins with no effect, and each other. -/
def pure_ (types : List (String × Decl)) (fs : List Fun) : List Fun := Id.run do
  let con (c : String) := c == "Nil" || c == "Cons" || types.any fun (_, d) => d.cons.any (·.1 == c)
  let mut l := fs.filter fun f => !f.law && (free f.params f.body).all con
  for _ in [0:fs.length] do
    let ns := l.map (·.name)
    let m := l.filter fun f => (callsOf f.body).all fun c => ns.contains c || con c || c == "abs" || (builtins.lookup c).isSome
    if m.length == l.length then break
    l := m
  return l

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

partial def ands : E → List E | .bin "and" a b => ands a ++ ands b | e => [e]

inductive Verdict where | proven (n : Nat) | empty | bad (e : String) | left (e : String)

def judge (types : List (String × Decl)) (fns : List Fun) (f : Fun) : CommandElabM Verdict := do
  let cx : Ctx := { types, fns, plain := fns.filter fun g => g.name ≠ f.name && !(callsOf g.body).contains g.name }
  let ps := (f.params.zip f.types).map fun (p, t) => (p, valueOf cx t s!"n_{p}")
  let vars := f.params.map (s!"n_{·}")
  let quant (ts : List T) : List (String × Nat) := ((ts.flatMap callsIn).map fun (n, xs) => ((n.drop 2), xs.length)).eraseDups.filter fun (n, _) => !["bit_and", "bit_or", "bit_xor"].contains n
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
            if x.lit? ≠ some 1 then out := out ++ [(w ++ h ++ g, s!"({x.text} ≠ 0)")]
    if out.length > 2000 then throw "more than 2000 claims"
    return (out, pre)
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
      if let .error e ← prove vars (quant [body]) body then return some (.bad e)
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
                  out := out ++ [s!"({" ∨ ".intercalate (h.map (fun h => s!"(¬ {h})") ++ [s!"({codeOf y} ≠ 0)"])})"]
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

elab "#lume_source" : command => do
  let some s ← liftIO (IO.getEnv "LUME_SRC") | logInfo "LUME_SRC names the source"; return
  let only := ((← liftIO (IO.getEnv "LUME_ONLY")).getD "").splitOn "," |>.filter (· ≠ "")
  let src ← liftIO (IO.FS.readFile s)
  let all := funs src true
  let types := decls src
  let fs := all.toList.filterMap fun (_, r) => match r with | .ok f => some f | .error _ => none
  let fns := pure_ types fs
  let mut ok := 0; let mut n := 0; let mut plain := 0; let mut bad := 0; let mut empty := 0; let mut left := 0
  for (name, r) in all do
    if !only.isEmpty && !only.contains name then continue
    match r with
    | .error e => left := left + 1; logInfo m!"left out {name}: {e}"
    | .ok f =>
      if !f.law && f.ens.isEmpty then plain := plain + 1; continue
      match ← judge types fns f with
      | .proven k => ok := ok + 1; n := n + k; logInfo m!"proven {name}, {k} claims"
      | .empty => empty := empty + 1; logError m!"EMPTY {name}: its requires can never hold"
      | .bad e => bad := bad + 1; logError m!"NOT PROVEN {name}: {e}"
      | .left e => left := left + 1; logInfo m!"left out {name}: {e}"
  logInfo m!"{s}: {ok} contracts and laws proven from the source on {n} claims, {bad} not proven, {empty} empty, {left} left out, {plain} functions say nothing"

end LumeSource

open LumeSource in
#lume_source
