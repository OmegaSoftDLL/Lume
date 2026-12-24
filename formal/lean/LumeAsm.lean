/-
  formal/lean/LumeAsm.lean: the machine code, judged from outside.

      lumec < app.src > app.s
      LUME_SRC=app.src LUME_ASM=app.s lean formal/lean/LumeAsm.lean

  For each function over whole numbers it reads the source and the x86-64 code that `lumec` wrote, follows every path of the code, and has Lean prove
  that where the code gives an answer it is the answer of the source. Nothing of Lume runs. `ltv` does this inside Lume; this shares no line with it.

  What a theorem says: for every 64-bit value of the parameters, small (a word `2n+1`) or on the heap (an even word), and every path, if the function
  returns, the word in %rax stands for the value of the source. What it takes as given, and is not proven here:
    - the meaning of the instructions, in `instr` below, and of the source, in `value` below;
    - that the pieces of the runtime do what they are for: `addv`, `__rt_sub`, `__rt_mul`, `__rt_div`, `__rt_mod`, `cmpv`, `eqv`, `mkint`;
    - for a function that calls itself or another, that the call gives the value of that function (so it says nothing of whether it ends);
    - that the assembler writes the bytes of the text.
  Whether a function stops where the source would trap is not looked at. A function that is not read is named, never passed.
-/
import Lean
open Lean Elab Command

namespace LumeAsm

/-! ## The source -/
inductive E where
  | num (n : Int) | var (s : String) | tru (b : Bool)
  | bin (o : String) (a b : E) | not (a : E) | ite (c a b : E) | let_ (v : String) (a b : E) | call (f : String) (l : List E)
  | str (s : String) | field (e : E) (f : String) | rec_ (l : List (String × E)) | upd (e : E) (l : List (String × E)) | list (l : List E)
  /-- a pattern is a name with what it takes apart, `_`, or a written number or text -/
  | mtch (e : E) (arms : List (String × List String × E))
  deriving Inhabited, Repr

/-- A type, as it is written: a name and what stands in its brackets. Of `fn(..) -> ..` and of a tuple only that they are. -/
inductive Ty where
  | mk (n : String) (l : List Ty)
  deriving Inhabited, Repr, BEq

structure Fun where
  name : String
  params : List String
  types : List Ty := []
  ret : Ty := .mk "int" []
  body : E
  /-- `requires` and `ensures`, as they are written -/
  req : List E := []
  ens : List E := []
  law : Bool := false
  /-- what a parameter is when nothing is given for it -/
  defaults : List (Option E) := []
  deriving Inhabited

/-- Words of a source. A line that begins with a space, with `=` or with `}`, goes on with the one before. -/
partial def words (s : List Char) (w : String) (a : Array String) : Array String :=
  let push := if w.isEmpty then a else a.push w
  match s with
  | [] => push
  | '#' :: r => words (r.dropWhile (· ≠ '\n')) "" push
  | '"' :: '"' :: '"' :: r => long r "\"" push
  | '"' :: r => text r "\"" push
  | '\n' :: ' ' :: r => words r "" push
  | '\n' :: '=' :: r => words ('=' :: r) "" push
  | '\n' :: '}' :: r => words ('}' :: r) "" push
  | '\n' :: r => words r "" (push.push "\n")
  | c :: r =>
    if c.isWhitespace then words r "" push
    else if c.isAlphanum || c == '_' then words r (w.push c) a
    else match c, r with
      | '-', '>' :: r | '=', '=' :: r | '!', '=' :: r | '<', '=' :: r | '>', '=' :: r | '=', '>' :: r =>
        words r "" (push.push (String.mk [c, s.tail.head!]))
      | _, _ => words r "" (push.push c.toString)
where
  /-- a text in quotes is one word -/
  text (s : List Char) (w : String) (a : Array String) : Array String :=
    match s with
    | [] => a
    | '\\' :: c :: r => text r ((w.push '\\').push c) a
    | '"' :: r => words r "" (a.push (w.push '"'))
    | c :: r => text r (w.push c) a
  long (s : List Char) (w : String) (a : Array String) : Array String :=
    match s with
    | [] => a
    | '"' :: '"' :: '"' :: r => words r "" (a.push (w.push '"'))
    | c :: r => long r (w.push c) a

abbrev P := StateT (List String) (Except String)
def peek : P String := return (← get).headD "\n"
def next : P String := do let t ← peek; modify List.tail; return t
def want (s : String) : P Unit := do let t ← next; if t ≠ s then throw s!"expected '{s}', found '{t}'"
def isName (s : String) : Bool := !s.isEmpty && ((s.get 0).isAlpha || s.get 0 == '_') &&
  !["if", "then", "else", "let", "in", "and", "or", "not", "match", "requires", "ensures", "measure", "fn", "true", "false", "mut", "for", "while", "type"].contains s

/-- `int`, `list[int]`, `Pair[a, b]`, `(int, str)`, `fn(int) -> int` -/
partial def type_ : P Ty := do
  let t ← next
  if t == "(" || t == "fn" then
    if t == "fn" then want "("
    let mut l := []
    while (← peek) ≠ ")" do
      l := l ++ [← type_]
      if (← peek) == "," then let _ ← next
    want ")"
    if t == "fn" then
      if (← peek) == "->" then let _ ← next; l := l ++ [← type_]
      return .mk "fn" l
    return .mk "tuple" l
  if t == "own" || t == "mut" then return ← type_
  unless isName t do throw s!"the type '{t}'"
  let mut t := t
  while (← peek) == "." do let _ ← next; t := t ++ "." ++ (← next)
  if (← peek) == "[" then
    let _ ← next
    let mut l := []
    while (← peek) ≠ "]" do
      l := l ++ [← type_]
      if (← peek) == "," then let _ ← next
    want "]"; return .mk t l
  return .mk t []

mutual
partial def fields : P (List (String × E)) := do
  let mut l := []
  while (← peek) ≠ "}" do
    let f ← next
    unless isName f do throw s!"the field '{f}'"
    want ":"; l := l ++ [(f, ← expr)]
    if (← peek) == "," then let _ ← next
  want "}"; return l
/-- The arms of a `match`: `Name(a, b) => e`, `Name => e`, `_ => e`, `3 => e`. A `match` in an arm has to be in parentheses, or be the last one. -/
partial def arms : P (List (String × List String × E)) := do
  let mut l := []
  -- `match x { A => .., B(y) => .. }`: with braces it is plain where it ends, and it may stand in an arm
  let braces := (← peek) == "{"
  if braces then let _ ← next
  while true do
    if braces && (← peek) == "}" then break
    if (← peek) == "|" then let _ ← next
    let st ← get
    let p ← next
    let ok := isName p || p == "_" || p.toNat?.isSome || p.startsWith "\"" || p == "true" || p == "false"
    if !ok then set st; break
    let mut xs := []
    if (← peek) == "(" then
      let _ ← next
      let mut bad := false
      while (← peek) ≠ ")" && !bad do
        let x ← next
        if !(isName x || x == "_") then bad := true
        xs := xs ++ [x]
        if (← peek) == "," then let _ ← next
      if bad then throw "a pattern inside a pattern"
      let _ ← next
    if (← peek) ≠ "=>" then set st; break
    let _ ← next
    if (← peek) == "match" && !braces then throw "a match inside an arm"
    l := l ++ [(p, xs, ← expr)]
    if braces && (← peek) == "," then let _ ← next
  if braces then want "}"
  if l.isEmpty then throw "a match with no arm that is read"
  return l
partial def expr : P E := do
  match ← peek with
  | "if" => let _ ← next; let c ← expr; want "then"; let a ← expr; want "else"; return .ite c a (← expr)
  | "let" =>
    let _ ← next; let v ← next
    unless isName v do throw s!"a let of '{v}'"
    if (← peek) == ":" then let _ ← next; let _ ← type_
    want "="; let a ← expr; want "in"; return .let_ v a (← expr)
  | "match" => let _ ← next; let e ← orE; return .mtch e (← arms)
  | _ => orE
