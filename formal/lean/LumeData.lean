/-
  formal/lean/LumeData.lean: the machine code of text, lists, records, enums and `match`, judged from outside.

      lean -o LumeCert.olean LumeCert.lean;  lean -o LumeAsm.olean LumeAsm.lean;  lean -o LumeSource.olean LumeSource.lean
      LUME_SRC=app.src LUME_ASM=app.s LEAN_PATH=. lean LumeData.lean

  It does for functions over any value what LumeAsm.lean does for whole numbers: follows every path of the x86-64 code of `lumec`, and has Lean prove that
  the value it gives is the one of the source. For the prover a value is a number that stands for it (see LumeSource.lean): a number of 64 bits stands for
  itself, a text, a record, a list and a value of an enum for a number past those. A word is odd, `2n+1`, or it is even and says nothing of itself.

  Taken as given, and not proven here, beyond what LumeAsm.lean takes:
    - how a value lies in memory: the first word of a list, a value of an enum or a record is the address of its constructor or of its shape, its parts come after
      it, 8 bytes each; a constructor with no parts is one place in memory; a text of up to 7 bytes is always written in its word;
    - that no one changes a value after it is made; in a function, a change of an object that was already given away is refused;
    - that `alloc`, `eqv`, `count`, `at`, `slice`, `str`, `chr`, `ord`, `__rt_recget_ic` and the other calls below do what they are for, and that the cache of a
      field, `__ic..`, has the place of that field;
    - the types that the source writes.
  Only functions that are functions of what they are given are judged (LumeSource.pure_): with an effect, a function is left out.
-/
import LumeSource
open Lean Elab Command LumeAsm LumeSource

namespace LumeData

/-- What the data part of the file says: the bytes of its texts, the names of the fields of its shapes, its constant objects. -/
structure Data where
  texts : List (String × T) := []
  quads : List (String × List String) := []
  deriving Inhabited

def dataOf (asm : String) (want : String → Bool) : Data := Id.run do
  let mut d : Data := {}; let mut l := ""; let mut qs : List String := []; let mut on := false
  for x in asm.splitOn "\n" do
    let t := x.trim
    if t.endsWith ":" && !t.contains ' ' then
      if on && !qs.isEmpty then d := { d with quads := (l, qs.reverse) :: d.quads }
      l := t.dropRight 1; qs := []; on := want l
    else if on then
      if t.startsWith ".quad " then qs := (t.drop 6).trim :: qs
      else if t.startsWith ".asciz \"" then
        if l.startsWith ".Ls_" then d := { d with texts := (l, bytesCode (bytes ((t.drop 8).dropRight 1).toList)) :: d.texts }
      else if t.isEmpty || t.startsWith "." then pure ()
      else on := false
  if on && !qs.isEmpty then d := { d with quads := (l, qs.reverse) :: d.quads }
  return d

structure World where
  cx : Ctx
  data : Data
  /-- all the functions that are read -/
  fns : List Fun
  /-- functions that have a second version, `__rsr_f`, that is given the parts of a value in place of the value: which parameters, in their order, and for each the constructor or the shape -/
  apart : List (String × List (Nat × String)) := []

def con? (l : String) : Option (String × Nat) :=
  if l.startsWith "__c_" then
    let p := (l.drop 4).splitOn "_"
    match p.getLast? >>= String.toNat? with
    | some n => some ("_".intercalate p.dropLast, n)
    | none => none
  else none

/-- `__rsr_f` is `f`. -/
def base (f : String) : String := if f.startsWith "__rsr_" then f.drop 6 else f

/-- The names of the parts of an object, in the order they lie in. -/
def partsOf (w : World) (l : String) : Option (List String) := if l == "@one" then some ["0"] else match con? l with
  | some (_, n) => some ((List.range n).map toString)
  | none => if l.startsWith "#" then some ((l.drop 1).splitOn ",") else (w.data.quads.lookup l).map fun qs => (qs.drop 2).map (·.drop 4)

/-- What `__rsr_f` is given, as what `f` is given. -/
def together (w : World) (f : String) (xs : List T) : List T := Id.run do
  if base f == f then return xs
  let some put := w.apart.lookup (base f) | return xs
  let mut out := []; let mut rest := xs; let mut n := 0
  for (k, l) in put do
    let some fs := partsOf w l | return xs
    out := out ++ rest.take (k - n); rest := rest.drop (k - n); n := k + 1
    let part := rest.take fs.length
    rest := rest.drop fs.length
    let v := if l == "@one" then s!"(F_con_Cons {part.headD "0"} (F_con_Nil 0))" else match con? l with
      | some (c, _) => s!"(F_con_{c} {" ".intercalate part})"
      | none => let l := ((fs.zip part).toArray.qsort (fun a b => a.1 < b.1)).toList; s!"(F_mk_{"_".intercalate (l.map (·.1))} {" ".intercalate (l.map (·.2))})"
    out := out ++ [v]
  return out ++ rest

/-- The second versions, from the code: `f` looks whether the value has the shape, reads its parts, and goes to `__rsr_f`. That it gives these parts is seen in `step`. -/
partial def apartOf (cs : List (String × Array Line)) (fns : List Fun) (d : Data) : List (String × List (Nat × String)) :=
  cs.filterMap fun (n, c) => if !cs.any (·.1 == "__rsr_" ++ n) then none else (seen n c).orElse fun _ => guess n
where
  /-- With no such look in the code, which value it is is guessed: a parameter whose fields the source reads, and a shape that has them and as many as are given.
      A wrong guess proves nothing: the second version is judged as given that shape, and whoever calls it is read as giving it that. -/
  guess (n : String) : Option (String × List (Nat × String)) := do
    let f ← fns.find? (·.name == n)
    let c ← cs.lookup ("__rsr_" ++ n)
    let put := (c.toList.filterMap fun l => match l with | .ins "movq" [s, d] => if ["%rdi", "%rsi", "%rdx", "%rcx", "%r8", "%r9"].contains s && d.startsWith "-" then some s else none | _ => none).eraseDups.length
    let up := (c.toList.flatMap fun l => match l with | .ins _ a => a.filter fun s => s.endsWith "(%rbp)" && !s.startsWith "-" && s ≠ "(%rbp)" | _ => []).eraseDups.length
    -- how many things more are given than there are parameters
    let more := (if up > 0 then 6 + up else put) - f.params.length
    -- the fields that the source reads of a parameter, and those that the code of the first version reads of it
    let ls := (cs.lookup n).getD #[]
    let at_ (i : Nat) : String × List String := match ls[i]? with | some (.ins o a) => (o, a) | _ => ("", [])
    let read (k : Nat) : List String := (List.range ls.size).filterMap fun i =>
      if at_ i == ("movq", [s!"-{8 * (k + 1)}(%rbp)", "%rdi"]) && at_ (i + 1) == ("testq", ["$7", "%rdi"]) then
        (List.range 14).findSome? fun j => match at_ (i + j) with | ("leaq", [l, "%rsi"]) => if l.startsWith "__k_" then some ((l.drop 4).dropRight 6) else none | _ => none
      else none
    let can : List (Nat × String × Nat) := (f.params.zip (List.range f.params.length)).flatMap fun (x, k) =>
      let used := (fieldsOf x f.body ++ read k).eraseDups
      if used.isEmpty then [] else
      d.quads.filterMap fun (l, qs) => if l.startsWith "__r_" && used.all fun g => qs.contains s!"__k_{g}" then some (k, l, qs.length - 3) else none
    -- a record that is never made in the code has no shape there: its fields, as they are read
    let bare := (f.params.zip (List.range f.params.length)).filterMap fun (x, k) =>
      let used := (fieldsOf x f.body).eraseDups
      if used.length != more + 1 then none else
      -- they lie in the order in which the source writes such a record, where it writes one; else in the order they are read
      let order := ((fns.flatMap (recsOf ·.body)).find? fun l => l.length == used.length && l.all used.contains).getD used
      some (k, "#" ++ ",".intercalate order, more)
    let can := can ++ bare
    match can.find? fun (_, _, m) => m == more with
    | some (k, l, _) => some (n, [(k, l)])
    | none => can.findSome? fun (k, l, m) => (can.find? fun (k', _, m') => k < k' && m + m' == more).map fun (k', l', _) => (n, [(k, l), (k', l')])
  recsOf : E → List (List String)
    | .field a _ | .not a => recsOf a
    | .num _ | .var _ | .tru _ | .str _ => []
    | .bin _ a b | .let_ _ a b => recsOf a ++ recsOf b
    | .ite a b c => recsOf a ++ recsOf b ++ recsOf c
    | .call _ l | .list l => l.flatMap recsOf
    | .rec_ l => l.map (·.1) :: l.flatMap fun (_, e) => recsOf e
    | .upd e l => recsOf e ++ l.flatMap fun (_, e) => recsOf e
    | .mtch e l => recsOf e ++ l.flatMap fun (_, _, e) => recsOf e
  fieldsOf (x : String) : E → List String
    | .field (.var y) g => if x == y then [g] else []
    | .num _ | .var _ | .tru _ | .str _ => []
    | .bin _ a b | .let_ _ a b => fieldsOf x a ++ fieldsOf x b
    | .not a | .field a _ => fieldsOf x a
    | .ite a b c => fieldsOf x a ++ fieldsOf x b ++ fieldsOf x c
    | .call _ l => l.flatMap (fieldsOf x)
    | .list l => l.flatMap (fieldsOf x)
    | .rec_ l => l.flatMap fun (_, e) => fieldsOf x e
    | .upd e l => fieldsOf x e ++ l.flatMap fun (_, e) => fieldsOf x e
    | .mtch e l => fieldsOf x e ++ l.flatMap fun (_, _, e) => fieldsOf x e
  seen (n : String) (c : Array Line) : Option (String × List (Nat × String)) := Id.run do
    let mut l := []
    -- a list of one thing, given as that thing
    for i in [0:c.size] do
      if let (some (.ins "movq" [s, "%rax"]), some (.ins "leaq" ["__c_Cons_2(%rip)", "%rcx"]), some (.ins "cmpq" ["%rcx", "(%rax)"]), some (.ins "movq" ["16(%rax)", "%rax"]), some (.ins "leaq" ["__c_Nil_0(%rip)", "%rcx"]), some (.ins "cmpq" ["%rcx", "%rax"])) :=
          (c[i]?, c[i+5]?, c[i+6]?, c[i+8]?, c[i+9]?, c[i+10]?) then
        if let some k := (s.dropRight 6).toInt? then if k < 0 then return some (n, [(((-k) / 8 - 1).toNat, "@one")])
      if (match c[i]? with | some (.ins "call" [t]) => t != "__rt_cond" | _ => false) then break
    for i in [0:c.size] do
      if let (some (.ins "movq" [s, "%rax"]), some (.ins "leaq" [t, "%rcx"]), some (.ins "cmpq" ["%rcx", "(%rax)"])) := (c[i]?, c[i+5]?, c[i+6]?) then
        if s.endsWith "(%rbp)" && t.endsWith "(%rip)" then if let some k := (s.dropRight 6).toInt? then
          if k < 0 then l := l ++ [(((-k) / 8 - 1).toNat, t.dropRight 6)]
      let on := match c[i]? with | some (.ins "jmp" [t]) => t == "__rsr_" ++ n | some (.ins "call" [t]) => t == "__rsr_" ++ n | _ => false
      if on || (match c[i]? with | some (.ins "call" [t]) => t != "__rt_cond" | _ => false) then break
    return if l.isEmpty then none else some (n, (l.eraseDups.toArray.qsort fun a b => a.1 < b.1).toList)

/-- The constructors of the type that has this one, and which it is. -/
def tagOf (w : World) (c : String) : Except String Nat :=
  if c == "Nil" then .ok 0 else if c == "Cons" then .ok 1 else
  match consOf w.cx c with
  | some (_, d) => match d.cons.findIdx? (·.1 == c) with | some i => .ok i | none => .error c
  | none => .error s!"the constructor {c}"

/-- The type of a value, by the number that stands for it. -/
def tyOf (p : Path) (x : Sum) : Ty :=
  match x.ts, x.k with
  | [(a, 1)], 0 => (p.tys.lookup a).getD (if ((literal? a).getD 0) ≥ half * 2 then .mk "str" [] else unknown)
  | _, _ => if x.ts.isEmpty && x.k ≥ half then .mk "str" [] else intT
def isInt (t : Ty) : Bool := t == intT || t == .mk "bool" []
def known (t : Ty) : Bool := match t with | .mk "?" _ => false | _ => true

/-- A type with the names of types taken away. -/
def plainTy (w : World) (t : Ty) : Ty := match valueOf w.cx t "x" with | .num _ => (if t == .mk "bool" [] then t else intT) | .code _ t => t | _ => unknown

def nameOf (x : Sum) : Option T := match x.ts, x.k with | [(a, 1)], 0 => some a | _, _ => none