partial def orE : P E := do
  let mut a ← andE
  while (← peek) == "or" do let _ ← next; a := .bin "or" a (← andE)
  return a
partial def andE : P E := do
  let mut a ← notE
  while (← peek) == "and" do let _ ← next; a := .bin "and" a (← notE)
  return a
partial def notE : P E := do
  if (← peek) == "not" then let _ ← next; return .not (← notE)
  let a ← sumE
  let o ← peek
  if ["==", "!=", "<", "<=", ">", ">="].contains o then let _ ← next; return .bin o a (← sumE)
  return a
partial def sumE : P E := do
  let mut a ← mulE
  while ["+", "-"].contains (← peek) do
    let mut o ← next
    -- `+%`: the sum that goes round
    if (← peek) == "%" then let _ ← next; o := o ++ "%"
    a := .bin o a (← mulE)
  return a
partial def mulE : P E := do
  let mut a ← atom
  while ["*", "/", "%"].contains (← peek) do
    let mut o ← next
    if o == "*" && (← peek) == "%" then let _ ← next; o := "*%"
    a := .bin o a (← atom)
  return a
partial def atom : P E := do
  let mut a ← head
  while true do
    if (← peek) == "." then
      let _ ← next; let f ← next
      unless isName f do throw s!"not read: '.{f}'"
      if (← peek) == "(" then throw s!"the method '{f}'"
      a := .field a f
    else break
  if ["["].contains (← peek) then throw "a place in brackets"
  return a
partial def head : P E := do
  let t ← next
  if t == "(" then
    let a ← expr
    if (← peek) == "," then throw "a tuple"
    want ")"; return a
  if t == "-" then return .bin "neg" (.num 0) (← atom)
  if t == "true" then return .tru true
  if t == "false" then return .tru false
  if let some n := t.toNat? then
    if (← peek) == "." then
      let st ← get
      let _ ← next; let f ← next
      -- `1.25` is 125 with a scale of 2
      if f.all (·.isDigit) && !f.isEmpty then return .rec_ [("coefficient", .num ((t ++ f).toNat?.getD 0)), ("precision", .num 0), ("scale", .num f.length)]
      set st; throw "a number with a point"
    return .num n
  if t.startsWith "\"" then return .str t
  if t == "if" || t == "let" || t == "match" then modify (t :: ·); return ← expr
  if t == "[" then
    let mut l := []
    while (← peek) ≠ "]" do
      l := l ++ [← expr]
      if (← peek) == "," then let _ ← next
    want "]"; return .list l
  if t == "{" then
    let st ← get
    let f ← next
    if (← peek) == ":" then set st; return .rec_ (← fields)
    set st
    let e ← expr
    unless ["|", "with"].contains (← peek) do throw s!"not read: '\{{f}'"
    let _ ← next
    return .upd e (← fields)
  unless isName t do throw s!"not read: '{t}'"
  if (← peek) == "(" then
    let _ ← next
    -- `Name(a: x, b: y)` is a record
    if (t.get 0).isUpper then
      let st ← get
      let f ← next
      if isName f && (← peek) == ":" then
        set st
        let mut l := []
        while (← peek) ≠ ")" do
          let f ← next; want ":"; l := l ++ [(f, ← expr)]
          if (← peek) == "," then let _ ← next
        want ")"; return .rec_ l
      set st
    let mut l := []
    while (← peek) ≠ ")" do
      l := l ++ [← expr]
      if (← peek) == "," then let _ ← next
    want ")"; return .call t l
  return .var t
end

/-- `fn name(a: int, ..) -> int  requires ..  ensures ..  = body` -/
def fun_ : P Fun := do
  let law := (← peek) == "law"
  let _ ← next; let n ← next; want "("
  let mut ps := []; let mut ts := []; let mut ds := []
  while (← peek) ≠ ")" do
    let mut p ← next
    if p == "own" || p == "mut" then p ← next
    unless isName p do throw s!"the parameter '{p}'"
    -- with no type written it is `?`
    let t ← if (← peek) == ":" then let _ ← next; type_ else pure (.mk "?" [])
    let d ← if (← peek) == "=" then let _ ← next; some <$> expr else pure none
    ps := ps ++ [p]; ts := ts ++ [t]; ds := ds ++ [d]
    if (← peek) == "," then let _ ← next
  want ")"
  let mut ret : Ty := .mk "?" []
  if (← peek) == "->" then
    let _ ← next
    ret ← type_
  if (← peek) == "/" then
    let _ ← next
    let e ← next
    -- which effects a function says it has is not looked at: what it does is
    if e == "{" then while (← next) ≠ "}" do if (← peek) == "\n" then throw "effects"
  let mut req := []; let mut ens := []
  while ["requires", "ensures", "measure"].contains (← peek) do
    let w ← next; let e ← expr
    if w == "requires" then req := req ++ [e] else if w == "ensures" then ens := ens ++ [e]
  want "="
  let b ← expr
  let t ← peek
  if t ≠ "\n" then throw s!"more after the body: '{t}'"
  return { name := n, params := ps, types := ts, defaults := ds, ret, body := b, req, ens, law }

/-- A `match` in an arm is over where the lines are no longer further in than the arm: it is put in parentheses. -/
def nested (src : String) : String := Id.run do
  if (src.splitOn "=>").length < 2 then return src
  let mut ls := (src.splitOn "\n").toArray
  let code (l : String) : String := Id.run do
    -- without its comment; a `#` in a text is no comment
    let mut out := ""; let mut q := false; let mut esc := false
    for c in l.toList do
      if c == '#' && !q then break
      if c == '"' && !esc then q := !q
      esc := c == '\\' && !esc
      out := out.push c
    return out.trimRight
  let indent (l : String) := (l.toList.takeWhile (· == ' ')).length
  for k in [0:ls.size] do
    let i := ls.size - 1 - k
    let l := code ls[i]!
    let parts := l.splitOn " match "
    if parts.length < 2 then continue
    let last := parts.getLast!
    let before := " match ".intercalate parts.dropLast
    -- the arms of this `match` are on the lines below, and it stands in an arm itself
    if last.trimRight.endsWith "{" || (last.splitOn "=>").length > 1 || (before.splitOn "=>").length < 2 then continue
    let mut j := i
    for m in [i+1:ls.size] do
      let t := code ls[m]!
      if t.isEmpty then continue
      if indent t ≤ indent l then break
      j := m
    if j == i then continue
    ls := ls.set! i (before ++ " (match " ++ last)
    ls := ls.set! j (code ls[j]! ++ ")")
  return "\n".intercalate ls.toList

/-- The functions of a file: each one read, or the reason why not. -/
def tokens (src : String) : List String := Id.run do
  let ls := (words (nested src).toList "" #[]).toList
  -- a constant that is a written number or text is put where its name stands
  let mut cs : List (String × String) := []; let mut cur : List String := []
  for w in ls ++ ["\n"] do
    if w == "\n" then
      if let ["const", n, "=", v] := (match cur.reverse with | "const" :: n :: ":" :: _ :: r => "const" :: n :: r | l => l) then
        if (n.get 0).isUpper && (v.toNat?.isSome || (v.startsWith "\"" && !v.contains '{')) then cs := (n, v) :: cs
      cur := []
    else if cur.length < 8 then cur := w :: cur
  if cs.isEmpty then return ls
  let mut out := []; let mut last := ""
  for w in ls do
    out := (if last == "." || last == "const" then w else (cs.lookup w).getD w) :: out
    last := w
  return out.reverse
def funs (src : String) (laws := false) (ls : List String := tokens src) : Array (String × Except String Fun) := Id.run do
  let mut out := #[]
  let mut cur : List String := []
  for w in ls ++ ["\n"] do
    -- after `=` the body is still to come
    if w == "\n" && cur.head? == some "=" then continue
    if w == "\n" then
      let c := cur.reverse
      let c := if c.head? == some "pub" then c.tail else c
      if c.head? == some "fn" || (laws && c.head? == some "law") then out := out.push (c.getD 1 "?", (fun_.run (c ++ ["\n"])).map (·.1))
      cur := []
    else cur := w :: cur
  return out

/-! ## Statements -/
/-- Division of Lume: toward zero. -/
def tdiv (a b : Int) : Int := if 0 ≤ a then (if 0 ≤ b then a / b else -(a / -b)) else (if 0 ≤ b then -(-a / b) else -a / -b)

/-- Statements are kept as text of Lean, that Lean then reads. -/
abbrev T := String

/-- A number: a sum of names times written numbers, and a written number. Two sums that are the same number by the rules of school are the same sum. -/
structure Sum where
  ts : List (T × Int) := []
  k : Int := 0
  deriving Inhabited, BEq

namespace Sum
def ofInt (n : Int) : Sum := ⟨[], n⟩
def name (a : T) : Sum := ⟨[(a, 1)], 0⟩
def put (l : List (T × Int)) (a : T) (c : Int) : List (T × Int) :=
  match l with
  | [] => if c = 0 then [] else [(a, c)]
  | (b, d) :: r => if a == b then (if c + d = 0 then r else (b, c + d) :: r) else if a < b then (if c = 0 then l else (a, c) :: l) else (b, d) :: put r a c
def add (x y : Sum) : Sum := ⟨y.ts.foldl (fun l (a, c) => put l a c) x.ts, x.k + y.k⟩
def scale (x : Sum) (n : Int) : Sum := if n = 0 then ofInt 0 else ⟨x.ts.map fun (a, c) => (a, c * n), x.k * n⟩
def sub (x y : Sum) : Sum := x.add (y.scale (-1))
def mul (x y : Sum) : Sum :=
  let prod (a b : T) : T := if a ≤ b then s!"({a} * {b})" else s!"({b} * {a})"
  let base := ((x.scale y.k).add (y.scale x.k)).add (ofInt (-(x.k * y.k)))
  x.ts.foldl (init := base) fun s (a, c) => y.ts.foldl (init := s) fun s (b, d) => s.add ⟨[(prod a b, c * d)], 0⟩
def lit? (x : Sum) : Option Int := if x.ts.isEmpty then some x.k else none
def text (x : Sum) : T :=
  match x.ts, x.k with
  | [(a, 1)], 0 => a
  | ts, k =>
    let l := ts.map fun (a, c) => if c = 1 then a else s!"({c}) * {a}"
    s!"({" + ".intercalate (if k = 0 && !l.isEmpty then l else l ++ [s!"({k} : Int)"])})"
def subst (x : Sum) (a : T) (y : Sum) : Sum := match x.ts.lookup a with | some c => (⟨x.ts.filter (·.1 ≠ a), x.k⟩ : Sum).add (y.scale c) | none => x
/-- the floor of the half, when it is plain -/
def shift? (x : Sum) (n : Int) : Option Sum := if x.ts.all (fun (_, c) => c % n = 0) then some ⟨x.ts.map fun (a, c) => (a, c / n), x.k.fdiv n⟩ else none
end Sum

/-- A run being followed: what is known, the names made, the claims that have to hold on the way. -/
structure Path where
  regs : List (String × Sum) := []
  slots : List (Int × Sum) := []
  stack : List Sum := []
  /-- what a word that is not `2n+1` in plain sight stands for -/
  ghost : List (Sum × Sum) := []
  /-- names whose lowest bit is known (`true`: odd), and names with bounds closer than 64 bits -/
  par : List (T × Bool) := []
  bound : List (T × Int × Int) := []
  hyps : List T := []
  vars : List String := []
  need : List T := []
  /-- the last comparison; what the last arithmetic was without a limit of size, and the name its word was given; the word `testb` asked for -/
  cmp : Option (Sum × Sum) := none
  exact_ : Option (Sum × Option T) := none
  bit : Option Sum := none
  /-- for LumeData.lean: the objects made here (tag, words in its places), the constructor of a word, the type of a value, the constructor asked for -/
  objs : List (T × String × List (Int × Sum)) := []
  tags : List (T × String) := []
  tys : List (T × Ty) := []
  cmpTag : Option (T × String) := none
  shut : List T := []
  /-- what `cmpv` gave: the sign of a difference -/
  signs : List (T × Sum × Sum) := []
  /-- what is known of how the values are written in words, apart from what is known of the values -/
  rep : List T := []
  /-- claims to prove, each with what was known where it was made -/
  owed : List (List T × T) := []
  /-- whether the last comparison was of equal things, when it is known -/
  zero : Option Bool := none
  /-- sums with bounds closer than the ones of their names -/
  sums : List (Sum × Int × Int) := []
  /-- names given to long values -/
  defs : List (T × T) := []
  /-- the state of the world outside -/
  world : T := "w0"
  deriving Inhabited

abbrev R := StateT Nat (Except String)
def fresh (p : Path) (n : String) : R (Path × T) := do
  let k ← get; set (k + 1)
  let v := s!"{n}{k}"
  return ({ p with vars := p.vars ++ [v] }, v)

def half : Int := 9223372036854775808
def fitsT (e : T) : T := s!"((-9223372036854775808 : Int) ≤ {e} ∧ {e} < 9223372036854775808)"
def fits (e : Sum) : T := fitsT e.text
def smallT (e : T) : T := s!"((-4611686018427387904 : Int) ≤ {e} ∧ {e} < 4611686018427387904)"

/-! ### The source: its value on each of its own paths -/
/-- Every way through the source: what holds on it, and the value. -/
-- `open_`: functions whose body takes the place of a call, and how deep that may go
partial def value (env : List (String × Sum)) (open_ : List Fun × Nat := ([], 0)) : E → Except String (List (List T × Sum))
  | .str _ | .field _ _ | .rec_ _ | .upd _ _ | .list _ | .mtch _ _ => throw "it is not only of whole numbers"
  | .num n => return [([], .ofInt n)]
  | .tru b => return [([], .ofInt (if b then 1 else 0))]
  | .var v => match env.lookup v with | some t => return [([], t)] | none => throw s!"the name {v}"
  | .not a => return (← value env open_ a).map fun (h, x) => (h, (Sum.ofInt 1).sub x)
  | .let_ v a b => do
    let mut out := []
    for (h, x) in ← value env open_ a do out := out ++ (← value ((v, x) :: env) open_ b).map fun (g, y) => (h ++ g, y)
    if out.length > 64 then throw "too many ways through the source"
    return out
  | .ite c a b => do
    let m ← value env open_ a
    let n ← value env open_ b
    let mut out := []
    for (h, x) in ← value env open_ c do
      match x.lit? with
      | some k => out := out ++ (if k ≠ 0 then m else n).map fun (g, y) => (h ++ g, y)
      | none => out := out ++ (m.map fun (g, y) => (h ++ [s!"({x.text} ≠ 0)"] ++ g, y)) ++ (n.map fun (g, y) => (h ++ [s!"({x.text} = 0)"] ++ g, y))
    if out.length > 64 then throw "too many ways through the source"
    return out
  | .bin o a b => do
    let l ← value env open_ a
    let m ← value env open_ b
    let mut out := []
    for (h, x) in l do
      -- the second side of `and` and of `or` is looked at only when the first one leaves it open
      if o == "and" || o == "or" then
        let stop : Int := if o == "and" then 0 else 1
        match x.lit? with
        | some k => out := out ++ if (k ≠ 0) == (o == "or") then [(h, .ofInt stop)] else m.map fun (g, y) => (h ++ g, y)
        | none =>
          let (s, g) := if o == "and" then ("=", "≠") else ("≠", "=")
          out := out ++ [(h ++ [s!"({x.text} {s} 0)"], .ofInt stop)] ++ m.map fun (g', y) => (h ++ [s!"({x.text} {g} 0)"] ++ g', y)
      else for (g, y) in m do
        let hg := h ++ g
        let cmp (s n : T) := [(hg ++ [s!"({x.text} {s} {y.text})"], Sum.ofInt 1), (hg ++ [s!"({x.text} {n} {y.text})"], Sum.ofInt 0)]
        let sum (r : Sum) := [(hg ++ [fits r], r)]
        out := out ++ (← match o with
          | "+" => pure (sum (x.add y)) | "-" | "neg" => pure (sum (x.sub y)) | "*" => pure (sum (x.mul y))
          | "/" => pure [(hg ++ [s!"({y.text} ≠ 0)"], .name s!"(tdiv {x.text} {y.text})")]
          | "%" => pure [(hg ++ [s!"({y.text} ≠ 0)"], x.sub (y.mul (.name s!"(tdiv {x.text} {y.text})")))]
          | "==" => pure (cmp "=" "≠") | "!=" => pure (cmp "≠" "=") | "<" => pure (cmp "<" "≥") | "<=" => pure (cmp "≤" ">")
          | ">" => pure (cmp ">" "≤") | ">=" => pure (cmp "≥" "<") | _ => throw s!"the operator {o}")
    if out.length > 64 then throw "too many ways through the source"
    return out
  | .call f l => do
    let mut ways : List (List T × List Sum) := [([], [])]
    for a in l do
      let m ← value env open_ a
      ways := ways.flatMap fun (h, xs) => m.map fun (g, x) => (h ++ g, xs ++ [x])
    if ways.length > 64 then throw "too many ways through the source"
    match f, l.length with
    | "abs", 1 => return ways.flatMap fun (h, xs) => let x := xs.head!; [(h ++ [s!"({x.text} ≥ 0)"], x), (h ++ [s!"({x.text} < 0)"], x.scale (-1))]
    | _, _ =>
     let body := if open_.2 = 0 then none else open_.1.find? (·.name == f)
     if let some g := body then
      let mut out := []
      for (h, xs) in ways do
        out := out ++ (← value (g.params.zip xs) (open_.1, open_.2 - 1) g.body).map fun (k, y) => (h ++ k, y)
      if out.length > 64 then throw "too many ways through the source"
      return out
     else return ways.map fun (h, xs) => (h, .name s!"(F_{f} {" ".intercalate (xs.map Sum.text)})")

/-! ### The machine -/
def reg? (s : String) : Option String := if s.startsWith "%" then some (s.drop 1) else none
def lit? (s : String) : Option Int := if s.startsWith "$" then (s.drop 1).toInt? else none
def readReg (p : Path) (r : String) : Except String Sum :=
  match p.regs.lookup r with | some t => .ok t | none => .error s!"%{r} is read and nothing was put in it"
def setReg (p : Path) (r : String) (t : Sum) : Path := { p with regs := (r, t) :: p.regs.filter (·.1 ≠ r) }
/-- `-8(%rbp)` -/
def slot? (s : String) : Option Int := if s.endsWith "(%rbp)" then (s.dropRight 6).toInt? else none
def read (p : Path) (a : String) : Except String Sum :=
  match lit? a, reg? a, slot? a with
  | some n, _, _ => .ok (.ofInt n)
  | _, some r, _ => readReg p r
  | _, _, some k => match p.slots.lookup k with | some t => .ok t | none => .error s!"{a} is read and nothing was put in it"
  | _, _, _ => .error s!"the operand {a}"
def write (p : Path) (a : String) (t : Sum) : Except String Path :=
  match reg? a, slot? a with
  | some r, _ => .ok (setReg p r t)
  | _, some k => .ok { p with slots := (k, t) :: p.slots.filter (·.1 ≠ k) }
  | _, _ => .error s!"the operand {a}"

/-- Odd, even, or not known. -/
def odd? (p : Path) (x : Sum) : Option Bool :=
  x.ts.foldl (init := some (x.k % 2 ≠ 0)) fun o (a, c) => if c % 2 = 0 then o else do return (← o) != (← p.par.lookup a)
/-- Between what numbers it lies, from the bounds of its names. -/
def range (p : Path) (x : Sum) : Int × Int :=
  let own := x.ts.foldl (init := (x.k, x.k)) fun (l, h) (a, c) =>
    let (l', h') := (p.bound.lookup a).getD (-(half * half), half * half)
    if c > 0 then (l + c * l', h + c * h') else (l + c * h', h + c * l')
  p.sums.foldl (init := own) fun (l, h) (y, l', h') =>
    -- `x` is `c * y + k`
    match x.ts, y.ts with
    | (a, m) :: _, (b, n) :: _ => if a != b || n = 0 || m = 0 then (l, h) else
      if m % n ≠ 0 then
        -- `y` is `c * x + k`
        if n % m ≠ 0 then (l, h) else
        let c := n / m
        match (y.sub (x.scale c)).lit? with
        | some k => if c > 0 then (max l (-(-(l' - k) / c)), min h ((h' - k) / c)) else (max l (-((h' - k) / -c)), min h (-(l' - k) / -c))
        | none => (l, h)
      else
      let c := m / n
      match (x.sub (y.scale c)).lit? with
      | some k => if c > 0 then (max l (c * l' + k), min h (c * h' + k)) else (max l (c * h' + k), min h (c * l' + k))
      | none => (l, h)
    | _, _ => (l, h)

/-- The word of an exact result: itself when it is seen to fit (and that is one more claim to prove), else a new name, that goes round when it does not fit. -/
def wrap (p : Path) (e : Sum) (times : Bool) : R (Path × Sum) := do
  let (l, h) := range p e
  if -half ≤ l && h < half then
    return ({ p with need := if e.lit?.isSome then p.need else p.need ++ [fits e], exact_ := some (e, none), cmp := some (e, .ofInt 0), bit := none }, e)
  let (p, w) ← fresh p "w"
  let t := e.text
  let out := if times then s!"(¬ {fits e})" else s!"((9223372036854775808 ≤ {t} ∧ {w} = {t} - 18446744073709551616) ∨ ({t} < -9223372036854775808 ∧ {w} = {t} + 18446744073709551616))"
  let p := { p with hyps := p.hyps ++ [s!"(({fits e} ∧ {w} = {t}) ∨ {out})", fitsT w], bound := (w, -half, half - 1) :: p.bound,
                    exact_ := some (e, some w), cmp := some (.name w, .ofInt 0), bit := none }
  return (match odd? p e with | some o => { p with par := (w, o) :: p.par } | none => p, .name w)

/-- On the way where the result did fit, its word is the result. -/
def settle (p : Path) (e : Sum) (w : T) : Path :=
  let f := fun (x : Sum) => x.subst w e
  { p with regs := p.regs.map fun (r, x) => (r, f x), slots := p.slots.map fun (r, x) => (r, f x), stack := p.stack.map f,
           ghost := p.ghost.map fun (x, v) => (f x, f v), exact_ := none, cmp := none }

/-- What a word given to the runtime stands for. -/
def ghost (p : Path) (r : Sum) : Path × Sum :=
  match p.ghost.lookup r with
  | some v => (p, v)
  | none =>
    match (if r.k % 2 ≠ 0 then r.shift? 2 else none) with
    | some h => (p, h)
    | none => ({ p with need := p.need ++ [s!"({r.text} % 2 = 1)"] }, .name s!"(({r.text} - 1) / 2)")

/-- A new word for a number the runtime made: small and odd, or on the heap and even. Past here the number fits, or the program has stopped. -/
def made (p : Path) (v : Sum) : R (Path × Sum) := do
  let (p, r) ← fresh p "r"
  return ({ p with hyps := p.hyps ++ [s!"(({r} = 2 * {v.text} + 1 ∧ {smallT v.text}) ∨ ({r} % 2 = 0 ∧ ¬ {smallT v.text}))", fits v, fitsT r],
                   ghost := (.name r, v) :: p.ghost, bound := (r, -half, half - 1) :: p.bound }, .name r)

inductive Next where
  | go (p : Path)
  | jump (l : String) (p : Path)
  | fork (l : String) (yes no : Path)
  /-- two cases of what is known, both on the same way -/
  | cases (p q : Path)
  /-- two cases of what is known before the instruction, that is then done on each -/
  | again (p q : Path)
  | three (p q r : Path)
  | ret (p : Path)
  /-- the program stops here -/
  | stop

def callSaved (p : Path) : Path :=
  { p with regs := p.regs.filter fun (r, _) => ["rbp", "rbx", "r12", "r13", "r14", "r15"].contains r, cmp := none, exact_ := none, bit := none }
def quiet (p : Path) : Path := { p with cmp := none, exact_ := none, bit := none }

/-- The two ways of a jump, with what is known on each. -/
def cc (p : Path) (c : String) : Except String (Path × Path) := do
  let with_ (p : Path) (h : T) : Path := { p with hyps := p.hyps ++ [h] }
  if c == "o" || c == "no" then
    let some (e, w) := p.exact_ | throw "a jump on overflow with no arithmetic before it"
    let fit := with_ (match w with | some w => settle p e w | none => p) (fits e)
    let not := with_ p s!"(¬ {fits e})"
    return if c == "o" then (not, fit) else (fit, not)
  let some (a, b) := p.cmp | throw s!"j{c} with no comparison before it"
  let both (x y : T) := (with_ p s!"({a.text} {x} {b.text})", with_ p s!"({a.text} {y} {b.text})")
  match c with
  | "e" | "z" => return both "=" "≠" | "ne" | "nz" => return both "≠" "="
  | "l" => return both "<" "≥" | "ge" => return both "≥" "<" | "le" => return both "≤" ">" | "g" => return both ">" "≤"
  | _ => throw s!"the jump j{c}"

def instr (arity : List (String × Nat)) (op : String) (a : List String) (p : Path) : R Next := do
  let some_ (p : Path) (e : Sum) (d : String) (times := false) : R Next := do
    let (p, w) ← wrap p e times
    return .go (← write p d w)
  match op, a with
  | "movq", [s, d] =>
    if s == "%rsp" || d == "%rsp" then return .go p
    return .go (← write p d (← read p s))
  | "pushq", [s] => if s == "%rbp" then return .go p else return .go { p with stack := (← read p s) :: p.stack }
  | "popq", [d] => if d == "%rbp" then return .go p else
    match p.stack with | t :: r => return .go (← write { p with stack := r } d t) | [] => throw "popq of an empty stack"
  | "addq", [s, d] => if d == "%rsp" then return .go p else some_ p ((← read p d).add (← read p s)) d
  | "subq", [s, d] => if d == "%rsp" then return .go p else some_ p ((← read p d).sub (← read p s)) d
  | "imulq", [s, d] => some_ p ((← read p d).mul (← read p s)) d true
  | "imulq", [k, s, d] => some_ p ((← read p s).mul (← read p k)) d true
  | "incq", [d] => some_ p ((← read p d).add (.ofInt 1)) d
  | "decq", [d] => some_ p ((← read p d).add (.ofInt (-1))) d
  | "negq", [d] => some_ p ((← read p d).scale (-1)) d
  | "leaq", [s, d] =>
    -- k(%a), k(%a,%b) or k(%a,%b,n): no flag changes
    let i := s.splitOn "("
    if s.endsWith "(%rip)" then
      -- the address of a text: some word
      let (p, w) ← fresh p "t"
      return .go { (← write p d (.name w)) with hyps := p.hyps ++ [fitsT w], bound := (w, -half, half - 1) :: p.bound }
    if i.length ≠ 2 || s.endsWith "(%rbp)" then throw s!"leaq {s}"
    let some k := if i.head! == "" then some 0 else i.head!.toInt? | throw s!"leaq {s}"
    let rs := ((i.getD 1 "").dropRight 1).splitOn ","
    let times (n : String) : Except String Int := match n.toInt? with | some n => .ok n | none => .error s!"leaq {s}"
    let e ← match rs with
      | [a] => read p a
      | [a, b] => pure ((← read p a).add (← read p b))
      | [a, b, n] => do let y := (← read p b).scale (← times n); if a == "" then pure y else pure ((← read p a).add y)
      | _ => throw s!"leaq {s}"
    let (q, w) ← wrap p (e.add (.ofInt k)) true
    return .go { (← write q d w) with cmp := p.cmp, exact_ := p.exact_, bit := p.bit }
  | "sarq", [s, d] =>
    let some k := lit? s | throw "sarq by a register"
    let x ← read p d
    if k = 63 then
      -- the sign: 0 or -1
      let (l, h) := range p x
      let pos := { p with hyps := p.hyps ++ [s!"(0 ≤ {x.text})"] }
      let neg := { p with hyps := p.hyps ++ [s!"({x.text} < 0)"] }
      let near (p : Path) (l h : Int) : Path := match x.ts with | [(a, 1)] => { p with bound := (a, l - x.k, h - x.k) :: p.bound } | _ => p
      let a ← write (near pos (max l 0) h) d (.ofInt 0)
      let b ← write (near neg l (min h (-1))) d (.ofInt (-1))
      if l ≥ 0 then return .go (quiet a)
      return .cases (quiet a) (quiet b)
    let y := match x.shift? (2 ^ k.toNat) with | some y => y | none => .name s!"({x.text} / {2 ^ k.toNat})"
    let (l, h) := range p x
    let q := quiet (← write p d y)
    return .go (match y.ts with | [(a, 1)] => if y.k = 0 && (p.bound.lookup a).isNone then { q with bound := (a, l.fdiv (2 ^ k.toNat), h.fdiv (2 ^ k.toNat)) :: q.bound } else q | _ => q)
  | "shrq", [s, d] =>
    let some k := lit? s | throw "shrq by a register"
    let x ← read p d
    let a := if (range p x).1 ≥ 0 then s!"({x.text} / {2 ^ k.toNat})" else s!"(({x.text} % 18446744073709551616) / {2 ^ k.toNat})"
    if (range p x).1 ≥ 0 then
      return .go (quiet { (← write p d (.name a)) with bound := (a, 0, (range p x).2 / 2 ^ k.toNat) :: p.bound })
    return .go (quiet { (← write p d (.name a)) with bound := (a, 0, 2 ^ (64 - k.toNat) - 1) :: p.bound })
  | "shlq", [s, d] | "salq", [s, d] =>
    let some k := lit? s | throw "shlq by a register"
    some_ p ((← read p d).scale (2 ^ k.toNat)) d true
  | "mulq", [s] =>
    let x ← read p "%rax"
    let some k := (← read p s).lit? | throw "mulq by a number that is not written"
    let u := k % 18446744073709551616
    let (l, t) := range p x
    if l ≥ 0 && t * u / 18446744073709551616 < half then
      -- the high half of a product of two numbers that are not negative
      let a := s!"(({(x.scale u).text}) / 18446744073709551616)"
      let (p, w) ← fresh p "l"
      let q := setReg (setReg p "rdx" (.name a)) "rax" (.name w)
      return .go (quiet { q with hyps := q.hyps ++ [fitsT w], bound := (a, 0, t * u / 18446744073709551616) :: (w, -half, half - 1) :: q.bound })
    let e := s!"(({x.text} % 18446744073709551616) * {u} / 18446744073709551616)"
    let (p, h) ← fresh p "h"
    let (p, l) ← fresh p "l"
    let high : T := s!"({h} = {e} ∨ {h} = {e} - 18446744073709551616)"
    return .go (quiet { setReg (setReg p "rdx" (.name h)) "rax" (.name l) with hyps := p.hyps ++ [fitsT h, fitsT l, high], bound := (h, -half, half - 1) :: (l, -half, half - 1) :: p.bound })
  | "andq", [s, d] =>
    let x ← read p d; let y ← read p s
    let (p, w) ← fresh p "a"
    let o := match odd? p x, odd? p y with | some false, _ | _, some false => some false | some true, some true => some true | _, _ => none
    let q := { (← write p d (.name w)) with bound := (w, -half, half - 1) :: p.bound }
    match o with
    | some o => return .go (quiet { q with par := (w, o) :: p.par })
    | none => return .go (quiet { q with hyps := p.hyps ++ [s!"(({w} % 2 = 1 ∧ {x.text} % 2 = 1 ∧ {y.text} % 2 = 1) ∨ ({w} % 2 = 0 ∧ ({x.text} % 2 = 0 ∨ {y.text} % 2 = 0)))"] })
  | "xorq", [s, d] | "xorl", [s, d] =>
    if s == d then return .go (quiet (← write p (if s == "%eax" then "%rax" else d) (.ofInt 0)))
    if op == "xorl" then throw "xorl"
    let x ← read p d; let y ← read p s
    if y.lit? == some 0 then return .go (quiet p)
    if y.lit? == some (-1) then return .go (quiet (← write p d ((Sum.ofInt (-1)).sub x)))
    let (p, w) ← fresh p "x"
    -- only what it does with 0 and with -1 is used
    return .go (quiet { (← write p d (.name w)) with hyps := p.hyps ++ [fitsT w, s!"({y.text} ≠ 0 ∨ {w} = {x.text})", s!"({y.text} ≠ -1 ∨ {w} = -1 - {x.text})"], bound := (w, -half, half - 1) :: p.bound })
  | "testb", ["$1", r] =>
    let some full := [("%al", "rax"), ("%dl", "rdx"), ("%cl", "rcx"), ("%dil", "rdi"), ("%sil", "rsi"), ("%bl", "rbx"), ("%r8b", "r8")].lookup r | throw s!"testb of {r}"
    let t ← readReg p full
    return .go { p with cmp := some (.name s!"({t.text} % 2)", .ofInt 0), exact_ := none, bit := some t }
  | "testq", [x, y] => if x == y then return .go { p with cmp := some (← read p x, .ofInt 0), exact_ := none, bit := none } else throw "testq of two registers"
  | "cmpq", [s, d] => return .go { p with cmp := some (← read p d, ← read p s), exact_ := none, bit := none }
  | "movzbq", ["%al", "%rax"] =>
    -- after `setX %al`, that is read below as all of %rax
    return .go p
  | "jmp", [l] => return .jump l p
  | "ret", [] =>
    -- the registers that belong to the one that called have what they had
    for r in ["rbx", "r12", "r13", "r14", "r15"] do
      if p.regs.lookup r != some (.name s!"old_{r}") then throw s!"the register {r} is not given back"
    return .ret p
  | "call", [f] =>
    let two : R (Path × Sum × Sum) := do
      let (p, x) := ghost p (← read p "%rdi")
      let (p, y) := ghost p (← read p "%rsi")
      return (p, x, y)
    let answer (p : Path) (v : Sum) : R Next := do
      let (p, r) ← made (callSaved p) v
      return .go (setReg p "rax" r)
    let quot (x y : Sum) : Sum := .name s!"(tdiv {x.text} {y.text})"
    match f with
    | "addv" => let (p, x, y) ← two; answer p (x.add y)
    | "__rt_sub" => let (p, x, y) ← two; answer p (x.sub y)
    | "__rt_mul" => let (p, x, y) ← two; answer p (x.mul y)
    | "__rt_div" => let (p, x, y) ← two; answer { p with hyps := p.hyps ++ [s!"({y.text} ≠ 0)"] } (quot x y)
    | "__rt_mod" => let (p, x, y) ← two; answer { p with hyps := p.hyps ++ [s!"({y.text} ≠ 0)"] } (x.sub (y.mul (quot x y)))
    | "mkint" => let x ← read p "%rdi"; answer p x
    | "cmpv" =>
      let (p, x, y) ← two
      let (p, c) ← fresh (callSaved p) "c"
      return .go (setReg { p with hyps := p.hyps ++ [s!"(({x.text} < {y.text} ∧ {c} < 0) ∨ ({x.text} = {y.text} ∧ {c} = 0) ∨ ({x.text} > {y.text} ∧ {c} > 0))"] } "rax" (.name c))
    | "eqv" =>
      let (p, x, y) ← two
      let (p, c) ← fresh (callSaved p) "c"
      return .go (setReg { p with hyps := p.hyps ++ [s!"(({x.text} = {y.text} ∧ {c} = 1) ∨ ({x.text} ≠ {y.text} ∧ {c} = 0))"] } "rax" (.name c))
    | "ctfail" => return .stop
    | _ => match arity.lookup f with
      | some n =>
        let mut p := p; let mut xs := []
        for r in ["%rdi", "%rsi", "%rdx", "%rcx", "%r8", "%r9"].take n do
          let (q, x) := ghost p (← read p r)
          p := q; xs := xs ++ [x]
        if n > 6 then throw "more than six parameters"
        answer p (.name s!"(F_{f} {" ".intercalate (xs.map Sum.text)})")
      | none => throw s!"the call {f}"
  | _, _ =>
    if op.startsWith "set" && a == ["%al"] then
      let (y, n) ← cc p (op.drop 3)
      return .cases (quiet (setReg y "rax" (.ofInt 1))) (quiet (setReg n "rax" (.ofInt 0)))
    if op.startsWith "j" then
      let l := a.headD "?"
      if let some t := p.bit then
        let zero := op == "jz" || op == "je"
        if zero || op == "jnz" || op == "jne" then
          match odd? p t with
          -- the way that cannot be is not followed
          | some o => if o == zero then return .go p else return .jump l p
          | none =>
            let (y, n) ← cc p (op.drop 1)
            match t.ts.filter (fun (_, c) => c % 2 ≠ 0) with
            | [(w, _)] =>
              let set (p : Path) (o : Bool) := { p with par := (w, o != (t.k % 2 ≠ 0)) :: p.par }
              return .fork l (set y !zero) (set n zero)
            | _ => return .fork l y n
      let (y, n) ← cc p (op.drop 1)
      return .fork l y n
    throw s!"the instruction {op} {", ".intercalate a}"

inductive Line where
  | lab (l : String) | ins (op : String) (a : List String)
  deriving Inhabited

def splitArgs (s : String) : List String := Id.run do
  let mut out := []; let mut cur := ""; let mut d := 0
  for c in s.toList do
    if c == ',' && d == 0 then out := out ++ [cur.trim]; cur := ""
    else
      if c == '(' then d := d + 1
      if c == ')' then d := d - 1
      cur := cur.push c
  return if cur.trim.isEmpty then out else out ++ [cur.trim]

/-- The code of each function: from its label to the next one that is not local. -/
def code (asm : String) : List (String × Array Line) := Id.run do
  let mut out := []; let mut name := ""; let mut cur : Array Line := #[]
  for l in asm.splitOn "\n" do
    let t := (l.takeWhile (· ≠ '#')).trim
    if t.isEmpty then continue
    if t.endsWith ":" then
      let n := t.dropRight 1
      -- `.Lmain_top` is where the program itself starts: it is no part of the function written before it
      if n.startsWith ".L" && n ≠ ".Lmain_top" then cur := cur.push (.lab n)
      else out := (name, cur) :: out; name := n; cur := #[]
    else if t.startsWith "." then continue
    else
      let op := t.takeWhile (fun c => !c.isWhitespace)
      cur := cur.push (.ins op (splitArgs (t.drop op.length)))
  return (name, cur) :: out

def isLab (l : String) : Line → Bool | .lab m => m == l | _ => false

/-- How many bytes were asked for, from the name of an object made here: `s24o7`. -/
def roomOf (o : T) : Int := if o.startsWith "s" then (((o.drop 1).splitOn "o").headD "").toInt?.getD 0 else 0

/-- Where the opening of a function ends: after `pushq %rbp; movq %rsp, %rbp`, room is taken and things are put away with `movq`, nothing else. -/
def opening (c : Array Line) : Nat := Id.run do
  let mut i := 2
  while (match c[i]? with
      | some (.ins "subq" [_, "%rsp"]) => true
      | some (.ins "movq" [s, d]) => s ≠ "%rsp" && d ≠ "%rsp" && d ≠ "%rbp" | _ => false) do i := i + 1
  return i

/-- The frame of a function, looked at line by line: it is opened at the start and nowhere else, it is closed right before each way out (a `ret`, or a jump to
    other code), and every place of it that is named lies in what was taken for it. `args` is how many things the function is given. -/
def framed (c : Array Line) (args : Nat) (halt : List String := []) : Except String Unit := do
  let at_ (i : Nat) : String × List String := match c[i]? with | some (.ins o a) => (o, a) | _ => ("", [])
  if at_ 0 ≠ ("pushq", ["%rbp"]) || at_ 1 ≠ ("movq", ["%rsp", "%rbp"]) then throw "a frame that is not opened as it should be"
  let mut size : Int := 0; let i := 2; let e := opening c
  for j in [i:c.size] do
    let (o, a) := at_ j
    if j < e && o == "subq" then
      let some n := lit? (a.headD "") | throw "a frame of a size that is not written"
      if n < 0 || n % 8 ≠ 0 then throw s!"a frame of {n} bytes"
      size := size + n; continue
    for s in a do
      if s.endsWith "(%rbp)" then
        let some k := slot? s | throw s!"the place {s}"
        if k % 8 ≠ 0 || k < -size || (k > -8 && k < 16) || k ≥ 16 + 8 * ((args - 6 : Nat) : Int) then throw s!"the place {s} is not in the frame of {size} bytes"
      else if (s.splitOn "%rbp").length > 1 || (s.splitOn "%ebp").length > 1 || (s.splitOn "%bp").length > 1 then
        if !((o == "movq" && a == ["%rbp", "%rsp"] && at_ (j + 1) == ("popq", ["%rbp"])) || (o == "popq" && at_ (j - 1) == ("movq", ["%rbp", "%rsp"]))) then throw s!"{o} {", ".intercalate a}"
      else if s == "%rsp" then
        let some n := lit? (a.headD "") | if (o == "movq" && a == ["%rbp", "%rsp"]) then continue else throw s!"{o} {", ".intercalate a}"
        if !(["addq", "subq"].contains o) || n < 0 || n % 8 ≠ 0 then throw s!"{o} {", ".intercalate a}"
    let out := o == "ret" || (o == "jmp" && !((a.headD "").startsWith ".L") && !halt.contains (a.headD ""))
    if out && (at_ (j - 1) ≠ ("popq", ["%rbp"]) || at_ (j - 2) ≠ ("movq", ["%rbp", "%rsp"])) then throw s!"{o} with the frame not closed"
    if at_ (j - 1) == ("popq", ["%rbp"]) && j > i && !out then throw "a frame closed before the end"

/-- Every path from line `i`, to a `ret` or to a new turn of the function. -/
partial def follow (f : Fun) (arity : List (String × Nat)) (c : Array Line) (i : Nat) (p : Path) (n : Nat) : R (List (Path × Sum)) := do
  if n = 0 then throw "a path that is too long"
  if (← get) > 6000 then throw "more ways through the code than are followed"
  modify (· + 1)
  let some l := c[i]? | throw "the code ends without ret"
  let to (l : String) (p : Path) : R (List (Path × Sum)) := do
    let some j := c.findIdx? (isLab l) | throw s!"no label {l}"
    -- a jump back to the start is a call to itself with what the parameters are now
    if j ≤ i then
      let mut p := p; let mut xs := []
      let mut k := 0
      for _ in f.params do
        let w ← if l.startsWith ".Ltail" then read p (["%rdi", "%rsi", "%rdx", "%rcx", "%r8", "%r9"].getD k "?") else read p s!"-{8 * (k + 1)}(%rbp)"
        let (q, x) := ghost p w
        p := q; xs := xs ++ [x]; k := k + 1
      unless l == s!".Ltail_{f.name}" || l == s!".Lloop_{f.name}" do throw s!"a jump back to {l}"
      return [(p, .name s!"(F_{f.name} {" ".intercalate (xs.map Sum.text)})")]
    follow f arity c j p (n - 1)
  match l with
  | .lab _ => follow f arity c (i + 1) p n
  | .ins "subq" [k, "%rsp"] =>
    if i < opening c then return ← follow f arity c (i + 1) p (n - 1)
    let some k := lit? k | throw "subq of the stack"
    if k < 0 || k % 8 ≠ 0 then throw "subq of the stack"
    follow f arity c (i + 1) { p with stack := List.replicate (k / 8).toNat (.name "nothing") ++ p.stack } (n - 1)
  | .ins "addq" [k, "%rsp"] =>
    let some k := lit? k | throw "addq of the stack"
    if k < 0 || k % 8 ≠ 0 || (k / 8).toNat > p.stack.length then throw "more taken from the stack than put there"
    follow f arity c (i + 1) { p with stack := p.stack.drop (k / 8).toNat } (n - 1)
  | .ins op a =>
    match ← instr arity op a p with
    | .go p => follow f arity c (i + 1) p (n - 1)
    | .jump l p => to l p
    | .again _ _ | .three _ _ _ => throw "a case that is not made here"
    | .cases p q => return (← follow f arity c (i + 1) p (n - 1)) ++ (← follow f arity c (i + 1) q (n - 1))
    | .fork l y m => return (← to l y) ++ (← follow f arity c (i + 1) m (n - 1))
    | .ret p => let (p, v) := ghost p (← read p "%rax"); return [(p, v)]
    | .stop => return []

/-! ## The proof -/
macro "asm_auto" : tactic => `(tactic| first
  | (intros; omega)
  | (intros
     try simp only [tdiv] at *
     first
     | trivial
     | omega
     | (repeat' split at * <;> try omega)))

def allowed : List Name := [``propext, ``Classical.choice, ``Quot.sound]

def prove (i : Nat) (fs : List (String × Nat)) (vars : List String) (stmt : T) (by_ : String := "asm_auto") (beats : Nat := 400000) : CommandElabM (Except String Unit) := do
  let id := s!"path{i}"
  let fb := " ".intercalate (fs.map fun (f, n) => s!"({if f.startsWith "W_" || f.startsWith "F_" then f else "F_" ++ f} : {String.join (List.replicate n "Int → ")}Int)")
  let text := s!"set_option maxHeartbeats {beats} in\ntheorem {id} {fb} : ∀ {" ".intercalate (vars.map fun v => s!"({v} : Int)")}, {stmt} := by {by_}"
  let text := if vars.isEmpty then text.replace "∀ , " "" else text
  match Parser.runParserCategory (← getEnv) `command text with
  | .error e => return .error s!"a statement Lean does not read: {e}"
  | .ok stx =>
    let before ← get
    let old := before.messages
    modify fun s => { s with messages := {} }
    try elabCommand stx catch e => modify fun s => { s with messages := old }; return .error (← e.toMessageData.toString)
    let msgs := (← get).messages
    modify fun s => { s with messages := old }
    if msgs.hasErrors then
      let first := (msgs.toList.filter (·.severity == .error)).head?
      let m ← match first with | some m => m.data.toString | none => pure "?"
      set before
      return .error (m.take 30000)
    let ns ← getCurrNamespace
    let axs ← liftCoreM (collectAxioms (ns ++ Name.mkSimple id))
    set before
    match axs.find? (fun a => !allowed.contains a) with
    | some a => return .error s!"rests on {a}"
    | none => return .ok ()

/-- The names in a text. -/
def namesIn (vars : List String) (t : T) : List String :=
  let ws := (t.split fun c => !(c.isAlphanum || c == '_')).eraseDups
  vars.filter ws.contains

/-- What has to hold on one path: the claims on the way, and for every way through the source the same value. Each one is given first with only what
    is said of the names it speaks of, and of the names these speak of; and then with all: less given is harder to prove, never easier. -/
def statement (ways : List (List T × Sum)) (srcCalls : List (T × List T)) (p : Path) (v : Sum) (machCalls : List (T × List T)) : List (T × T) :=
  let facts := srcCalls.eraseDups.flatMap fun (f, xs) => machCalls.eraseDups.filterMap fun (g, ys) =>
    if f == g && xs ≠ ys then some s!"({" ∨ ".intercalate ((xs.zip ys).map fun (x, y) => s!"{x} ≠ {y}")} ∨ ({f} {" ".intercalate xs}) = ({g} {" ".intercalate ys}))" else none
  let hyps := (p.hyps ++ facts).map fun h => (h, namesIn p.vars h)
  let goals := p.need.eraseDups ++ ways.map fun (h, x) => s!"({String.join (h.map (· ++ " → "))}{x.text} = {v.text})"
  goals.map fun g => Id.run do
    let mut ns := namesIn p.vars g
    for _ in [0:hyps.length] do
      let more := (hyps.filter fun (_, l) => l.any ns.contains).flatMap (·.2)
      let new := (ns ++ more).eraseDups
      if new.length = ns.length then break
      ns := new
    let near := hyps.filter fun (_, l) => l.any ns.contains
    let given (l : List (T × List String)) := String.join (l.map (·.1 ++ " → ")) ++ g
    return (given near, given hyps)

/-- The calls `(F_f x y)` written in a text of ours, with their arguments. -/
partial def callsIn (t : String) : List (T × List T) := Id.run do
  let cs := t.toList.toArray
  let mut out := []
  for i in [0:cs.size] do
    if cs[i]! == '(' && (cs[i+1]? == some 'F' || cs[i+1]? == some 'W') && cs[i+2]? == some '_' then
      let mut j := i + 1; let mut d := 0; let mut cur := ""; let mut parts : List String := []
      while j < cs.size do
        let c := cs[j]!
        if c == '(' then d := d + 1
        if c == ')' then if d = 0 then break else d := d - 1
        if c == ' ' && d = 0 then parts := parts ++ [cur]; cur := "" else cur := cur.push c
        j := j + 1
      parts := parts ++ [cur]
      out := (parts.head!, parts.tail!) :: out
  return out

def judge (f : Fun) (arity : List (String × Nat)) (c : Array Line) : CommandElabM (Except String Nat) := do
  let regs := ["rdi", "rsi", "rdx", "rcx", "r8", "r9"]
  if f.params.length > 6 then return .error "not read: more than six parameters"
  let whole (t : Ty) := t == .mk "int" [] || t == .mk "?" []
  if !f.types.all whole || !(whole f.ret || f.ret == .mk "bool" []) then return .error "not read: its types are not only whole numbers"
  -- each parameter on its own: a small number, whose word is `2n+1`, or one on the heap, whose word is even
  let kept := ["rbx", "r12", "r13", "r14", "r15"]
  let first : Path := { regs := kept.map fun r => (r, .name s!"old_{r}"), vars := kept.map (s!"old_{·}"),
                        hyps := kept.map fun r => fitsT s!"old_{r}", bound := kept.map fun r => (s!"old_{r}", -half, half - 1) }
  let starts : List Path := (f.params.zip regs).foldl (init := [first]) fun l (q, r) => l.flatMap fun p =>
    let v := s!"n_{q}"; let w := s!"w_{q}"
    let sm : Sum := ⟨[(v, 2)], 1⟩
    [{ p with regs := (r, sm) :: p.regs, vars := p.vars ++ [v], hyps := p.hyps ++ [smallT v], bound := (v, -(half / 2), half / 2 - 1) :: p.bound },
     { p with regs := (r, .name w) :: p.regs, vars := p.vars ++ [v, w], hyps := p.hyps ++ [s!"¬ {smallT v}", fitsT v, fitsT w, s!"({w} % 2 = 0)"],
              ghost := (.name w, .name v) :: p.ghost, par := (w, false) :: p.par, bound := (v, -half, half - 1) :: (w, -half, half - 1) :: p.bound }]
  let r := (do
    let ways ← value (f.params.map fun p => (p, .name s!"n_{p}")) ([], 0) f.body
    framed c f.params.length
    let mut paths := []
    for p in starts do
      paths := paths ++ (← follow f arity c 0 p 4000)
      if paths.length > 300 then throw "not read: more than 300 paths"
    return (ways, paths) : R _).run' 0
  match r with
  | .error e => return .error s!"not read: {e}"
  | .ok (ways, paths) =>
    if paths.isEmpty then return .error "not read: no path gives an answer"
    let mut i := 0
    for (p, v) in paths do
      let sc := ways.flatMap fun (h, x) => (x.text :: h).flatMap callsIn
      let mc := (v.text :: p.hyps).flatMap callsIn
      let used := arity.filter fun (g, _) => (sc ++ mc ++ p.need.flatMap callsIn).any (·.1 == s!"F_{g}")
      for (near, all) in statement ways sc p v mc do
        if near == all then
          if let .error e ← prove i used p.vars all then return .error s!"path {i} of {paths.length} not proven: {e}"
        else if let .error _ ← prove i used p.vars near then
          if let .error e ← prove i used p.vars all then return .error s!"path {i} of {paths.length} not proven: {e}"
      i := i + 1
    return .ok paths.length

elab "#lume_asm" : command => do
  let some s ← liftIO (IO.getEnv "LUME_SRC") | logInfo "LUME_SRC and LUME_ASM name the source and the code"; return
  let some a ← liftIO (IO.getEnv "LUME_ASM") | logInfo "LUME_SRC and LUME_ASM name the source and the code"; return
  let only := ((← liftIO (IO.getEnv "LUME_ONLY")).getD "").splitOn "," |>.filter (· ≠ "")
  let fs := funs (← liftIO (IO.FS.readFile s))
  let cs := code (← liftIO (IO.FS.readFile a))
  let good := fs.toList.filterMap fun (_, r) => match r with | .ok f => some f | .error _ => none
  let arity := good.map fun f => (f.name, f.params.length)
  let mut ok := 0; let mut paths := 0; let mut left := #[]; let mut bad := #[]
  for (n, r) in fs do
    if !only.isEmpty && !only.contains n then continue
    match r with
    | .error e => left := left.push s!"{n}: {e}"
    | .ok f => match cs.lookup n with
      | none => left := left.push s!"{n}: it has no code of its own"
      | some c => match ← judge f arity c with
        | .ok k => ok := ok + 1; paths := paths + k; logInfo m!"proven {n}, {k} paths"
        | .error e => if e.startsWith "not read" then left := left.push s!"{n}: {e.drop 10}" else bad := bad.push s!"{n}: {e}"
  for b in bad do logError m!"NOT PROVEN {b}"
  for l in left do logInfo m!"left out {l}"
  logInfo m!"{s}: {ok} functions proven on {paths} paths, {bad.size} not proven, {left.size} left out"

end LumeAsm

open LumeAsm in
#lume_asm