/-- A text in its word: the lowest byte is its length times 8, and 2. -/
def inWord (n : Int) : Option T :=
  let n := n.toNat
  if n % 8 ≠ 2 then none else
    let l := (n % 256) / 8
    if l > 7 then none else some (bytesCode ((List.range l).map fun i => n / 256 ^ (i + 1) % 256))

def codeName (v : Sum) : Sum := v

/-- What a word stands for. Of an object made here: its constructor or shape over what its parts stand for; from then on no part of it may change. -/
partial def den (w : World) (p : Path) (r : Sum) : Except String (Path × Sum) := do
  if let some n := r.lit? then
    if n % 2 ≠ 0 then return (p, .ofInt (n.fdiv 2))
    let some c := inWord n | throw s!"the word {n}"
    return (p, .name c)
  if let some v := p.ghost.lookup r then return (p, v)
  let some a := nameOf r | if r.k % 2 ≠ 0 then if let some h := r.shift? 2 then return (p, h)
                           return ({ p with need := p.need ++ [s!"({r.text} % 2 = 1)"] }, .name s!"(({r.text} - 1) / 2)")
  match p.objs.lookup a with
  | some (tag, fs) =>
    let mut p := { p with shut := a :: p.shut }
    let parts (n : Nat) : Except String (List Sum) := (List.range n).mapM fun i => match fs.lookup ((8 * (i + 1) : Nat) : Int) with | some x => .ok x | none => .error "an object with a place not written"
    let mut c := ""; let mut t := unknown
    if let some (k, n) := con? tag then
      let mut xs := []
      for x in ← parts n do
        let (q, y) ← den w p x
        p := q; xs := xs ++ [y.text]
      c := s!"(F_con_{k} {" ".intercalate xs})"
      t := if k == "Cons" then listOf unknown else match consOf w.cx k with | some (n, d) => .mk n (d.params.map fun _ => unknown) | none => unknown
    else
      let some qs := w.data.quads.lookup tag | throw s!"the shape {tag}"
      let names := (qs.drop 2).map (·.drop 4)
      let mut xs := []
      for (f, x) in names.zip (← parts names.length) do
        let (q, y) ← den w p x
        p := q; xs := xs ++ [(f, y.text)]
      xs := xs.toArray.qsort (fun a b => a.1 < b.1) |>.toList
      c := s!"(F_mk_{"_".intercalate (xs.map (·.1))} {" ".intercalate (xs.map (·.2))})"
      t := .mk "{}" []
    return ({ p with ghost := (r, .name c) :: p.ghost, tys := (c, t) :: p.tys }, .name c)
  | none => return ({ p with need := p.need ++ [s!"({r.text} % 2 = 1)"] }, .name s!"(({r.text} - 1) / 2)")

/-- A long value gets the name that it has in the source. -/
def shorter (p : Path) (v : Sum) : Path × Sum :=
  match longName v with
  | some (d, t) =>
    if p.defs.any (·.1 == d) then (p, .name d) else
    let (l, h) := range p v
    ({ p with defs := (d, t) :: p.defs, vars := p.vars ++ [d], bound := if l > -(half * half) && h < half * half then (d, l, h) :: p.bound else p.bound }, .name d)
  | none => (p, v)

def inState (p : Path) (t : T) : Path :=
  match stateName t with
  | [_, _] => let u := s!"u{hash t}"; { p with world := u, vars := p.vars ++ [u], defs := (u, t) :: p.defs }
  | _ => { p with world := t }

/-- A new word for a value. -/
def word (w : World) (p : Path) (v : Sum) (t : Ty) : R (Path × Sum) := do
  let (p, v) := shorter p v
  let t := plainTy w t
  let (p, r) ← fresh p "r"
  -- what the word is, is said when its lowest bit is asked for (`split`)
  let h := if t == intT then [fits v] else if t == .mk "bool" [] then [s!"({v.text} = 0 ∨ {v.text} = 1)"] else []
  let par := if known t && !isInt t then (r, false) :: p.par else p.par
  let tys := match nameOf v with | some a => (a, t) :: p.tys | none => p.tys
  return ({ p with rep := p.rep ++ h ++ [fitsT r], ghost := (.name r, v) :: p.ghost, bound := (r, -half, half - 1) :: p.bound, par, tys }, .name r)

/-- On the way where a word is odd it is `2n+1`. -/
def opened (p : Path) (a : T) (v : Sum) : Path :=
  let e : Sum := (v.scale 2).add (.ofInt 1)
  let q := { p with rep := p.rep ++ [smallT v.text], par := (a, true) :: p.par }
  let q := match nameOf v with | some n => { q with bound := (n, -(half / 2), half / 2 - 1) :: q.bound } | none => { q with sums := (v, -(half / 2), half / 2 - 1) :: q.sums }
  settle { q with objs := q.objs.map fun (o, t, fs) => (o, t, fs.map fun (k, x) => (k, x.subst a e)) } e a

/-- A word whose lowest bit is asked for and not known yet: the two ways. -/
def split (p : Path) (x : Sum) : Option (Path × Path) := do
  let a ← nameOf x
  if (p.par.lookup a).isSome then none else
  let v ← p.ghost.lookup x
  let big := if tyOf p v == intT then [s!"(¬ {smallT v.text})"] else []
  return (opened p a v, { p with par := (a, false) :: p.par, rep := p.rep ++ [s!"({a} % 2 = 0)"] ++ big })

/-- `k(%reg)` -/
def place? (s : String) : Option (Int × String) :=
  match s.splitOn "(" with
  | [k, r] => if r.endsWith ")" && r.startsWith "%" && !r.contains ',' && r ≠ "%rip)" && r ≠ "%rbp)" && r ≠ "%rsp)" then
      (if k == "" then some 0 else k.toInt?).map (·, r.dropRight 1) else none
  | _ => none

/-- What stands in a part of an enum's value, or in an element of a list. -/
def partTy (w : World) (c : String) (i : Nat) (t : Ty) : Ty :=
  if c == "Cons" then (if i = 0 then (match t with | .mk "list" [e] => e | _ => unknown) else (match t with | .mk "list" _ => t | _ => listOf unknown)) else
  match consOf w.cx c with
  | some (n, d) => ((d.cons.lookup c).getD []).getD i unknown |> Ty.put (d.params.zip (match t with | .mk m l => if m == n && l.length == d.params.length then l else d.params.map fun _ => unknown))
  | none => unknown

def fieldTy (w : World) (f : String) (t : Ty) : Ty :=
  match t with
  | .mk n l => match w.cx.types.lookup n with
    | some d => match d.fields.lookup f with | some u => Ty.put (d.params.zip l) u | none => unknown
    | none => unknown

/-- The field of the record in a word. -/
def field (w : World) (p : Path) (r : Sum) (f : String) : R (Path × Sum) := do
  if let some (tag, fs) := (nameOf r).bind p.objs.lookup then
    let some qs := w.data.quads.lookup tag | throw s!"the shape {tag}"
    let some i := (qs.drop 2).findIdx? (· == s!"__k_{f}") | throw s!"the field {f}"
    let some x := fs.lookup ((8 * (i + 1) : Nat) : Int) | throw "an object with a place not written"
    return (p, x)
  let (p, v) ← den w p r
  let t := tyOf p v
  word w p (.name s!"(F_fld_{f} {v.text})") (fieldTy w f t)

/-- A constant object of the data part. -/
partial def constant (w : World) (p : Path) (l : String) : R (Path × Sum) := do
  if let some c := w.data.texts.lookup l then
    let (p, r) ← word w p (.name c) (.mk "str" []); return (p, r)
  if let some (c, 0) := con? l then
    let (p, r) ← word w p (.name s!"(F_con_{c} 0)") (match consOf w.cx c with | some (n, d) => .mk n (d.params.map fun _ => unknown) | none => listOf unknown)
    return ({ p with tags := (s!"&{l}", r.text) :: p.tags }, r)
  let some qs := w.data.quads.lookup l | throw s!"the address {l}"
  let tag := qs.headD ""
  let mut p := p; let mut fs := []; let mut k : Int := 8
  let some n := (match con? tag with | some (_, n) => some n | none => (w.data.quads.lookup tag).map (·.length - 2)) | throw s!"the address {l}"
  for q in (qs.drop 1).take n do
    match q.toInt? with
    | some i => fs := fs ++ [(k, Sum.ofInt i)]
    | none => let (q', x) ← constant w p q; p := q'; fs := fs ++ [(k, x)]
    k := k + 8
  let (q, o) ← fresh p "o"
  return ({ q with objs := (o, tag, fs) :: q.objs, par := (o, false) :: q.par, rep := q.rep ++ [s!"({o} % 2 = 0)", fitsT o], shut := o :: q.shut }, .name o)

/-- Whether the last comparison was of equal things, when it is known. -/
def zeroOf (p : Path) : Option Bool :=
  match p.bit with
  | some t => (odd? p t).map (!·)
  | none => match p.cmp with
    | some (x, y) => match x.lit?, y.lit? with
      | some a, some b => some (a == b)
      | _, _ => p.zero
    | none => p.zero

/-- What a word stands for, when that is known. -/
def plain (p : Path) (x : Sum) : Option Sum :=
  if let some n := x.lit? then (if n % 2 ≠ 0 then some (.ofInt (n.fdiv 2)) else (inWord n).map .name) else
  match p.ghost.lookup x with
  | some v => some v
  | none => if x.k % 2 ≠ 0 then x.shift? 2 else none

/-- A value, and where it is the name of what the bits of two numbers gave, that. -/
def whole (p : Path) (x : Sum) : T := match (nameOf x).bind p.defs.lookup with | some t => if t.startsWith "(F_bit_" then t else x.text | none => x.text

def halts : List String := ["__rt_shc", "ctfail", "__rt_no_match", "__rt_not_bool", "__rt_need_int", "__gcv_fail"]

/-- One instruction, for what is not only of whole numbers; the rest is LumeAsm.instr. -/
partial def instr (w : World) (op : String) (a : List String) (p : Path) : R Next := do
  -- what LumeAsm.instr says of words is kept apart from what a comparison says of values
  let old (p : Path) : R Next := do
    let aside (q : Path) : Path := { q with hyps := p.hyps, rep := p.rep ++ q.hyps.drop p.hyps.length }
    let p := { p with cmpTag := none }
    match ← LumeAsm.instr [] op a p with
    | .go q => return .go (aside q)
    | .cases q r => return if op.startsWith "set" && p.bit.isNone then .cases q r else .cases (aside q) (aside r)
    | .fork l q r => return if op == "jo" || op == "jno" || p.bit.isSome then .fork l (aside q) (aside r) else .fork l q r
    | n => return n
  -- `x` is `&name` while it is only the address of a constructor or of a shape
  let addr (x : Sum) : Option String := (nameOf x).bind fun n => if n.startsWith "&" then some (n.drop 1) else none
  let value (p : Path) (x : Sum) : R (Path × Sum) := match addr x with
    | some l => constant w p l
    | none => return (p, x)
  let forked (x : Sum) (again : Path → R Next) : R Next := match split p x with
    | some (y, n) => return .again y n
    | none => again p
  match op, a with
  | "movabsq", [s, d] => return .go (← write p d (← read p s))
  | "leaq", [s, d] =>
    if s.endsWith "(%rip)" then
      let l := s.dropRight 6
      if l.startsWith "__c_" || l.startsWith "__r_" then return .go (← write p d (.name s!"&{l}"))
      let (p, x) ← constant w p l
      return .go (← write p d x)
    if let some (y, n) := (((s.splitOn "(").getD 1 "").dropRight 1).splitOn "," |>.findSome? fun r => (read p r).toOption.bind (split p) then return .again y n
    -- one less than an odd number that fits: it fits too
    if s.startsWith "-1(" && !s.contains ',' then
      let x ← read p ((s.drop 3).dropRight 1)
      if odd? p x == some true && (p.rep.contains (fits x) || p.sums.any (·.1 == x)) then
        let y := x.sub (.ofInt 1)
        -- to be proven from what is known here; from then on it is known
        return .go { (← write p d y) with owed := p.owed ++ [(p.hyps ++ p.rep, fits y)], rep := p.rep ++ [fits y] }
    old p
  | "pushq", [s] => if s == "%rbp" then return .go p else
      let (p, x) ← value p (← read p s); return .go { p with stack := x :: p.stack }
  | "movq", [s, d] =>
    -- a place counted from the top of the stack
    let top? (s : String) : Option Nat := if s.endsWith "(%rsp)" then (if s == "(%rsp)" then some 0 else (s.dropRight 6).toNat?).map (· / 8) else none
    if let some k := top? s then
      let some x := p.stack[k]? | throw s!"the operand {s}"
      return .go (← write p d x)
    if let some k := top? d then
      if k ≥ p.stack.length then throw s!"the operand {d}"
      let (p, x) ← value p (← read p s)
      return .go { p with stack := p.stack.set k x }
    if let some (k, b) := place? s then
      let x ← read p b
      if let some (_, fs) := (nameOf x).bind p.objs.lookup then
        let some y := fs.lookup k | throw "a place of an object that is not written"
        return .go (← write p d y)
      let some c := (nameOf x).bind p.tags.lookup | throw s!"the memory {s}"
      let some (c, n) := con? c | throw s!"the memory {s}"
      if k < 8 || k % 8 ≠ 0 || k / 8 > n then throw s!"the memory {s}"
      let (p, v) ← den w p x
      let i := (k / 8 - 1).toNat
      let (p, r) ← word w p (.name s!"(F_part_{c}_{i} {v.text})") (partTy w c i (tyOf p v))
      return .go (← write p d r)
    if let some (k, b) := place? d then
      let x ← read p b
      let y ← read p s
      let some o := nameOf x | throw s!"the memory {d}"
      let some (tag, fs) := p.objs.lookup o | throw s!"a write to {d}"
      if p.shut.contains o then throw "a change of a value that was given away"
      if k < 0 || k % 8 ≠ 0 || k + 8 > roomOf o then throw s!"a write to {d}, past the {roomOf o} bytes that were asked for"
      if k = 0 then
        let some l := addr y | throw "an object with no constructor"
        return .go { p with objs := (o, l, fs) :: p.objs.filter (·.1 ≠ o) }
      let (p, y) ← value p y
      if (nameOf y) == some o then throw "an object in itself"
      return .go { p with objs := (o, tag, (k, y) :: fs.filter (·.1 ≠ k)) :: p.objs.filter (·.1 ≠ o) }
    if s == "%rsp" || d == "%rsp" then return .go p
    let x ← read p s
    if (slot? d).isSome || s.startsWith "%" then
      let (p, x) ← value p x
      return .go (← write p d x)
    return .go (← write p d x)
  | "cmpq", [s, d] =>
    let y ← if (place? s).isSome then throw s!"cmpq {s}" else read p s
    if let some l := addr y then
      -- which constructor
      let some (c, _) := con? l
        | do
          let some (0, b) := place? d | throw "a comparison of shapes"
          let b ← read p b
          let (p, b) ← value p b
          let yes (p : Path) (x y : Sum) : Next := .go { p with cmp := some (x, y), cmpTag := none, exact_ := none, bit := none }
          if let some (tag, _) := (nameOf b).bind p.objs.lookup then return yes p (.ofInt (if tag == l then 0 else 1)) (.ofInt 0)
          let (p, v) ← den w p b
          return yes p (.name s!"(F_shape {v.text})") (.ofInt (hash l).toNat)
      let k ← tagOf w c
      let b ← match place? d with | some (0, b) => read p b | some _ => throw s!"cmpq {d}" | none => read p d
      let (p, b) ← value p b
      if (match (nameOf b).bind p.objs.lookup with | some _ => true | _ => false) then throw "a match on a value made here"
      let (p, v) ← den w p b
      let some n := nameOf b | throw "a match on a number"
      if (place? d).isSome && !(known (tyOf p v) && !isInt (tyOf p v)) && !p.hyps.contains s!"((F_tag {v.text}) ≠ -1)" then throw "a constructor asked of a word that may be no address"
      return .go { p with cmp := some (.name s!"(F_tag {v.text})", .ofInt k), cmpTag := some (n, l), exact_ := none, bit := none }
    if (place? d).isSome then throw s!"cmpq {d}"
    let x ← read p d
    if y.lit? == some 0 then if let some (u, v) := (nameOf x).bind p.signs.lookup then
      return .go { p with cmp := some (u, v), cmpTag := none, exact_ := none, bit := none }
    if let some n := y.lit? then if n % 8 = 2 && (nameOf x).isSome then
      if (p.ghost.lookup x).isSome then
        let (p, v) ← den w p x
        let (p, t) ← den w p y
        return .go { p with cmp := some (v, t), cmpTag := none, exact_ := none, bit := none }
    forked x fun p => forked y fun p => do
      -- two small numbers are compared as their words are
      match (if x.k % 2 ≠ 0 then x.shift? 2 else none), (if y.k % 2 ≠ 0 then y.shift? 2 else none) with
      | some x, some y => return .go { p with cmp := some (x, y), cmpTag := none, exact_ := none, bit := none }
      | _, _ => match odd? p x, odd? p y with
        | some a, some b => if a ≠ b then return .go { p with cmp := some (.ofInt 1, .ofInt 0), cmpTag := none, exact_ := none, bit := none } else old p
        | _, _ => old p
  | "testb", ["$1", r] =>
    let some full := [("%al", "rax"), ("%dl", "rdx"), ("%cl", "rcx"), ("%dil", "rdi"), ("%sil", "rsi"), ("%bl", "rbx"), ("%r8b", "r8")].lookup r | throw s!"testb of {r}"
    forked (← readReg p full) old
  | "testb", ["$7", "%al"] =>
    -- is it the address of an object? if not, it has no constructor
    let x ← readReg p "rax"
    let (p, v) ← den w p x
    let t := tyOf p v
    let yes := { p with cmpTag := none, exact_ := none, bit := none, cmp := some (.ofInt 0, .ofInt 0) }
    if known t && !isInt t && t != .mk "str" [] then return .go yes
    let no := s!"((F_tag {v.text}) = -1)"
    if p.hyps.contains no then return .go { yes with cmp := some (.ofInt 1, .ofInt 0) }
    if p.hyps.contains s!"((F_tag {v.text}) ≠ -1)" then return .go yes
    match nameOf x with
    | none => throw "a match on a number"
    | some a => return .cases { yes with rep := yes.rep ++ [s!"({a} % 2 = 0)"], hyps := yes.hyps ++ [s!"((F_tag {v.text}) ≠ -1)"], par := if (p.par.lookup a).isSome then p.par else (a, false) :: p.par }
                              { yes with hyps := yes.hyps ++ [no], cmp := some (.ofInt 1, .ofInt 0) }
  | "mulq", [s] =>
    -- the high half of a product is kept with what it is a product of, for the division it is a part of
    let x ← read p "%rax"; let k ← read p s
    match ← old p with
    | .go q =>
      if let some a := (readReg q "rdx").toOption.bind nameOf then return .go { q with signs := (a, x, k) :: q.signs } else return .go q
    | n => return n
  | "shrq", [s, d] =>
    let x ← read p d
    let n ← old p
    -- a division by a number that is written, as a product: `x * u / 2^64 / 2^s` is `x / d`
    if let (some (v, k), some s, .go q) := ((nameOf x).bind p.signs.lookup, lit? s, n) then
      if let some u := k.lit? then
        let u := u % 18446744073709551616
        let (l, h) := range p v
        if u > 0 && l ≥ 0 then
          let m : Int := 18446744073709551616 * 2 ^ s.toNat
          let by_ := (m + u - 1) / u
          let y ← read q d
          let z := quotS v (.ofInt by_)
          return .go { (← write q d z) with need := q.need ++ [s!"({z.text} = {y.text})"], sums := (z, 0, h / by_) :: q.sums }
    return n
  | "incq", [d] =>
    -- one more than an even number that fits: it fits too
    let x ← read p d
    if odd? p x == some false && p.rep.contains (fits x) then
      let y := x.add (.ofInt 1)
      let q ← write p d y
      return .go (quiet { q with owed := p.owed ++ [(p.hyps ++ p.rep, fits y)], rep := p.rep ++ [fits y] })
    old p
  | "andq", [s, d] =>
    let x ← read p d; let y ← read p s
    if x.lit? == some 0 || y.lit? == some 0 then return .go (quiet (← write p d (.ofInt 0)))
    if x.lit? == some (-1) then return .go (quiet (← write p d y))
    if y.lit? == some (-1) then return .go (quiet p)
    forked x fun p => match split p y with
      | some (a, b) => return .again a b
      | none => do
        let raw := (odd? p x).isNone || (odd? p y).isNone
        match ← old p with
        | .go q => if raw then return .go { q with defs := (match nameOf (← read q d) with | some a => [(a, s!"(F_bit_and {whole p x} {whole p y})")] | none => []) ++ q.defs, rep := q.rep ++ [s!"({(← read q d).text} = (F_bit_and {x.text} {y.text}))"] } else return .go q
        | n => return n
  | "orq", [s, d] | "xorq", [s, d] =>
    let x ← read p d; let y ← read p s
    if op == "xorq" && s == d then return ← old p
    if op == "xorq" && y.lit? == some 0 then return .go (quiet { p with rep := p.rep ++ [s!"((F_bit_xor {x.text} {y.text}) = {x.text})"] })
    if op == "xorq" && y.lit? == some (-1) then
      match ← old p with
      | .go q => return .go { q with rep := q.rep ++ [s!"((F_bit_xor {x.text} (-1 : Int)) = -1 - {x.text})"] }
      | n => return n
    if (p.ghost.lookup x).isSome || (p.ghost.lookup y).isSome then return ← (if op == "xorq" then old p else throw "orq")
    let (p, r) ← fresh p "b"
    let kind := if op == "orq" then "or" else "xor"
    let more := if op == "xorq" then [s!"({y.text} ≠ 0 ∨ {r} = {x.text})", s!"({y.text} ≠ -1 ∨ {r} = -1 - {x.text})"] else []
    let q ← write p d (.name r)
    return .go (quiet { q with defs := (r, s!"(F_bit_{kind} {whole p x} {whole p y})") :: p.defs, bound := (r, -half, half - 1) :: p.bound, rep := p.rep ++ [fitsT r, s!"({r} = (F_bit_{kind} {x.text} {y.text}))"] ++ more })
  | "jmp", [l] => if halts.contains l then return .stop else return .jump l p
  | "sarq", ["%cl", d] | "salq", ["%cl", d] | "shlq", ["%cl", d] =>
    -- a shift by a number that is not written: what the processor makes of the two
    let x ← read p d; let y ← read p "%rcx"
    if (p.ghost.lookup x).isSome || (p.ghost.lookup y).isSome then throw s!"{op} of a word"
    -- the processor looks only at the last six bits of the count: that there are no others is to be proven
    let p := { p with need := p.need ++ [s!"((0 : Int) ≤ {y.text} ∧ {y.text} < 64)"] }
    let (p, r) ← fresh p "b"
    let q ← write p d (.name r)
    return .go (quiet { q with defs := (r, s!"(F_bit_{if op == "sarq" then "shr" else "shl"} {x.text} {y.text})") :: p.defs, bound := (r, -half, half - 1) :: p.bound, rep := p.rep ++ [fitsT r, s!"({r} = (F_bit_{if op == "sarq" then "shr" else "shl"} {x.text} {y.text}))"] })
  | "call", [f] =>
    if halts.contains f then return .stop
    -- where a program has its own meaning for an operator, the runtime asks first which one is meant; for numbers and texts it is the same
    let given₀ := f
    -- the operator of a type, called by its name
    let f := match f.splitOn "_" |>.filter (· ≠ "") with
      | ["impl", t, o] => if (match w.cx.types.lookup t with | some d => !d.fields.isEmpty | none => false) && ["add", "sub", "mul", "div", "rem", "neg"].contains o then s!"__tr_{o}" else f
      | _ => f
    let f := ([("__tr_radd", "addv"), ("__tr_rsub", "__rt_sub"), ("__tr_rmul", "__rt_mul"), ("__tr_rdiv", "__rt_div"), ("__tr_rrem", "__rt_mod"), ("__tr_add", "addv"), ("__tr_sub", "__rt_sub"), ("__tr_mul", "__rt_mul"), ("__tr_div", "__rt_div"), ("__tr_rem", "__rt_mod"), ("__tr_show", "str")].lookup f).getD f
    let arg (p : Path) (r : String) : R (Path × Sum) := do let (p, x) ← value p (← read p r); den w p x
    -- `__tr_radd` is given the two the other way round
    let turned := ["__tr_radd", "__tr_rsub", "__tr_rmul", "__tr_rdiv", "__tr_rrem"].contains given₀
    let two : R (Path × Sum × Sum) := do
      let (p, x) ← arg p "%rdi"; let (p, y) ← arg p "%rsi"; return if turned then (p, y, x) else (p, x, y)
    let answer (p : Path) (v : Sum) (t : Ty) : R Next := do
      let (p, r) ← word w (callSaved p) v t
      return .go (setReg p "rax" r)
    let quot (x y : Sum) : Sum := quotS x y
    -- the runtime counts only with numbers: on this way they are
    let nums (p : Path) (l : List Sum) : R Path := do
      for x in l do
        let t := tyOf p x
        if known t && !isInt t then throw "a sum of a value that is not a number"
      return { p with rep := p.rep ++ l.filterMap fun x => if x.lit?.isSome then none else some (fits x) }
    let own (t : Ty) : Bool := match t with | .mk n _ => match w.cx.types.lookup n with | some d => !d.fields.isEmpty | none => false
    let real (p : Path) (v : Sum) : Bool := (own (tyOf p v) && !["cmpv", "eqv"].contains f) || tyOf p v == .mk "f64" [] || tyOf p v == .mk "dec" [] || ((nameOf v).map (·.startsWith "(F_mk_coefficient_precision_scale ")).getD false
    if let some n := [("addv", "plus"), ("__rt_sub", "fminus"), ("__rt_mul", "ftimes"), ("__rt_div", "fover"), ("__rt_mod", "frest"), ("cmpv", "forder"), ("eqv", "fsame")].lookup f then
      let (q, x, y) ← two
      let some_ (v : Sum) : Bool := w.cx.every && !known (tyOf q v)
      let str (v : Sum) : Bool := tyOf q v == .mk "str" []
      if real q x || real q y || (f != "eqv" && (some_ x || some_ y) && !str x && !str y) then
        let v := s!"(F_{n} {x.text} {y.text})"
        if f == "cmpv" then
          let (q, c) ← fresh (callSaved q) "c"
          return .go (setReg { q with signs := (c, .name v, .ofInt 0) :: q.signs } "rax" (.name c))
        if f == "eqv" then
          let q := callSaved q
          return .cases (setReg { q with hyps := q.hyps ++ [s!"({v} = 1)"] } "rax" (.ofInt 1)) (setReg { q with hyps := q.hyps ++ [s!"({v} = 0)"] } "rax" (.ofInt 0))
        return ← answer q (.name v) (if own (tyOf q x) || own (tyOf q y) || !(real q x || real q y) then unknown else .mk "f64" [])
    if f == "__tr_neg" then
      let (q, x) ← arg p "%rdi"
      if own (tyOf q x) || (w.cx.every && !known (tyOf q x)) then return ← answer q (.name s!"(F_fneg {x.text})") unknown
      if real q x then return ← answer q (.name s!"(F_fminus {(Sum.ofInt 0).text} {x.text})") (.mk "f64" [])
      return ← answer (← nums q [x]) ((Sum.ofInt 0).sub x) intT
    -- these two give a word: 1 or 0, and -1, 0 or 1
    if f == "__tr_eq" || f == "__tr_cmp" then
      let (q, x, y) ← two
      let q := callSaved q
      let on (h : T) (n : Int) : Path := setReg { q with hyps := q.hyps ++ [h] } "rax" (.ofInt n)
      if f == "__tr_eq" then
        let e := s!"(F_fsame {x.text} {y.text})"
        return if real q x || real q y then .cases (on s!"({e} = 1)" 3) (on s!"({e} = 0)" 1) else .cases (on s!"({x.text} = {y.text})" 3) (on s!"({x.text} ≠ {y.text})" 1)
      let t := tyOf q x; let u := tyOf q y
      let some_ (t : Ty) : Bool := w.cx.every && !known t && t != .mk "str" [] && u != .mk "str" []
      let c := if real q x || real q y || some_ t || (t != .mk "str" [] && some_ u) then some s!"(F_forder {x.text} {y.text})" else if t == .mk "str" [] || u == .mk "str" [] then some s!"(F_torder {x.text} {y.text})" else none
      let (a, b) := match c with | some c => (c, "((0 : Int))") | none => (x.text, y.text)
      return .three (on s!"({a} < {b})" (-1)) (on s!"({a} = {b})" 1) (on s!"({a} > {b})" 3)
    match f with
    | "__rt_wadd" => let (p, x, y) ← two; answer p (.name s!"(F_wadd {x.text} {y.text})") intT
    | "__rt_wsub" => let (p, x, y) ← two; answer p (.name s!"(F_wsub {x.text} {y.text})") intT
    | "__rt_wmul" => let (p, x, y) ← two; answer p (.name s!"(F_wmul {x.text} {y.text})") intT
    | "addv" =>
      let (p, x, y) ← two
      let (s, t) := (tyOf p x, tyOf p y)
      let str (t : Ty) := known t && !isInt t
      if str s || str t then
        if (known s && s != .mk "str" []) || (known t && t != .mk "str" []) then throw "a sum of two values that are no texts"
        answer p (.name (catT x.text y.text)) (.mk "str" [])
      else if isInt s || isInt t then answer (← nums p [x, y]) (x.add y) intT
      else answer p (.name s!"(F_plus {x.text} {y.text})") unknown
    | "__rt_sub" => let (p, x, y) ← two; answer (← nums p [x, y]) (x.sub y) intT
    | "__rt_mul" => let (p, x, y) ← two; answer (← nums p [x, y]) (x.mul y) intT
    | "__rt_div" => let (p, x, y) ← two; let p ← nums p [x, y]; answer { p with rep := p.rep ++ [s!"({y.text} ≠ 0)"] } (quot x y) intT
    | "__rt_mod" => let (p, x, y) ← two; let p ← nums p [x, y]; answer { p with rep := p.rep ++ [s!"({y.text} ≠ 0)"] } (x.sub (y.mul (quot x y))) intT
    | "mkint" =>
      let x ← read p "%rdi"
      -- what the bits of two numbers gave is written as in the source
      let x := match (nameOf x).bind fun a => p.defs.lookup a with | some t => if t.startsWith "(F_bit_" then .name t else x | none => x
      answer p x intT
    | "cmpv" =>
      let (p, x, y) ← two
      if tyOf p x == .mk "str" [] || tyOf p y == .mk "str" [] then
        let (q, c) ← fresh (callSaved p) "c"
        return .go (setReg { q with signs := (c, .name s!"(F_torder {x.text} {y.text})", .ofInt 0) :: q.signs } "rax" (.name c))
      for v in [x, y] do
        let t := tyOf p v
        if known t && !isInt t then throw "an order of values that are not numbers"
      let (p, c) ← fresh (callSaved p) "c"
      return .go (setReg { p with signs := (c, x, y) :: p.signs } "rax" (.name c))
    | "eqv" =>
      let (p, x, y) ← two
      let p := callSaved p
      return .cases (setReg { p with hyps := p.hyps ++ [s!"({x.text} = {y.text})"] } "rax" (.ofInt 1)) (setReg { p with hyps := p.hyps ++ [s!"({x.text} ≠ {y.text})"] } "rax" (.ofInt 0))
    | "alloc" | "__lume_alloc_a" =>
      -- how many bytes were asked for is in the name: nothing is written past them (`roomOf`)
      let some size := (← read p "%rdi").lit? | throw "an object with a size that is not written"
      let (p, o) ← fresh (callSaved p) s!"s{size}o"
      return .go (setReg { p with objs := (o, "", []) :: p.objs, par := (o, false) :: p.par, rep := p.rep ++ [s!"({o} % 2 = 0)", fitsT o] } "rax" (.name o))
    | "__rt_cond" =>
      -- the word in %rax is even: true or false as an object, or a number on the heap
      let (p, v) ← den w p (← read p "%rax")
      if tyOf p v == .mk "bool" [] then return .go (setReg { quiet p with rep := p.rep ++ [s!"({v.text} = 0 ∨ {v.text} = 1)"] } "rax" ((v.scale 2).add (.ofInt 1)))
      -- of another value, what is not 0 is true
      return .cases (setReg { quiet p with hyps := p.hyps ++ [s!"({v.text} ≠ 0)"] } "rax" (.ofInt 3)) (setReg { quiet p with hyps := p.hyps ++ [s!"({v.text} = 0)"] } "rax" (.ofInt 1))
    | "__lume_bool" =>
      let (p, v) ← arg p "%rdi"
      let (p, r) ← word w (callSaved p) v unknown
      return .go (setReg p "rax" r)
    | "__rt_un2" =>
      let (p, x) ← den w p (← read p "%rax"); let (p, y) ← den w p (← read p "%rcx")
      let p ← nums (quiet p) [x, y]
      return .go (setReg (setReg p "rax" x) "rcx" y)
    | "lidx" =>
      -- the first thing of a list that is known to have one
      let (p, x) ← arg p "%rdi"
      if (← read p "%rsi").lit? != some 1 || !p.hyps.contains s!"((F_tag {x.text}) = {(Sum.ofInt 1).text})" then throw "a place in a list"
      answer p (.name s!"(F_part_Cons_0 {x.text})") (partTy w "Cons" 0 (tyOf p x))
    | "ord_at" => let (p, x, y) ← two; answer p (.name s!"(F_ord (F_at {x.text} {y.text}))") intT
    | "slicen" =>
      let (p, x) ← arg p "%rdi"; let (p, y) ← arg p "%rdx"; let (p, z) ← arg p "%rcx"
      answer p (.name s!"(F_slice {x.text} {y.text} {z.text})") (tyOf p x)
    | _ =>
      let g := base f
      let more := if g == f then 0 else ((w.apart.lookup g).map fun l => l.foldl (fun n (_, l) => n + ((partsOf w l).map (·.length)).getD 0 - 1) 0).getD 0
      -- `__tr_NAME_aN` asks which of the functions of this name is meant; `__impl_T_OP` is the operator of the type `T`
      let g := match (if g.startsWith "__tr_" then (g.drop 5).splitOn "_a" else []) with | [n, k] => if k.toNat?.isSome then n else g | _ => g
      if let some k := (if f.startsWith "__closure_call_" then (f.drop 15).toNat? else none) then
        if k > 5 then throw s!"the call {f} with things on the stack"
        let mut p := p; let mut xs := []
        for r in ["%rdi", "%rsi", "%rdx", "%rcx", "%r8", "%r9"].take (k + 1) do
          let (q, x) ← arg p r
          p := q; xs := xs ++ [x.text]
        let l := " ".intercalate (xs ++ [p.world])
        return ← answer (inState p s!"(W_apply{k} {l})") (.name s!"(F_apply{k} {l})") unknown
      if f == "__lume_global_get" then
        let some n := (← read p "%rdi").lit? | throw "a constant with a place that is not written"
        let some c := w.cx.made[((n - 1) / 2).toNat]? | throw "a constant that is not known"
        return ← answer p (.name s!"(F_the_{c} 0)") unknown
      if f == "__lume_try_begin" then throw "the start of a `try` in another form"
      if g ≠ f && !f.startsWith "__tr_" && (w.apart.lookup g).isNone then throw s!"the call {f}"
      let given := f; let f := g
      let some (n, t) := (match w.cx.effects.lookup f with | some (n, t) => some (n, t) | none => match w.cx.fns.find? (·.name == f) with
        | some g => some (g.params.length, g.ret)
        | none => match f with
          | "f64_pow" | "f64_atan2" => (builtins.lookup f).map (2, ·)
          | "count" | "str" | "chr" | "ord" | "toint" | "f64" | "f64_sqrt" | "f64_log" | "f64_log10" | "f64_exp" | "f64_abs" | "f64_sin" | "f64_cos" | "f64_floor" | "f64_ceil"
          | "f64_round" | "f64_from_bits" | "f64_int" | "f64_bits" | "f64_is_nan" | "f64_str" => (builtins.lookup f).map (1, ·)
          | "at" | "contains" | "starts_with" | "ends_with" => (builtins.lookup f).map (2, ·)
          | "slice" => some (3, ((readReg p "rdi").toOption.bind (plain p)).map (tyOf p) |>.getD unknown)
          | _ => none) | throw s!"the call {f}"
      let n := n + more
      let mut p := p; let mut xs := []
      let regs6 := ["%rdi", "%rsi", "%rdx", "%rcx", "%r8", "%r9"]
      for r in ["%rdi", "%rsi", "%rdx", "%rcx", "%r8", "%r9"].take n do
        let (q, x) ← arg p r
        p := q; xs := xs ++ [x.text]
      -- the seventh and the ones after it are on the stack
      for k in [regs6.length:n] do
        let some y := p.stack[k - 6]? | throw s!"the call {f} without its things on the stack"
        let (q, y) ← value p y
        let (q, x) ← den w q y
        p := q; xs := xs ++ [x.text]
      xs := together w given xs
      let state := (w.cx.effects.lookup f).isSome
      let l := " ".intercalate (if state then xs ++ [p.world] else if xs.isEmpty then ["0"] else xs)
      let c := s!"(F_{f} {l})"
      if state then p := inState p s!"(W_{f} {l})"
      if f == "count" then p := { p with rep := p.rep ++ [s!"({c} ≥ 0)"] }
      answer p (.name c) t
  | _, _ =>
    -- equal or not is known already: there is one way
    if let (some z, true) := (zeroOf p, op.startsWith "j" || op.startsWith "set") then
      let c := op.drop (if op.startsWith "j" then 1 else 3)
      if let some t := [("e", z), ("z", z), ("ne", !z), ("nz", !z)].lookup c then
        return if op.startsWith "set" then .go (setReg p "rax" (.ofInt (if t then 1 else 0))) else if t then .jump (a.headD "?") p else .go p
    if let (some (n, l), true) := (p.cmpTag, op == "je" || op == "jne") then
      let (y, m) ← cc p (op.drop 1)
      let has (p : Path) := { p with tags := (n, l) :: p.tags, cmpTag := none }
      return if op == "je" then .fork (a.headD "?") (has y) { m with cmpTag := none } else .fork (a.headD "?") { y with cmpTag := none } (has m)
    -- a division by 2, 4, 8, .. as it is written for a number that is not negative, and for one that is
    if let ("sarq", ["$63", d]) := (op, a) then
      let x ← read p d
      if let some (y, n) := split p x then return .again y n
      let (l, h) := range p x
      match ← old p with
      | .cases q r => return .cases { q with sums := (x, max l 0, h) :: q.sums } { r with sums := (x, l, min h (-1)) :: r.sums }
      | n => return n
    else
      if let ("sarq", some k, some x) := (op, lit? (a.headD ""), (read p (a.getD 1 "")).toOption) then
        let n : Int := 2 ^ k.toNat
        let y := x.sub (.ofInt (n - 1))
        let v? := if p.rep.contains s!"(0 ≤ {x.text})" then some x else if p.rep.contains s!"({y.text} < 0)" then some y else none
        if let some v := v? then
          let q := (quotS v (.ofInt n)).text
          let q' := quotS v (.ofInt n)
          let r ← write p (a.getD 1 "") q'
          let r := { r with need := p.need ++ [s!"({q} = {x.text} / {n})"], sums := (q', (range p x).1.fdiv n, (range p x).2.fdiv n) :: p.sums }
          return .go { r with cmp := none, exact_ := none, bit := none }
    -- a number put on and taken off again where the sum did not fit: the words go round, and are back where they were
    if let ([k, d], some (e, some v)) := (a, p.exact_) then if (op == "subq" || op == "addq") && (lit? k).isSome && ((read p d).toOption.bind nameOf) == some v then
      let k := (lit? k).getD 0
      let e := e.add (.ofInt (if op == "addq" then k else -k))
      let (l, h) := range p e
      if -half ≤ l && h < half then
        return .go { (← write p d e) with need := p.need ++ [fits e], cmp := none, exact_ := none, bit := none }
    if ["addq", "subq", "imulq", "sarq"].contains op then
      if let some (y, n) := a.findSome? fun r => (read p r).toOption.bind (split p) then return .again y n
    -- what is left of a division by `k` is less than `k`
    if let ("subq", some x, some y) := (op, (a[1]?).bind fun d => (read p d).toOption, (a[0]?).bind fun s => (read p s).toOption) then
      let e := x.sub y
      for (t, m) in e.ts do
        if t.startsWith "(tdiv " && m ≠ 0 && t.endsWith s!" (({m.natAbs} : Int)))" then
          let rest := { e with ts := e.ts.filter (·.1 != t) }
          let k : Int := m.natAbs
          if (rest.sub ((quotS rest (.ofInt k)).scale k)) == e then
            return ← old { p with sums := (e, if (range p rest).1 ≥ 0 then 0 else 1 - k, k - 1) :: p.sums }
    if op == "jo" || op == "jno" then
      -- where the sum did fit, nothing more is said of the word it would have been
      if let some (e, some v) := p.exact_ then
        let clean (q : Path) := { q with sums := (e, -half, half - 1) :: q.sums, rep := (q.rep.filter fun h => !(namesIn [v] h).contains v) ++ (if (longName e).isSome || e.text.contains 'd' then [fits e] else []) }
        match ← old p with
        | .fork l y n => return if op == "jno" then .fork l (clean y) n else .fork l y (clean n)
        | n => return n
    -- a comparison of two written numbers has one way
    if let some (x, y) := p.cmp then if op.startsWith "j" && p.bit.isNone then
      if let (some x, some y) := (x.lit?, y.lit?) then
        let t? : Option Bool := [("je", decide (x = y)), ("jz", decide (x = y)), ("jne", decide (x ≠ y)), ("jnz", decide (x ≠ y)), ("jl", decide (x < y)), ("jle", decide (x ≤ y)), ("jg", decide (x > y)), ("jge", decide (x ≥ y))].lookup op
        if let some t := t? then return if t then .jump (a.headD "?") p else .go p
    old p

/-- The read of a field as `lumec` writes it: a look at the cache, and else a call. Gives the field, the register, and the line after it. -/
def fastField (c : Array Line) (i : Nat) : Option (String × String × Nat) := Id.run do
  let show_ (k : Nat) : String := match c[i + k]? with
    | some (.ins o a) => s!"{o} {",".intercalate a}"
    | some (.lab l) => l ++ ":"
    | none => ""
  if show_ 0 ≠ "testq $7,%rdi" then return none
  let slow := (show_ 1).drop 4; let done_ := (show_ 9).drop 4
  let cache := ((show_ 5).drop 5).dropRight 11
  let key := ((show_ 11).drop 5).dropRight 11
  if !(key.startsWith "__k_") || !(cache.startsWith "__ic") then return none
  let should := ["testq $7,%rdi", s!"jnz {slow}", "testq %rdi,%rdi", s!"jz {slow}", "movq (%rdi),%rax", s!"cmpq {cache}(%rip),%rax", s!"jne {slow}",
    s!"movq {cache}+8(%rip),%rax", "movq (%rdi,%rax),%rax", s!"jmp {done_}", slow ++ ":", s!"leaq {key}(%rip),%rsi", s!"leaq {cache}(%rip),%rdx",
    "call __rt_recget_ic", done_ ++ ":"]
  if (List.range 15).map show_ == should then return some (key.drop 4, "%rdi", i + 15) else return none

/-- The start of a `try` as `lumec` writes it: the registers that belong to the caller are put away, `__lume_try_begin` is called, and they are taken back. It comes
    back a second time when something fails on the way, with another answer. What was put in a place of the frame before may then not be changed after: `after` is seen to by
    who asks. Gives the line after it. -/
def tryAt (c : Array Line) (i : Nat) : Option Nat := Id.run do
  let show_ (k : Nat) : String := match c[i + k]? with
    | some (.ins o a) => s!"{o} {",".intercalate a}"
    | some (.lab l) => l ++ ":"
    | none => ""
  let place := ["movq %rcx,%r11", "salq $2,%rcx", "addq %r11,%rcx", "salq $3,%rcx", "leaq __rt_try_regs(%rip),%r11", "addq %r11,%rcx"]
  let regs := [("%rbx", "(%rcx)"), ("%r12", "8(%rcx)"), ("%r13", "16(%rcx)"), ("%r14", "24(%rcx)"), ("%r15", "32(%rcx)")]
  let l := (show_ 30).drop 4
  let should := ["movq __rt_try_n(%rip),%rcx"] ++ place ++ regs.map (fun (r, m) => s!"movq {r},{m}") ++ ["call __lume_try_begin", "movq %rax,%rcx", "shrq $1,%rcx",
    "movq __rt_try_n(%rip),%r11", "addq %r11,%rcx", "subq $1,%rcx"] ++ place ++ regs.map (fun (r, m) => s!"movq {m},{r}") ++
    ["cmpq $3,%rax", s!"jne {l}", "movq %rax,%rdi", "call __rt_wipe_keep", l ++ ":"]
  if (List.range should.length).map show_ == should then return some (i + should.length) else return none

/-- How many registers a call reads. In doubt, all. -/
def reads (w : World) (f : String) : Nat :=
  if let some k := (if f.startsWith "__closure_call_" then (f.drop 15).toNat? else none) then min 6 (k + 1) else
  match w.fns.find? (·.name == f) with
  | some g => g.params.length
  | none => if f.startsWith "__rsr_" then 6 else if let some (n, _) := w.cx.effects.lookup f then n else ([("__tr_add", 2), ("__tr_sub", 2), ("__tr_mul", 2), ("__tr_div", 2), ("__tr_rem", 2), ("__tr_radd", 2), ("__tr_rsub", 2), ("__tr_rmul", 2), ("__tr_rdiv", 2), ("__tr_rrem", 2), ("__tr_eq", 2), ("__tr_cmp", 2), ("__tr_neg", 1), ("__lume_global_get", 1), ("__rt_wadd", 2), ("__rt_wmul", 2), ("__rt_wsub", 2), ("slicen", 4), ("toint", 1), ("addv", 2), ("__rt_sub", 2), ("__rt_mul", 2), ("__rt_div", 2), ("__rt_mod", 2), ("cmpv", 2), ("eqv", 2), ("mkint", 1), ("alloc", 1), ("__lume_alloc_a", 1),
      ("count", 1), ("str", 1), ("chr", 1), ("ord", 1), ("at", 2), ("ord_at", 2), ("slice", 3), ("contains", 2), ("starts_with", 2), ("ends_with", 2), ("__lume_bool", 1),
      ("__rt_cond", 0), ("__rt_recget_ic", 3), ("ctfail", 1)].lookup f).getD 6

/-- Whether what is in a register is read from line `i` on, on some way, before something else is put in it. In doubt it is. -/
def live (w : World) (c : Array Line) (i : Nat) (r : String) : Bool := Id.run do
  let low := [("rax", "%al"), ("rdx", "%dl"), ("rcx", "%cl"), ("rdi", "%dil"), ("rsi", "%sil"), ("rbx", "%bl"), ("r8", "%r8b")].lookup r |>.getD "?"
  let kept := ["rbx", "r12", "r13", "r14", "r15"].contains r
  let has (s : String) : Bool := (s.splitOn ("%" ++ r)).length > 1 || s == low
  let mut todo := [i]; let mut done_ : List Nat := []
  while !todo.isEmpty do
    let i :: rest := todo | break
    todo := rest
    if done_.contains i then continue
    done_ := i :: done_
    match c[i]? with
    | none => return true
    | some (.lab _) => todo := (i + 1) :: todo
    | some (.ins op a) =>
      if op == "ret" then if r == "rax" || kept then return true else continue
      if op == "call" then
        if kept then todo := (i + 1) :: todo
        else
          let f := a.headD ""
          if r == "rax" || r == "rcx" then if f == "__rt_un2" || (r == "rax" && f == "__rt_cond") then return true
          if let some k := ["rdi", "rsi", "rdx", "rcx", "r8", "r9"].findIdx? (· == r) then if k < reads w f then return true
        continue
      if op.startsWith "j" then
        let l := a.headD ""
        if !halts.contains l then
          let some j := c.findIdx? (isLab l) | return true
          todo := j :: todo
        if op ≠ "jmp" then todo := (i + 1) :: todo
        continue
      let to := a.getLast?.getD ""
      if ["movq", "leaq", "movabsq"].contains op && a.length == 2 then
        if has a.head! || (has to && to != "%" ++ r) then return true
        if to == "%" ++ r then continue
      else if op.startsWith "set" && r == "rax" then continue
      else if (op == "xorq" || op == "popq") && a.length ≥ 1 && a.all (· == "%" ++ r) then continue
      else if op == "mulq" && r == "rdx" && !a.any has then continue
      else if a.any has || (op == "mulq" && r == "rax") then return true
      todo := (i + 1) :: todo
  return false

/-- The same of a place of the frame. -/
def liveSlot (c : Array Line) (i : Nat) (k : Int) : Bool := Id.run do
  let here := s!"{k}(%rbp)"
  let mut todo := [i]; let mut done_ : List Nat := []
  while !todo.isEmpty do
    let i :: rest := todo | break
    todo := rest
    if done_.contains i then continue
    done_ := i :: done_
    match c[i]? with
    | none => return true
    | some (.lab _) => todo := (i + 1) :: todo
    | some (.ins op a) =>
      if op == "ret" then continue
      if op.startsWith "j" then
        let l := a.headD ""
        if !halts.contains l then
          let some j := c.findIdx? (isLab l) | return true
          todo := j :: todo
        if op ≠ "jmp" then todo := (i + 1) :: todo
        continue
      if op == "movq" && a.length == 2 && a.getLast? == some here && a.head? != some here then continue
      if a.contains here then return true
      todo := (i + 1) :: todo
  return false

/-- A jump back to a line that was come to before, there with the parameters `n_..` in some places: it is a new call of the function, with what is in these
    places now. For that, every place that is read from there on has to hold now what it held then, with the new values for the old ones, and to be as well known. -/
def back (w : World) (f : Fun) (c : Array Line) (j : Nat) (e p : Path) : Except String (Path × Sum) := do
  if e.world != "w0" || !e.hyps.isEmpty || !e.objs.isEmpty || !e.tags.isEmpty then throw "a loop that begins with something known"
  if p.stack != e.stack then throw "a loop that leaves something on the stack"
  let places (q : Path) : List (String × Sum) := q.regs ++ q.slots.map fun (k, x) => (s!"{k}", x)
  let now := places p
  let mut vals : List (String × Sum) := []
  let mut out := p
  let (need, rest) := (places e).partition fun (l, _) => l.startsWith "-" || live w c j l
  for ((l, x), must) in need.map (·, true) ++ rest.map (·, false) do
    let i? := (plain e x).bind nameOf |>.bind fun a => f.params.find? (s!"n_{·}" == a)
    match now.lookup l, i? with
    | none, _ => if must then throw s!"a loop that loses {l}"
    | some y, none => if y != x && must then throw s!"a loop that changes {l}"
    | some y, some n =>
      match plain p y with
      | none => if must then throw s!"a loop with a word in {l} that is not known"
      | some v =>
        let same := match odd? e x with | none => true | some o => odd? p y == some o
        if must && !same then throw s!"a loop with another kind of word in {l}"
        match vals.lookup n with
        | none => if same then vals := (n, v) :: vals
        | some u => if u != v && must then throw s!"a loop with two values for {n}"
  let mut xs := []
  for n in f.params do
    let some v := vals.lookup n | throw s!"a loop that loses {n}"
    xs := xs ++ [v.text]
  let state := (w.cx.effects.lookup (base f.name)).isSome
  xs := together w f.name xs
  let l := " ".intercalate (if state then xs ++ [p.world] else if xs.isEmpty then ["0"] else xs)
  return (if state then inState out s!"(W_{base f.name} {l})" else out, .name s!"(F_{base f.name} {l})")

/-- One step from line `i`: where it goes on, and what it gives when it ends in a `ret` or in a new turn of the function. -/
partial def step (w : World) (f : Fun) (c : Array Line) (seen : List (Nat × Path)) (i : Nat) (p : Path) : R (List (Nat × Path) × List (Path × Sum)) := do
  let some l := c[i]? | throw "the code ends without ret"
  let whole (p : Path) (r : Sum) : R (Path × Sum) := match nameOf r with
    | some a => if a.startsWith "&" then constant w p (a.drop 1) else pure (p, r)
    | none => pure (p, r)
  let to (l : String) (p : Path) : R (List (Nat × Path) × List (Path × Sum)) := do
    if l == "__rt_no_match" then return ([], [(p, .name "no match")])
    if halts.contains l then return ([], [])
    let some j := c.findIdx? (isLab l) | throw s!"no label {l}"
    if j ≤ i then
      let some e := seen.lookup j | throw "a jump back to a line that was not come to before"
      -- an object made on the way is given as the value it stands for
      let mut p := p
      for (l, x) in p.regs do
        if !live w c j l then continue
        let (q, y) ← whole p x
        p := { q with regs := q.regs.map fun (m, z) => if m == l then (m, y) else (m, z) }
        if ((nameOf y).bind p.objs.lookup).isSome then let (q, _) ← den w p y; p := q
      for (_, x) in p.slots do
        if ((nameOf x).bind p.objs.lookup).isSome then let (q, _) ← den w p x; p := q
      return ([], [← back w f c j e p])
    return ([(j, p)], [])
  if let some j := tryAt c i then
    -- a place of the frame that has something in it now is not written to any more
    for k in [j:c.size] do
      if let some (.ins o a) := c[k]? then
        if !["cmpq", "testq", "pushq", "jmp", "call"].contains o then if let some d := a.getLast? then if let some n := slot? d then if (p.slots.lookup n).isSome then throw "a `try` with a place that is changed after"
    if p.stack.length > 0 then throw "a `try` with things on the stack"
    let l := s!"{p.world}"
    let q := inState (callSaved p) s!"(W___lume_try_begin {l})"
    let (q, r) ← word w q (.name s!"(F___lume_try_begin {l})") unknown
    return ([(j, setReg q "rax" r)], [])
  if let some (g, r, j) := fastField c i then
    let (p, x) ← field w p (← read p r) g
    return ([(j, setReg (callSaved p) "rax" x)], [])
  -- what the second version is given, and what has to be known for it to be this function
  let given (l : List (Nat × String)) : Option (List T) := do
    let out ← (f.params.zip (List.range f.params.length)).mapM fun (y, k) => match l.lookup k with
      | none => some [s!"n_{y}"]
      | some "@one" => some [s!"(F_part_Cons_0 n_{y})"]
      | some s => (partsOf w s).map (·.map fun g => match con? s with | some (c, _) => s!"(F_part_{c}_{g} n_{y})" | none => s!"(F_fld_{g} n_{y})")
    return out.flatten
  let isShape (p : Path) (l : List (Nat × String)) : Bool := !l.isEmpty && l.all fun (k, s) =>
    let x := s!"n_{f.params.getD k "?"}"
    if s == "@one" then p.hyps.contains s!"((F_tag {x}) = {(Sum.ofInt 1).text})" && p.hyps.contains s!"((F_tag (F_part_Cons_1 {x})) = {(Sum.ofInt 0).text})" else
    match con? s with
    | some (c, _) => match tagOf w c with | .ok k => p.hyps.contains s!"((F_tag {x}) = {(Sum.ofInt k).text})" | .error _ => false
    | none => p.hyps.contains s!"((F_shape {x}) = {(Sum.ofInt (hash s).toNat).text})"
  let plainStep (p : Path) : R (List (Nat × Path) × List (Path × Sum)) := do
    let .ins op a := l | throw "a label"
    if op == "call" && a == ["__rt_recget_ic"] then throw "a field read in another way"
    -- two words compared, one odd and one even, and no `eqv` asked after that: the compiler takes the values to be different, and so does this file
    let asks := match c[i + 2]? with | some (.ins "testb" ["$1", _]) => true | _ => false
    let apart (q : Path) : R Path := do
      let [s, d] := a | return q
      if op != "cmpq" || asks || q.cmp != some (.ofInt 1, .ofInt 0) then return q
      let (.ok x, .ok y) := (read q d, read q s) | return q
      if odd? q x == odd? q y || (odd? q x).isNone || (odd? q y).isNone then return q
      let (some u, some v) := (plain q x, plain q y) | return q
      -- said as the other way says it, where both words are small numbers: so the two ways can go on as one
      let h := s!"({u.text} ≠ {v.text})"
      return { q with hyps := if q.hyps.contains h then q.hyps else q.hyps ++ [h] }
    let still := op.startsWith "j" || op.startsWith "set" || ["movq", "movabsq", "leaq", "movzbq", "pushq", "popq", "ret"].contains op
    match ← instr w op a (if still then p else { p with zero := none }) with
    | .go p => return ([(i + 1, ← apart p)], [])
    | .jump l p => to l p
    | .cases p q => return ([(i + 1, p), (i + 1, q)], [])
    | .three p q r => return ([(i + 1, p), (i + 1, q), (i + 1, r)], [])
    -- the same instruction again, with one thing more known
    | .again p q =>
      let (g, r) ← step w f c seen i p; let (h, t) ← step w f c seen i q
      return (g ++ h, r ++ t)
    | .fork l y m =>
      let z := match op with | "je" | "jz" => some true | "jne" | "jnz" => some false | _ => none
      let (g, r) ← to l { y with zero := z }
      return (g ++ [(i + 1, { m with zero := z.map (!·) })], r)
    | .ret p => let (p, r) ← whole p (← read p "%rax"); let (p, v) ← den w p r; return ([], [(p, v)])
    -- a stop because no arm of a `match` fits: in `judge` it is proven that the source gives no value there either
    | .stop => return ([], if a.contains "__rt_no_match" then [(p, .name "no match")] else [])
  match l with
  | .lab _ => return ([(i + 1, p)], [])
  | .ins "subq" [n, "%rsp"] =>
    -- room for the things of a call; what is taken in the opening is the frame
    if i ≥ opening c then
      let some n := lit? n | throw "subq of the stack"
      return ([(i + 1, { p with stack := List.replicate (n / 8).toNat (.name "nothing") ++ p.stack })], [])
    return ([(i + 1, p)], [])
  | .ins "addq" [n, "%rsp"] =>
    let some n := lit? n | throw "addq of the stack"
    if (n / 8).toNat > p.stack.length then throw "more taken from the stack than put there"
    return ([(i + 1, { p with stack := p.stack.drop (n / 8).toNat })], [])
  | .ins "jmp" [l] =>
    if l != "__rsr_" ++ f.name then return ← plainStep p
    -- on to the second version, with the parts of a parameter in place of it. That version is judged on its own: here, that it is given the right things
    let some put := w.apart.lookup f.name | throw s!"the jump {l}"
    let some should := given put | throw s!"the jump {l}"
    if should.length > 6 then throw s!"the jump {l} with things on the stack"
    if !isShape p put then throw s!"the jump {l} with a value that may be another"
    if p.world != "w0" then throw s!"the jump {l} after an effect"
    let mut p := p
    for (r, y) in ["%rdi", "%rsi", "%rdx", "%rcx", "%r8", "%r9"].zip should do
      let (q, v) ← den w p (← read p r)
      p := q
      if v.text != y then throw s!"the jump {l} is given {v.text} for {y}"
    let .ret _ ← instr w "ret" [] p | throw "ret"
    return ([], [])
  | .ins "call" [l] =>
    if l != "__rsr_" ++ f.name || p.world != "w0" then return ← plainStep p
    -- the same with things on the stack: a call, and what it gives is what this function has to give
    let .ok (some (q, n)) := (do
        let some put := w.apart.lookup f.name | throw ""
        let some should := given put | throw ""
        let mut p := p
        for i in [0:should.length] do
          let x ← if i < 6 then read p (["%rdi", "%rsi", "%rdx", "%rcx", "%r8", "%r9"].getD i "") else match p.stack[i - 6]? with | some x => pure x | none => throw ""
          let (q, v) ← den w p x
          p := q
          if v.text != should.getD i "" then throw ""
        return if isShape p put then some (p, should.length) else none : Except String (Option (Path × Nat))) | plainStep p
    let _ := n
    return ([(i + 1, setReg (callSaved q) "rax" (.name "itself"))], [])
  | .ins "ret" [] =>
    if (readReg p "rax").toOption.bind nameOf == some "itself" then
      if p.world != "w0" then throw "an effect after the second version"
      let .ret _ ← instr w "ret" [] p | throw "ret"
      return ([], [])
    plainStep p
  | _ => plainStep p

/-- `(a = k)` and `(a ≠ k)`, or `(a = k)` and `(a = l)`: the two are never true together. -/
def cut (t : T) : Option (T × Bool × Int) :=
  if (t.splitOn " ∨ ").length > 1 || (t.splitOn " ∧ ").length > 1 then none else
  let num (k : T) : Option Int := match k.toInt? with | some n => some n | none => (literal? k).orElse fun _ => literal? ((k.drop 1).dropRight 1)
  match (t.dropRight 1).splitOn " = " with
  | [a, k] => (num k).map (a, true, ·)
  | _ => match (t.dropRight 1).splitOn " ≠ " with
    | [a, k] => (num k).map (a, false, ·)
    | _ => none
def clash (h g : T × Bool × Int) : Bool := h.1 == g.1 && ((h.2.1 && g.2.1 && h.2.2 ≠ g.2.2) || (h.2.1 != g.2.1 && h.2.2 = g.2.2))
def against (hs gs : List T) : Bool := let g := gs.filterMap cut; (hs.filterMap cut).any fun h => g.any (clash h)

def known? (p : Path) : List T := p.hyps ++ p.rep

/-- Two runs at the same line, that know the same of the values and hold the same values, are one: what each knows of how they are written is forgotten.
    A claim that one of them has still to prove is kept, with what that one knew. -/
def join (w : World) (c : Array Line) (i : Nat) (p q : Path) : R (Option Path) := do
  let same (l m : List T) := l.all m.contains && m.all l.contains
  if p.world != q.world || !same p.hyps q.hyps || p.stack.length ≠ q.stack.length || p.objs.length ≠ q.objs.length || p.cmpTag != q.cmpTag || (p.exact_.isSome && q.exact_.isSome && p.exact_ != q.exact_) then return none
  let mut out : Path := { p with
    vars := (p.vars ++ q.vars).eraseDups, ghost := (p.ghost ++ q.ghost).eraseDups, tys := (p.tys ++ q.tys).eraseDups, signs := (p.signs ++ q.signs).eraseDups, defs := (p.defs ++ q.defs).eraseDups
    tags := p.tags.filter q.tags.contains, par := p.par.filter q.par.contains, bound := p.bound.filter q.bound.contains, sums := p.sums.filter q.sums.contains, rep := p.rep.filter q.rep.contains
    shut := (p.shut ++ q.shut).eraseDups, need := []
    owed := (p.owed ++ q.owed ++ p.need.map (known? p, ·) ++ q.need.map (known? q, ·)).eraseDups }
  -- the flags
  let (zp, zq) := (zeroOf p, zeroOf q)
  if p.cmp == q.cmp && p.bit == q.bit && p.exact_ == q.exact_ then out := { out with zero := if zp == zq then zp else none }
  else if zp == zq && zp.isSome then out := { out with cmp := some (.ofInt (if zp == some true then 0 else 1), .ofInt 0), bit := none, exact_ := none, zero := zp }
  else out := { out with cmp := none, bit := none, exact_ := none, zero := none }
  if (p.cmp.isSome && p.exact_.isNone && q.cmp.isSome && q.exact_.isNone) && out.cmp.isNone then return none
  let mut made : List ((Sum × Sum) × Sum) := []
  let one (out : Path) (made : List ((Sum × Sum) × Sum)) (x' y' : Sum) : R (Option (Path × List ((Sum × Sum) × Sum) × Sum)) := do
    let x := x'; let y := y'
    if x == y then
      -- the same word, but each knows in its own words that the number fits: what both know is kept
      let some v := if x.k % 2 ≠ 0 && x.ts.length > 0 then x.shift? 2 else none | return some (out, made, x)
      let knows (a : Path) : Bool := [fits x, fits v, smallT v.text].any (known? a).contains
      if out.rep.contains (fits v) || out.rep.contains (fits x) || out.rep.contains (smallT v.text) || !(knows p && knows q) then return some (out, made, x)
      return some ({ out with rep := out.rep ++ [fits v], owed := out.owed ++ [(known? p ++ p.need, fits v), (known? q ++ q.need, fits v)].filter fun (h, g) => !h.contains g }, made, x)
    if let some z := made.lookup (x, y) then return some (out, made, z)
    let some u := plain p x | return none
    let some v := plain q y | return none
    if u != v then
      -- on one of the two the sum was made as of numbers: that is what `F_plus` is, of two numbers
      let plus? (v : Sum) : Option T := (nameOf v).bind fun t => if ofOp.any fun (_, n) => t.startsWith s!"(F_{n} " then (callsIn t).getLast?.bind fun (f, xs) => opFact f xs else none
      for (a, s, v) in [(p, u, v), (q, v, u)] do
        if let some is := plus? v then
          let same := s!"({s.text} = {v.text})"
          -- a claim, so nothing is taken on trust here but what `F_plus` is
          let (o, z) ← word w { out with owed := (known? a ++ [is], same) :: out.owed } v unknown
          return some (o, ((x', y'), z) :: made, z)
      return none
    -- a word seen as `2n+1` on one of the two
    let was (a : Path) (x : Sum) (b : Path) : Bool := match nameOf x with | some n => a.vars.contains n && b.vars.contains n && b.par.lookup n == some true && a.ghost.contains (x, u) | none => false
    -- that the number fits is known on both, each in its own words
    let fit (o : Path) : Path := if tyOf o u != intT || u.lit?.isSome || o.rep.contains (fits u) then o else
      { o with rep := o.rep ++ [fits u], owed := o.owed ++ [(known? p ++ p.need, fits u), (known? q ++ q.need, fits u)].filter fun (h, g) => !h.contains g }
    if was p x q then return some (fit out, ((x, y), x) :: made, x)
    if was q y p then return some (fit out, ((x, y), y) :: made, y)
    let t := match nameOf u with | some a => (out.tys.lookup a).getD unknown | none => if u.ts.isEmpty && u.k ≥ half then .mk "str" [] else intT
    let owe := if t == intT && u.lit?.isNone then [(known? p ++ p.need, fits u), (known? q ++ q.need, fits u)] else if t == .mk "bool" [] then
      let b := s!"({u.text} = 0 ∨ {u.text} = 1)"; [(known? p ++ p.need, b), (known? q ++ q.need, b)] else []
    -- a text or an object is never written as a small number
    if known t && !isInt t then
      if ((nameOf x).bind p.par.lookup) != some false || ((nameOf y).bind q.par.lookup) != some false then return none
    let (o, z) ← word w { out with owed := out.owed ++ owe.filter fun (h, g) => !h.contains g } u t
    return some (o, ((x, y), z) :: made, z)
  let mut regs := []
  for (r, x) in p.regs do
    if let some y := q.regs.lookup r then
      match ← one out made x y with
      | some (o, m, z) => out := o; made := m; regs := regs ++ [(r, z)]
      -- a register with two values that are not the same is as good as empty when no one reads it from here on
      | none => if live w c i r then return none
  let mut slots := []
  for (r, x) in p.slots do
    if let some y := q.slots.lookup r then
      match ← one out made x y with
      | some (o, m, z) => out := o; made := m; slots := slots ++ [(r, z)]
      | none => if (plain p x).isSome || (plain q y).isSome || liveSlot c i r then return none
  let mut stack := []
  for (x, y) in p.stack.zip q.stack do
    let some (o, m, z) ← one out made x y | return none
    out := o; made := m; stack := stack ++ [z]
  let mut objs := []
  for (n, t, fs) in p.objs do
    let some (t', gs) := q.objs.lookup n | return none
    if t ≠ t' || fs.length ≠ gs.length then return none
    let mut hs := []
    for (k, x) in fs do
      let some y := gs.lookup k | return none
      let some (o, m, z) ← one out made x y | return none
      out := o; made := m; hs := hs ++ [(k, z)]
    objs := objs ++ [(n, t, hs)]
  return some { out with regs, slots, stack, objs }

/-- Every path through the function; runs that come to the same line with the same values go on as one. -/
def follow (w : World) (f : Fun) (c : Array Line) (p : Path) : R (List (Path × Sum)) := do
  -- the lines that are jumped back to
  let heads : List Nat := (List.range c.size).filterMap fun i => match c[i]? with
    | some (Line.ins op a) => if op.startsWith "j" then (c.findIdx? (isLab (a.headD ""))).bind fun j => if j ≤ i then some j else none else none
    | _ => none
  let mut seen : List (Nat × Path) := []
  let mut todo : List (Nat × Path) := [(0, p)]; let mut out := []; let mut n := 0
  while !todo.isEmpty do
    -- the one that is behind goes first
    let i := todo.foldl (fun m (i, _) => min m i) c.size
    let (here, rest) := todo.partition (·.1 == i)
    let mut ps : List Path := []
    if !(match c[i]? with | some (.lab _) => true | _ => false) then ps := here.map (·.2)
    else for (_, q) in here do
      let mut l := []; let mut left := some q
      for p in ps do
        match left with
        | none => l := l ++ [p]
        | some q => match ← join w c i p q with
          | some r => l := l ++ [r]; left := none
          | none => l := l ++ [p]
      ps := l ++ left.toList
    todo := rest
    if heads.contains i then match ps with
      | [p] =>
        -- that a parameter is not a small number here is forgotten: in a later turn it may be one
        let big := p.par.filterMap fun (a, o) => if o then none else (p.ghost.lookup (.name a)).bind fun v => if f.params.any (some s!"n_{·}" == nameOf v) && isInt (tyOf p v) || !known (tyOf p v) then some (a, v) else none
        let gone := big.flatMap fun (a, v) => [s!"({a} % 2 = 0)", s!"(¬ {smallT v.text})"]
        let p := { p with par := p.par.filter fun (a, _) => !big.any (·.1 == a), rep := p.rep.filter (!gone.contains ·) }
        seen := (i, p) :: seen
        ps := [p]
      | _ => throw "a loop that is come to in more than one way"
    if match c[i]? with | some (.lab _) => true | _ => false then
      ps := ps.map fun p => Id.run do
        -- here an operation has ended: its word is written with the name of the value
        let mut p := p
        for x in ((p.regs.map (·.2)) ++ p.slots.map (·.2) ++ p.stack).eraseDups do
          if x.k % 2 ≠ 0 && x.ts.length > 0 then if let some v := x.shift? 2 then
            let (q, d) := shorter p v
            if d != v then
              let y := (d.scale 2).add (.ofInt 1)
              let f (z : Sum) := if z == x then y else z
              -- that the word fits is known of the value by its name too: the two are the same number
              let fit? := p.rep.contains (fits x) || p.hyps.contains (fits x) || p.sums.any fun (e, l, h) => e == x && -half ≤ l && h < half
              p := { q with regs := q.regs.map fun (k, z) => (k, f z), slots := q.slots.map fun (k, z) => (k, f z), stack := q.stack.map f,
                            rep := if fit? && !q.rep.contains (fits y) then q.rep ++ [fits y] else q.rep }
        return p
    for p in ps do
      n := n + 1
      if n > 40 * c.size + 80000 then throw "more ways through the code than are followed"
      let (more, done_) ← fun k => match step w f c seen i p k with
        | .error e => .error s!"{e} ({match c[i]? with | some (.ins o a) => s!"{o} {", ".intercalate a}" | _ => ""}, line {i})"
        | r => r
      -- a way whose own facts are against each other is no way
      let no (q : Path) : Bool := (q.hyps.length ≠ p.hyps.length || q.rep.length ≠ p.rep.length) && against (q.hyps.drop p.hyps.length ++ (q.rep.filter fun h => !p.rep.contains h)) (known? q)
      let (none_, more) := more.partition fun (_, q) => no q
      -- what was claimed on the way to it has to be proven all the same, from what was known before
      if !none_.isEmpty && !(p.need.isEmpty && p.owed.isEmpty) then out := (p, .name "no way") :: out
      out := done_ ++ out
      if more.any fun (_, q) => q.rep.length > p.rep.length && (q.rep.getLast?.getD "").length > 60000 then throw "a value too long to write"
      todo := more ++ todo
    if out.length > 3000 || todo.length > 3000 then throw "more than 3000 paths"
  return out.reverse

/-- The quotients in a text, as `callsIn` gives the calls. -/
def quotsIn (t : T) : List (T × List T) := (callsIn (t.replace "(tdiv " "(F_tdiv ")).filterMap fun (f, xs) => if f == "F_tdiv" then some ("tdiv", xs.map (·.replace "(F_tdiv " "(tdiv ")) else none

/-- `given` implies `goal`, for all the numbers and functions that are named. -/
def prove (i : Nat) (all given : List T) (goal : T) (vars : List String) (by_ := "asm_auto") (beats := 400000) : CommandElabM (Except String Unit) := do
  let text := " ".intercalate all
  let qualified (t : T) := t.replace "(tdiv " "(LumeAsm.tdiv "
  let used := ((callsIn text).map fun (n, l) => (if n.startsWith "W_" then n else n.drop 2, l.length)).eraseDups
  LumeAsm.prove i used (namesIn vars text) (qualified (String.join (given.map (· ++ " → ")) ++ goal)) by_ beats

def judge (w : World) (f₀ : Fun) (c : Array Line) (seconds : Nat) (second := false) : CommandElabM (Except String Nat) := do
  -- the second version has the parts of a parameter in place of it
  let parts : List (String × String × List (String × Ty)) := if !second then [] else ((w.apart.lookup f₀.name).getD []).filterMap fun (k, l) => do
    let fs ← partsOf w l
    let t := f₀.types.getD k unknown
    return (f₀.params.getD k "?", l, (List.range fs.length).zip fs |>.map fun (i, g) => (g, if l == "@one" then partTy w "Cons" 0 t else match con? l with | some (c, _) => partTy w c i t | none => fieldTy w g t))
  let f := if parts.isEmpty then f₀ else
      let l := (f₀.params.zip f₀.types).flatMap fun (q, t) => match parts.lookup q with | some (_, fs) => fs.map fun (g, u) => (s!"{q}__{g}", u) | none => [(q, t)]
      { f₀ with name := "__rsr_" ++ f₀.name, params := l.map (·.1), types := l.map (·.2) }
  let start ← IO.monoMsNow
  let late : CommandElabM Bool := return (← IO.monoMsNow) - start > 1000 * seconds
  let regs := ["rdi", "rsi", "rdx", "rcx", "r8", "r9"]
  let kept := ["rbx", "r12", "r13", "r14", "r15"]
  let first : Path := { regs := kept.map fun r => (r, .name s!"old_{r}"), vars := "w0" :: kept.map (s!"old_{·}"),
                        rep := kept.map fun r => fitsT s!"old_{r}", bound := kept.map fun r => (s!"old_{r}", -half, half - 1) }
  let r := (do
    let ps := (f₀.params.zip f₀.types).map fun (p, t) => match parts.lookup p with
      | some (l, fs) =>
        let vs := fs.map fun (g, u) => (g, valueOf w.cx u s!"n_{p}__{g}")
        (p, if l == "@one" then .con "Cons" (vs.map (·.2) ++ [.con "Nil" [] t]) t else match con? l with | some (c, _) => .con c (vs.map (·.2)) t | none => .recd vs t)
      | none => (p, valueOf w.cx t s!"n_{p}")
    -- a function that is read, that does not call itself and that this code never calls, had its body put in the place of the call
    let calls := c.toList.flatMap fun l => match l with | .ins "call" [g] => base g :: (if g.startsWith "__tr_" then [((g.drop 5).splitOn "_a").headD ""] else []) | _ => []
    let cx := { w.cx with onCon := false, short := true, plain := w.fns.filter fun g => !calls.contains g.name && g.name ≠ f₀.name && !(callsOf g.body).contains g.name }
    let ways ← match eval cx 4 ps f.body with
      | .error "too many ways through the source" => eval { cx with merged := true } 4 ps f.body
      | r => r
    let mut p := first
    for ((q, t), k) in ((f.params.zip f.types).zip (List.range f.params.length)).drop 6 do
      let (p', x) ← word w { p with vars := p.vars ++ [s!"n_{q}"] } (.name s!"n_{q}") t
      p := { p' with slots := (((16 + 8 * (k - 6) : Nat) : Int), x) :: p'.slots }
    for ((q, t), r) in (f.params.zip f.types).zip regs do
      let (p', x) ← word w { p with vars := p.vars ++ [s!"n_{q}"] } (.name s!"n_{q}") t
      p := setReg p' r x
    framed c f.params.length halts
    let paths ← follow w f c p
    return (ways.map fun (h, v) => (h, (codeOf v, (worldOf h).getD "w0")), paths) : R _).run' 0
  match r with
  | .error e => return .error s!"not read: {e}"
  | .ok (ways, paths) =>
    -- a function that only stops, in the source and in the code: what is claimed on the way is still to be proven
    if !ways.isEmpty && paths.all fun (_, v) => v.text == "no way" || v.text == "no match" then
      if !paths.isEmpty then return .error "not read: no path gives an answer"
      if !second && (w.apart.lookup f.name).isSome then return .ok 0
      return .error "not read: no path gives an answer"
    -- the names of long values, from the source and from the code: one name, one value
    let isDef (h : T) : Bool := (h.startsWith "(d" || h.startsWith "(u") && match h.splitOn " = " with
      | d :: rest => d.drop 2 == s!"{hash ((" = ".intercalate rest).dropRight 1)}"
      | [] => false
    let fromSource := (ways.flatMap (·.1)).filter isDef |>.eraseDups.map fun h => (((h.drop 1).splitOn " = ").headD "", h)
    let names : List (T × T) := (fromSource ++ paths.flatMap fun (q : Path × Sum) => q.1.defs.map fun (x : T × T) => (x.1, s!"({x.1} = {x.2})")).eraseDups
    if names.any fun (d, h) => names.any fun (e, g) => d == e && h != g then return .error "not read: two long values with one name"
    let ways := ways.map fun (h, x) => (h.filter fun k => !isDef k && !k.startsWith "#w", x)
    -- the definitions of the names in some texts, and of the names in these
    let defsOf (l : List T) : List T := Id.run do
      let mut have_ : List (T × T) := []; let mut todo := l
      for _ in [0:12] do
        let text := " ".intercalate todo
        let new := names.filter fun (d, h) => !have_.contains (d, h) && (text.splitOn d).length > 1
        if new.isEmpty then break
        have_ := have_ ++ new; todo := new.map (·.2)
      return have_.map (·.2)
    let mut i := 0; let mut claimed : List (List T × T) := []
    for (p, v) in paths do
      let p := { p with vars := (p.vars ++ names.map (·.1)).eraseDups }
      let all := ways
      let ways := if v.text == "no way" then [] else (ways.filter fun (h, _) => !against p.hyps h).map fun (h, x) => (h, Sum.name x.1, x.2)
      if all.isEmpty && v.text ≠ "no way" && v.text ≠ "no match" then return .error s!"path {i} of {paths.length} gives an answer where the source gives none"
      if ways.isEmpty && v.text ≠ "no way" && v.text ≠ "no match" then return .error s!"path {i} of {paths.length}: no way through the source is like it: {p.hyps} against {all.map (·.1)}"
      let sc := (ways.flatMap fun (h, x, u) => (x.text :: u :: h).flatMap callsIn).eraseDups
      let hyps := (known? p).eraseDups
      let mc := ((v.text :: p.world :: hyps).flatMap callsIn).eraseDups
      -- what has to hold on the way, and for each way through the source the same value
      for (given, g) in p.owed ++ p.need.map (hyps, ·) do
        if claimed.contains (given, g) then continue
        if ← late then return .error s!"not read: longer than {seconds} seconds"
        claimed := (given, g) :: claimed
        -- first with what speaks of the same names, and not of words that went round
        let ns := namesIn p.vars g
        let close := given.filter fun h => (h.splitOn "∨ ((9223372036854775808 ≤").length < 2 && (namesIn p.vars h).all ns.contains
        if let .ok _ ← prove i (close ++ [g]) close g p.vars "asm_auto" 100000 then continue
        let ds := defsOf (g :: close)
        if !ds.isEmpty then if let .ok _ ← prove i (close ++ ds ++ [g]) (close ++ ds) g p.vars "asm_auto" 200000 then continue
        let given := given ++ defsOf (g :: given)
        if let .ok _ ← prove i (given ++ [g]) given g p.vars then continue
        if let .error e ← prove i (close ++ [g]) close g p.vars "asm_auto" 4000000 then return .error s!"path {i} of {paths.length}, a claim on the way not proven: {g} :: {e}"
      -- the same value, and the world outside left in the same state
      for (h, g) in ways.flatMap fun (h, x, u) => if v.text == "no match" then [(h, "False")] else (h, s!"({x.text} = {v.text})") :: if u == "w0" && p.world == "w0" then [] else [(h, s!"({u} = {p.world})")] do
        if g == s!"({v.text} = {v.text})" || g == s!"({p.world} = {p.world})" then
          -- the same value, written the same way
          if let .error e ← prove i (h ++ [g]) [] g p.vars then return .error s!"path {i} of {paths.length} not proven: {g} :: {e}"
          continue
        if ← late then return .error s!"not read: longer than {seconds} seconds"
        let h := h.filter (!hyps.contains ·)
        -- of two numbers, `F_plus` is the sum
        let plus := ((g :: h ++ hyps).flatMap callsIn).eraseDups.filterMap fun (f, xs) => opFact f xs
        -- first with what is known of the values only; then with how they are written; then with all
        let quick := "(intros; omega)"
        let first := p.hyps ++ h ++ plus
        if let .ok _ ← prove i (first ++ [g]) first g p.vars quick 100000 then continue
        let hyps := hyps ++ plus
        let some_ := hyps.filter fun h => (h.splitOn "old_").length < 2 && (h.splitOn "∨ ((9223372036854775808 ≤").length < 2
        if let .ok _ ← prove i (some_ ++ h ++ [g]) (some_ ++ h) g p.vars quick 100000 then continue
        let ds := defsOf (g :: first)
        if !ds.isEmpty then if let .ok _ ← prove i (first ++ ds ++ [g]) (first ++ ds) g p.vars quick 200000 then continue
        let hyps := hyps ++ defsOf (g :: h ++ hyps)
        if let .ok _ ← prove i (hyps ++ h ++ [g]) (hyps ++ h) g p.vars then continue
        -- the same function of the same things gives the same
        -- also a quotient by a number that is not written
        let over (l : List T) := (l.flatMap quotsIn).eraseDups.filter fun (_, xs) => (literal? (xs.getD 1 "")).isNone && (literal? (((xs.getD 1 "").drop 1).dropRight 1)).isNone
        let sc := sc ++ over (g :: h); let mc := mc ++ over (v.text :: hyps)
        let facts := sc.flatMap fun (f, xs) => mc.filterMap fun (g, ys) =>
          if f == g && xs ≠ ys && xs.length == ys.length then some s!"({" ∨ ".intercalate ((xs.zip ys).map fun (x, y) => s!"{x} ≠ {y}")} ∨ ({f} {" ".intercalate xs}) = ({g} {" ".intercalate ys}))" else none
        if let .error e ← prove i (hyps ++ h ++ facts ++ [g]) (hyps ++ h ++ facts) g p.vars then return .error s!"path {i} of {paths.length} not proven: {g} :: {e}"
      i := i + 1
    return .ok (max paths.length 1)

elab "#lume_data" : command => do
  let some s ← liftIO (IO.getEnv "LUME_SRC") | logInfo "LUME_SRC and LUME_ASM name the source and the code"; return
  let some a ← liftIO (IO.getEnv "LUME_ASM") | logInfo "LUME_SRC and LUME_ASM name the source and the code"; return
  let only := ((← liftIO (IO.getEnv "LUME_ONLY")).getD "").splitOn "," |>.filter (· ≠ "")
  let seconds := ((← liftIO (IO.getEnv "LUME_SECONDS")).bind String.toNat?).getD 120
  let show_ ← liftIO (IO.getEnv "LUME_SHOW")
  let full := (← liftIO (IO.getEnv "LUME_FULL")).isSome
  let src ← liftIO (IO.FS.readFile s)
  let asm ← liftIO (IO.FS.readFile a)
  let ls := tokens src
  let fs := LumeAsm.funs src (ls := ls)
  let cs := code asm
  let types := decls src ls
  let read := fs.toList.filterMap fun (_, r) => match r with | .ok f => some f | .error _ => none
  let types := types ++ loose types read
  let read₀ := read
  let every := (← liftIO (IO.getEnv "LUME_NUMBERS")).isNone
  let made := constants src ls
  let read := inferred { types, fns := read₀, plain := [], every } read₀
  let fns := pure_ types read
  let data := dataOf asm fun l => l.startsWith ".Ls_" || l.startsWith "__r_" || l.startsWith "__cr_" || l.startsWith "__cl_"
  let w : World := { cx := { types, fns, plain := [], effects := effectsOf types src read fns ls, every, made }, fns := read,
                     apart := apartOf cs read data
                     data }
  -- the same world, where a value with no type written is read as a number in a sum and in a comparison of size: for what is not proven of every value
  let readN := inferred { types, fns := read₀, plain := [] } read₀
  let fnsN := pure_ types readN
  let wN : World := { w with cx := { types, fns := fnsN, plain := [], effects := effectsOf types src readN fnsN ls, made }, fns := readN }
  let mut numbers := 0
  let mut ok := 0; let mut paths := 0; let mut left := #[]; let mut bad := #[]
  for (n, r) in fs do
    if !only.isEmpty && !only.contains n then continue
    match r with
    | .error e => left := left.push s!"{n}: {e}"
    | .ok f =>
      let f := (read.find? (·.name == n)).getD f
      match cs.lookup n with
      | none => left := left.push s!"{n}: it has no code of its own"
      | some c =>
        let t0 ← IO.monoMsNow
        let both (w : World) : CommandElabM (Except String Nat) := do
          let f := (w.fns.find? (·.name == n)).getD f
          let mut j ← judge w f c seconds
          -- a loop that gives a parameter a word of which less is known: proven for a parameter of every kind, which says more
          if let .error e := j then if (e.splitOn "a loop with another kind of word").length > 1 && (w.apart.lookup n).isNone then
            for k in List.range f.params.length do
              if let .error _ := j then if known (f.types.getD k unknown) then
                if let .ok m ← judge w { f with types := f.types.set k unknown } c seconds then j := .ok m
          let (.ok k, some d) := (j, if (w.apart.lookup n).isSome then cs.lookup ("__rsr_" ++ n) else none) | return j
          match ← judge w f d seconds (second := true) with
            | .ok m => return .ok (k + m)
            | .error e => return if e.startsWith "not read: " then .error s!"not read: the second version: {e.drop 10}" else .error s!"the second version: {e}"
        let mut j ← both w
        let mut only_ := !every   -- asked for numbers from the start: it is said in what is printed
        if every then if let .error e := j then
          let k ← both wN
          if let .ok _ := k then j := k; only_ := true
          else if !e.startsWith "not read" || (e.splitOn "longer than").length > 1 then pure () else j := k
        let t1 ← IO.monoMsNow
        if let some h := show_ then liftIO <| (IO.FS.withFile h .append fun o => o.putStrLn s!"{n}: {match j with | .ok k => s!"proven {k}{if only_ then " for numbers" else ""}" | .error e => e.take 300} ({t1 - t0} ms)")
        match j with
        | .ok k => ok := ok + 1; paths := paths + k; if only_ then numbers := numbers + 1; logInfo m!"proven {n}, {k} paths{if only_ then ", its values with no type being numbers in sums and orders" else ""}"
        | .error e => if e.startsWith "not read" then left := left.push s!"{n}: {e.drop 10}" else bad := bad.push s!"{n}: {e}"
  for b in bad do logError m!"NOT PROVEN {if full then b else b.take 2500}"
  for l in left do logInfo m!"left out {l}"
  logInfo m!"{s}: {ok} functions proven on {paths} paths ({numbers} of them for numbers only), {bad.size} not proven, {left.size} left out"

end LumeData

open LumeData in
#lume_data
