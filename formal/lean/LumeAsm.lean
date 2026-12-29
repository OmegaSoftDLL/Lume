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
  /-- the parameters that are given for good (`own`) -/
  own : List String := []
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
  !["if", "then", "else", "let", "in", "and", "or", "not", "match", "requires", "ensures", "measure", "fn", "true", "false", "mut", "for", "while"].contains s

/-- What may stand after a point, or as the name of a field: also a word of the language. -/
def isWord (s : String) : Bool := isName s || ["measure", "requires", "ensures", "for", "while", "fn", "law", "match", "const", "import", "use", "test", "let", "in", "if", "then", "else", "own", "mut", "and", "or", "not"].contains s
mutual
/-- `int`, `list[int]`, `Pair[a, b]`, `(int, str)`, `fn(int) -> int` -/
partial def type_ : P Ty := do
  let r ← type1
  -- `T?`: a value or none
  if (← peek) == "?" then let _ ← next; return .mk "?" []
  return r
partial def type1 : P Ty := do
  let t ← next
  if t == "[" then let e ← type_; want "]"; return .mk "list" [e]
  if t == "(" || t == "fn" then
    if t == "fn" then want "("
    let mut l := []
    while (← peek) ≠ ")" do
      l := l ++ [← type_]
      if (← peek) == "," then let _ ← next
    want ")"
    if t == "fn" then
      if (← peek) == "->" then let _ ← next; l := l ++ [← type_]
      if (← peek) == "!" then let _ ← next; let _ ← type_; return .mk "fn" (l.dropLast ++ [.mk "?" []])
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
end

/-! What `lumec` takes for a value in braces: its own rule (`isvalidhole`, `lexq_he`), on the characters as they are written. -/
namespace Hole
def word (c : Char) : Bool := c == '(' || c == '_' || c.isAlphanum
/-- the end of a text that is open at `i` -/
partial def txt (s : Array Char) (i : Nat) : Option Nat :=
  match s[i]? with | none | some '\n' => none | some '"' => some i | some '\\' => txt s (i + 2) | _ => txt s (i + 1)
/-- a text that begins and ends with `+`, but for blanks -/
def plus (s : Array Char) (a b : Nat) : Bool :=
  let t := (String.mk (s.toList.take (b + 1) |>.drop a)).trim; t.length > 1 && t.startsWith "+" && t.endsWith "+"
partial def set (s : Array Char) (i d : Nat) : Option Nat := match s[i]? with
  | none | some '\n' | some '\\' | some '#' | some ':' | some ';' => none
  | some '}' => if d = 0 then some i else set s (i + 1) (d - 1)
  | some '{' => set s (i + 1) (d + 1)
  | some '"' => do let e ← txt s (i + 1); if plus s (i + 1) (e - 1) then none else set s (e + 1) d
  | _ => set s (i + 1) d
/-- `??` and blanks before `i` -/
partial def orElse (s : Array Char) (i : Nat) : Bool := if i < 1 then false else if s[i]? == some ' ' then orElse s (i - 1) else s[i]? == some '?' && s[i-1]? == some '?'
/-- one word before `i`, after `(` or `,` -/
def named (s : Array Char) (i : Nat) : Bool :=
  let l := (s.toList.take i).reverse; let w := l.takeWhile fun c => word c && c != '('
  let r := (l.drop w.length).dropWhile (· == ' ')
  !w.isEmpty && !(w.getLastD '0').isDigit && (match r with | '(' :: _ | ',' :: _ => true | _ => false)
partial def far (s : Array Char) (i d : Nat) (q : Bool) : Option Nat := match s[i]? with
  | none | some '\n' | some '\\' | some '#' | some ';' => none
  | some '}' => if d = 0 && q then some i else none
  | some '{' => if d = 0 then none else do far s ((← set s (i + 1) 0) + 1) d true
  | some '"' => if d > 0 || orElse s (i - 1) then do let e ← txt s (i + 1); if plus s (i + 1) (e - 1) then none else far s (e + 1) d true else none
  | some c => if c == '(' || c == '[' then far s (i + 1) (d + 1) q
    else if c == ')' || c == ']' then (if d = 0 then none else far s (i + 1) (d - 1) q)
    else far s (i + 1) d (q || c == ':' && d > 0 && named s i)
/-- the end of a value in the braces at `j` that has a text, a set or a name of an argument in it -/
def wide (s : Array Char) (j : Nat) : Option Nat := match s[j+1]? with
  | some '"' => do let e ← txt s (j + 2)
                   if s[e+1]? != some '.' || !((s[e+2]?.getD ' ').toNat ≥ 97) || plus s (j + 2) (e - 1) then none else far s (e + 1) 0 true
  | some c => if word c || c == '[' then far s (j + 1) 0 false else none
  | none => none
/-- the `:` of a format, outside brackets and texts -/
partial def colon (s : Array Char) (i : Nat) (d : Int) : Option Nat := match s[i]? with
  | none => none
  | some ':' => if d = 0 then some i else colon s (i + 1) d
  | some '"' => do colon s ((← txt s (i + 1)) + 1) d
  | some c => colon s (i + 1) (if c == '(' || c == '[' then d + 1 else if c == ')' || c == ']' then d - 1 else d)
partial def bad (s : Array Char) (i : Nat) : Bool := match s[i]? with
  | none => false
  | some '\'' => if s[i+2]? == some '\'' && s[i+1]?.any (fun c => c.toNat ≥ 32 && !"\"#'\\".contains c) then bad s (i + 3) else true
  | some '@' => if i > 0 && s[i-1]? == some ' ' && s[i+1]? == some ' ' then bad s (i + 1) else true
  | some c => ":\"\n{}\\;#$`".contains c || bad s (i + 1)
def fmtTail (l : List Char) : Bool := l.all fun c => c.isDigit || ".xXbodfs".contains c
def fmt (l : List Char) : Bool := match l with
  | [] => false
  | c :: r => (("><^.0".contains c) && !r.isEmpty && fmtTail r) || (match r with | d :: t => "><^".contains d && !t.isEmpty && fmtTail t | _ => false) || ("xXbodfs".contains (l.getLastD ' ') && fmtTail l)
/-- whether what stands between two braces is a value; a format after `:` is given too -/
def valid (x : List Char) : Option (List Char × Option String) :=
  let t := String.mk x
  match x with
  | [] => none
  | c :: _ =>
    if ["return ", "var ", "const ", "function", "if(", "for(", "while("].any t.startsWith || !(c.isAlphanum || c == '(' || c == '[') then none else
    let s := x.toArray
    match colon s 0 0 with
    | none => if bad s 0 then none else some (x, none)
    | some k => if k > 0 && !bad (x.take k).toArray 0 && fmt (x.drop (k + 1)) then some (x.take k, some (String.mk (x.drop (k + 1)))) else none
end Hole
/-- A text in its parts: what is written, and the value in braces that follows it, with its format. Two braces are one brace and no value; `depth` is 1 for a brace that is
only a brace, 1000 for two. -/
partial def holes (s : Array Char) (i depth : Nat) (a : String) (l : List (String × Option (String × Option String))) : List (String × Option (String × Option String)) :=
  match s[i]? with
  | none => l ++ [(a, none)]
  | some '\\' => match s[i+1]? with | some c => holes s (i + 2) depth ((a.push '\\').push c) l | none => l ++ [(a.push '\\', none)]
  | some '{' =>
    if s[i+1]? == some '{' then holes s (i + 2) (depth + 1000) (a ++ "\\{") l else
    let a' := if i > 0 && s[i-1]? == some '$' && (i < 2 || s[i-2]? != some '\\') then a.dropRight 1 else a
    let parts (x : List Char) : String × Option String := match Hole.colon x.toArray 0 0 with | some k => (String.mk (x.take k), some (String.mk (x.drop (k + 1)))) | none => (String.mk x, none)
    match Hole.wide s i with
    | some q => holes s (q + 1) depth "" (l ++ [(a', some (parts ((s.toList.take q).drop (i + 1))))])
    | none =>
      let rec close (j : Nat) : Option Nat := match s[j]? with | none => none | some '\\' => close (j + 2) | some '}' => some j | _ => close (j + 1)
      match close (i + 1) with
      | some j =>
        if i ≥ 2 && s[i-2]? == some '/' && s[i-1]? == some ' ' && j + 1 == s.size then holes s (i + 1) (depth + 1) (a ++ "\\{") l else
        match Hole.valid ((s.toList.take j).drop (i + 1)) with
        | some (x, f) => holes s (j + 1) depth "" (l ++ [(a', some (String.mk x, f))])
        | none => holes s (i + 1) (depth + 1) (a ++ "\\{") l
      | none => holes s (i + 1) (depth + 1) (a ++ "\\{") l
  | some '}' =>
    let two := s[i+1]? == some '}'
    if depth ≥ 1000 && two then holes s (i + 2) (depth - 1000) (a ++ "\\}") l
    else if depth % 1000 > 0 then holes s (i + 1) (depth - 1) (a ++ "\\}") l
    else holes s (if two then i + 2 else i + 1) depth (a ++ "\\}") l
  | some c => holes s (i + 1) depth (a.push c) l
/-- The same for a text that has no brace in it, at once. -/
def inText (s : List Char) : List (String × Option (String × Option String)) := if s.contains '{' || s.contains '}' then holes s.toArray 0 0 "" [] else [(String.mk s, none)]

/-- The bits of the `f64` that is nearest to `m * 10^k`, to the even one when two are as near. -/
def f64Bits (m : Nat) (k : Int) : Nat := Id.run do
  if m = 0 then return 0
  let n := if k ≥ 0 then m * 10 ^ k.natAbs else m
  let d := if k ≥ 0 then 1 else 10 ^ k.natAbs
  let up (x : Nat) (s : Int) : Nat := if s > 0 then x * 2 ^ s.natAbs else x
  let e : Int := (Nat.log2 n : Int) - Nat.log2 d
  let e := if up n (-e) ≥ up d e then e else e - 1
  let s := (if e < -1022 then -1022 else e) - 52
  let a := up n (-s); let b := up d s
  let q := a / b; let r := a % b
  let q := if 2 * r > b || (2 * r = b && q % 2 = 1) then q + 1 else q
  return if e < -1022 then q else (e + 1022).toNat * 2 ^ 52 + q

/-- What stands in the brackets of a pattern, as one word: a name, `_`, or a pattern again, that is written `Name(a, b)`, `Name`, `3`, `"x"`, `true`. -/
partial def patText : P String := do
  let t ← next
  if t.toNat?.isSome || t.startsWith "\"" || t == "true" || t == "false" || t == "_" then return t
  unless isName t do throw "a pattern inside a pattern, in another form"
  if (← peek) == "(" then
    let _ ← next
    let mut l := []
    while (← peek) ≠ ")" do
      l := l ++ [← patText]
      if (← peek) == "," then let _ ← next
    want ")"; return s!"{t}({", ".intercalate l})"
  return t
/-- Such a word is a name for what lies there, and no pattern. -/
def patPlain (x : String) : Bool := isName x && (x.get 0).isLower || x == "_" || (isName x && x.startsWith "_")
/-- A pattern that is a name of its own takes the value; the name of a constructor is no value. -/
def byName (p : String) : List String := if (p.get 0).isLower || p.startsWith "_" then [p] else []
/-- The names that a pattern gives. -/
def patVars (x : String) : List String := if patPlain x then [x] else (words x.toList "" #[]).toList.filter patPlain

mutual
partial def fields : P (List (String × E)) := do
  let mut l := []
  while (← peek) ≠ "}" do
    let f ← next
    unless isWord f do throw s!"the field '{f}'"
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
        xs := xs ++ [← patText]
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
  | "if" => let _ ← next; ifs
  | "let" =>
    let _ ← next; let v ← next
    -- `let _ w = e`: a name for what is not looked at
    if v == "_" && isName (← peek) then let _ ← next
    if v == "(" then
      -- `let (a, b) = e`: the parts `_0`, `_1` of a tuple
      let mut ns := []
      while (← peek) ≠ ")" do
        let n ← next
        unless isName n || n == "_" do throw "a let of '('"
        if (← peek) == ":" then let _ ← next; let _ ← type_
        ns := ns ++ [n]
        if (← peek) == "," then let _ ← next
      want ")"; want "="; let a ← expr; want "in"; let b ← expr
      let t := "__tup_" ++ "_".intercalate ns
      return .let_ t a (((ns.zip (List.range ns.length)).filter (·.1 ≠ "_")).foldr (fun (n, i) b => .let_ n (.field (.var t) s!"_{i}") b) b)
    unless isName v do throw s!"a let of '{v}'"
    if (← peek) == ":" then let _ ← next; let _ ← type_
    want "="; let a ← expr; want "in"; return .let_ v a (← expr)
  | "match" => let _ ← next; let e ← orE; return .mtch e (← arms)
  | "__nfn" =>
    let _ ← next; let n ← next; want "("
    let mut ps := []
    while (← peek) ≠ ")" do
      ps := ps ++ [← next]
      if (← peek) == "," then let _ ← next
    want ")"; let b ← expr; want "in"
    return .call s!"@nfn:{n}:{",".intercalate ps}" [b, ← expr]
  | _ =>
    let mut a ← orE
    while (← peek) == "catch" do
      -- `a catch |e| b`, `a catch b`
      let _ ← next
      let b ← if (← peek) == "|" then do
          let _ ← next; let n ← next; want "|"
          pure (E.let_ n (.call "__lume_errof" [.var "_qa_"]) (← expr))
        else orE
      a := orElse_ a b
    return a
/-- What comes after `if`: `c then a else b`, or with braces `c { a } elif d { b } else { c }`. -/
partial def ifs : P E := do
  let c ← expr
  if (← peek) == "{" then
    let _ ← next; let a ← steps
    match ← next with
    | "elif" => return .ite c a (← ifs)
    | "else" => want "{"; return .ite c a (← steps)
    | t => throw s!"expected 'else', found '{t}'"
  want "then"; let a ← expr; want "else"; return .ite c a (← expr)
partial def clauses (e : E) : P E := do
  if (← peek) == "if" then let _ ← next; let c ← expr; return .ite c (← clauses e) (.var "_cacc_")
  if (← peek) ≠ "for" then return e
  let _ ← next; let mut v ← next; let mut ids := []
  if v == "(" then
    while (← peek) ≠ ")" do
      ids := ids ++ [← next]
      if (← peek) == "," then let _ ← next
    want ")"; v := "_ctup_"
  want "in"
  let a ← sumE
  let mut to := none
  if (← peek) == "." then
    let _ ← next; want "."
    let one := (← peek) == "="
    if one then let _ ← next
    let b ← sumE
    to := some (if one then .bin "+" b (.num 1) else b)
  if (← peek) == "step" then throw "a step"
  let b ← clauses e
  let b := ((ids.zip (List.range ids.length)).filter (·.1 ≠ "_")).foldr (fun (n, i) b => E.let_ n (.field (.var v) s!"_{i}") b) b
  match to with
  | some z => return .call s!"@for:{v}" [a, z, .var "_cacc_", b]
  | none => return .call s!"@forl:{v}" [.call "__lume_iter" [a], .var "_cacc_", b]
partial def orElse_ (a b : E) : E := .let_ "_qa_" a (.ite (.call "__lume_bad" [.var "_qa_"]) b (.call "__lume_val" [.var "_qa_"]))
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
  let a ← if ["==", "!=", "<", "<=", ">", ">="].contains o then do let _ ← next; pure (E.bin o a (← sumE)) else pure a
  if (← get).take 2 == ["?", "?"] then let _ ← next; let _ ← next; return orElse_ a (← notE)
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
    -- `x..y` is a range, and `x ** y` a power
    if (← get).take 2 == [".", "."] then break
    if (← peek) == "as" && (← get).getD 1 "" == "char" then let _ ← next; let _ ← next; a := .call "__lume_char" [a]; continue
    if (← get).take 2 == ["*", "*"] then let _ ← next; let _ ← next; a := .call "__lume_pow" [a, ← atom]; continue
    if (← peek) == "." then
      let _ ← next; let f ← next
      unless isWord f do throw s!"not read: '.{f}'"
      if (← peek) == "(" then
        -- `x.f(a)`: `f` of `x` and `a`; which one is meant is said in `tier`
        let _ ← next
        let mut l := [a]
        while (← peek) ≠ ")" do
          l := l ++ [← expr]
          if (← peek) == "," then let _ ← next
        want ")"
        a := .call ("." ++ f) l
      else a := .field a f
    else if (← peek) == "?" && (← get).take 2 != ["?", "?"] then let _ ← next; a := .call "@try" [a]
    else if (← peek) == "(" && (match a with | .field _ _ | .call _ _ | .var _ => true | _ => false) then
      -- `(x.f)(a)`: a function in a value
      let _ ← next
      let mut l := [a]
      while (← peek) ≠ ")" do
        l := l ++ [← expr]
        if (← peek) == "," then let _ ← next
      want ")"
      a := .call "@apply" l
    else if (← peek) == "[" then
      -- `x[i]`: what lies at a place, asked of the runtime
      let _ ← next; let i ← expr
      if (← get).take 2 == [".", "."] then
        let _ ← next; let _ ← next; let j ← expr; want "]"
        a := .call "__lume_slice" [a, i, j, .num 0]
      else
        if (← peek) ≠ "]" then throw "a piece in brackets"
        let _ ← next
        a := .call "lidx" [a, i]
    else break
  return a
/-- `{ let a = e; f(a); a }` -/
partial def steps : P E := do
  if (← peek) == "let" then
    let _ ← next; let v ← next
    unless isName v do throw s!"a let of '{v}'"
    if (← peek) == ":" then let _ ← next; let _ ← type_
    want "="; let a ← expr; want ";"; return .let_ v a (← steps)
  let a ← expr
  if (← peek) == ";" then let _ ← next; return .let_ "_" a (← steps)
  want "}"; return a
/-- `1e9`, `2.5e-3`: a number with an exponent is an `f64`, and `lumec` writes the 64 bits of it. -/
partial def scientific (t : String) : P (Option E) := do
  let st ← get
  let mut m := t; let mut e := ""; let mut scale := 0
  let cut (s : String) : String × Option String := match s.splitOn "e" with | [a, b] => (a, some b) | _ => match s.splitOn "E" with | [a, b] => (a, some b) | _ => (s, none)
  let mut x : Option String := none
  let (a, b) := cut t
  if b.isSome then m := a; x := b
  else if (← peek) == "." then
    let _ ← next; let f ← next
    let (a, b) := cut f
    if b.isSome then m := m ++ a; scale := a.length; x := b
  let some r := x | set st; return none
  if !m.all (·.isDigit) || m.isEmpty then set st; return none
  let mut neg := false
  if r.isEmpty then
    let s ← next
    if s != "-" && s != "+" then set st; return none
    neg := s == "-"; e ← next
  else e := r
  let (some digits, some power) := (m.toNat?, e.toNat?) | set st; return none
  let k : Int := (if neg then -(power : Int) else power) - scale
  return some (.call "f64_from_bits" [.num (f64Bits digits k)])
partial def head : P E := do
  let t ← next
  if t == "(" then
    let a ← expr
    if (← peek) == "," then
      let mut l := [a]
      while (← peek) == "," do
        let _ ← next
        if (← peek) ≠ ")" then l := l ++ [← expr]
      want ")"; return .rec_ ((l.zip (List.range l.length)).map fun (e, i) => (s!"_{i}", e))
    want ")"; return a
  if t == "-" then return .bin "neg" (.num 0) (← atom)
  -- `own e` is `e`: it says that nobody else has it
  if t == "own" then
    let n ← peek
    if isName n || n == "(" || n == "[" || n == "{" || n.startsWith "\"" then return ← head
  if t == "unsafe" then return ← atom
  if t == "fail" && !["(", ")", ",", "\n", ".", "==", "!=", "then", "else", "+", "=>", "]", "}"].contains (← peek) then return .call "@fail" [← expr]
  -- `Some(y) => return y`: at the end of a function it is the value
  if t == "return" && !["(", ")", ",", "\n", ".", "==", "!=", "then", "else", "+", "=>", "]", "}", "="].contains (← peek) then return .call "@return" [← expr]
  if (t.get 0).isDigit && !t.startsWith "0x" then if let some e ← scientific t then return e
  if t == "true" then return .tru true
  if t == "false" then return .tru false
  if let some n := t.toNat? then
    if (← peek) == "." && (← get).take 2 != [".", "."] then
      let st ← get
      let _ ← next; let f ← next
      -- `1.25` is 125 with a scale of 2
      if f.all (·.isDigit) && !f.isEmpty then return .rec_ [("coefficient", .num ((t ++ f).toNat?.getD 0)), ("precision", .num 0), ("scale", .num f.length)]
      set st; throw "a number with a point"
    return .num n
  if t.startsWith "\"" then
    match inText ((t.drop 1).dropRight 1).toList with
    | [(a, none)] => return .str ("\"" ++ a ++ "\"")
    | l =>
      -- `"a {x} b"` is `"a " + text of x + " b"`
      let mut e : Option E := none
      let put (e : Option E) (a : E) : Option E := match e with | none => some a | some e => some (.bin "+" e a)
      for (a, x) in l do
        if a != "" || e.isNone then e := put e (.str ("\"" ++ a ++ "\""))
        if let some (x, f) := x then
          let st ← get
          set (words x.toList "" #[]).toList
          let v ← expr
          unless (← get).isEmpty do throw "a text with a value in it, in another form"
          set st
          e := put e (match f with | none => .call "__lume_text" [v] | some f => .call "__lume_fmt" [v, .str s!"\"{f}\""])
      return e.getD (.str t)
  if t == "if" || t == "let" || t == "match" then modify (t :: ·); return ← expr
  if t == "fn" || t == "|" then
    -- a function made here: `fn(a, b) => e`, `|a| e`. It is `@fn:a,b` with its body, until `lift` puts it beside the others
    let stop := if t == "fn" then ")" else "|"
    if t == "fn" then want "("
    let mut ps := []
    while (← peek) ≠ stop do
      let mut p ← next
      if p == "own" || p == "mut" then p ← next
      unless isName p do throw s!"the parameter '{p}'"
      if (← peek) == ":" then let _ ← next; let _ ← type_
      ps := ps ++ [p]
      if (← peek) == "," then let _ ← next
    want stop
    if (← peek) == "->" then let _ ← next; let _ ← type_
    if t == "fn" && (← peek) == "=" then let _ ← next
    else if t == "fn" then want "=>"
    return .call ("@fn:" ++ ",".intercalate ps) [← expr]
  if (t.startsWith "0x" || t.startsWith "0X") && t.length > 2 then
    -- a number to the base of 16
    let mut n := 0
    for c in (t.drop 2).toList do
      if c == '_' then continue
      let d := if c.isDigit then c.toNat - 48 else c.toLower.toNat - 87
      if d > 15 then throw s!"not read: '{t}'"
      n := n * 16 + d
    return .num n
  if t == "[" then
    let mut l := []
    while (← peek) ≠ "]" do
      l := l ++ [← expr]
      -- `[e for x in xs if c]`: the list is made from its end, and turned
      if l.length == 1 && (← peek) == "for" then
        let e := l.headD (.num 0)
        let b ← clauses (.call "Cons" [e, .var "_cacc_"])
        want "]"; return .call "__lume_rev" [.let_ "_cacc_" (.var "Nil") b, .var "Nil"]
      if (← peek) == "," then let _ ← next
    want "]"; return .list l
  if t == "{" then
    -- `{}` is a map with nothing in it
    if (← peek) == "}" then let _ ← next; return .call "LumeMap" [.var "LumeLeaf", .var "LumeLeaf", .num 0, .num 0]
    let st ← get
    let f ← next
    if (← peek) == ":" then set st; return .rec_ (← fields)
    set st
    if f == "let" then return ← steps
    let e ← expr
    unless ["|", "with"].contains (← peek) do throw s!"not read: '\{{f}'"
    let _ ← next
    return .upd e (← fields)
  unless isName t do throw s!"not read: '{t}'"
  -- `chan[int](4)`, `chan[int](capacity: 4)`: the type is given as a text
  if t == "chan" && (← peek) == "[" then
    let _ ← next
    let mut d := 0; let mut ty := ""
    for _ in [0:200] do
      let w ← next
      if w == "]" && d == 0 then break
      if w == "[" || w == "(" then d := d + 1
      if w == "]" || w == ")" then d := d - 1
      ty := ty ++ w ++ (if w == "," then " " else "")
    want "("
    let mut l : List E := []
    while (← peek) ≠ ")" do
      if (← peek) == "capacity" then let _ ← next; want ":"
      l := l ++ [← expr]
      if (← peek) == "," then let _ ← next
    want ")"
    return .call "__lume_p_chan" (.str s!"\"{ty}\"" :: (if l.isEmpty then [.num 0] else l))
  if (t.get 0).isUpper && (← peek) == "{" && ((← get).getD 2 "") == ":" then let _ ← next; return .rec_ (← fields)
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
      -- `f(x, b: y)`: a thing given by the name of its parameter (`placed`)
      let st ← get
      let f ← next
      if isName f && (← peek) == ":" then
        want ":"; l := l ++ [.call s!"@named:{f}" [← expr]]
      else
        set st
        l := l ++ [← expr]
      if (← peek) == "," then let _ ← next
    want ")"; return .call t l
  return .var t
end

/-- What is given by name, put where its parameter stands; what is not given is as the function says. Of a type of the program it is a record. -/
partial def placed (fs : List Fun) (records : List String) : E → Except String E
  | .call f l => do
    let l ← l.mapM (placed fs records)
    let name (e : E) : Option (String × E) := match e with | .call g [x] => if g.startsWith "@named:" then some (g.drop 7, x) else none | _ => none
    if l.all (name · |>.isNone) then
      if let some g := fs.find? (·.name == f) then if (match g.defaults.getLast? with | some (some (.call "@rest" [])) => true | _ => false) && l.length + 1 ≥ g.params.length then
        return .call f (l.take (g.params.length - 1) ++ [.list (l.drop (g.params.length - 1))])
      -- what is not given at the end is as the function says
      if let some g := fs.find? (·.name == f) then
        let ds := g.defaults.drop l.length
        if l.length < g.params.length && g.defaults.length == g.params.length && ds.all (·.isSome) then return .call f (l ++ ds.filterMap id)
      return .call f l
    if records.contains f then
      if l.any (name · |>.isNone) then throw s!"a record with a part that has no name, {f}"
      return .rec_ (l.filterMap name)
    let some g := fs.find? (·.name == f) | throw s!"things given by name to {f}"
    let first := l.takeWhile (name · |>.isNone); let rest := l.drop first.length
    if rest.any (name · |>.isNone) then throw s!"a thing given after one with a name, {f}"
    let by_ := rest.filterMap name
    if by_.any fun (n, _) => !(g.params.drop first.length).contains n then throw s!"a name that {f} does not have"
    let more ← ((g.params.zip (List.range g.params.length)).drop first.length).mapM fun (p, i) => match by_.lookup p with
      | some e => pure e
      | none => match (g.defaults[i]?).join with | some d => pure d | none => throw s!"{f} is not given {p}"
    return .call f (first ++ more)
  | .bin o a b => return .bin o (← placed fs records a) (← placed fs records b)
  | .not a => return .not (← placed fs records a)
  | .field a f => return .field (← placed fs records a) f
  | .ite a b c => return .ite (← placed fs records a) (← placed fs records b) (← placed fs records c)
  | .let_ v a b => return .let_ v (← placed fs records a) (← placed fs records b)
  | .list l => return .list (← l.mapM (placed fs records))
  | .rec_ l => return .rec_ (← l.mapM fun (f, e) => return (f, ← placed fs records e))
  | .upd e l => return .upd (← placed fs records e) (← l.mapM fun (f, e) => return (f, ← placed fs records e))
  | .mtch e l => return .mtch (← placed fs records e) (← l.mapM fun (p, xs, b) => return (p, xs, ← placed fs records b))
  | e => return e

/-- The value that a function that answers `T ! E` or `T?` gives back is put into `Ok` or `Some`; what `fail` gives is an `Err`. `e?` is worked out in a step before what it
    stands in, and an error of it is what the function gives back. -/
partial def leaves (ok : String) : E → Except String E
  | .let_ v a b => do
    let (ps, a) ← steps_ a
    return wrap ps (.let_ v a (← leaves ok b))
  | .ite c a b => do
    let (ps, c) ← steps_ c
    return wrap ps (.ite c (← leaves ok a) (← leaves ok b))
  | .mtch e l => do
    let (ps, e) ← steps_ e
    return wrap ps (.mtch e (← l.mapM fun (p, xs, b) => return (p, xs, ← leaves ok b)))
  | .call "@fail" [e] => return .call "Err" [← plain_ e]
  | .call "@return" [e] => leaves ok e
  | .call "ctfail" l => return .call "ctfail" l
  | e => do let (ps, e) ← steps_ e; return wrap ps (.call ok [e])
where
  wrap (ps : List (String × E × Bool)) (e : E) : E := ps.foldr (fun (n, a, t) e =>
    if t then .let_ n a (.ite (.call "__lume_bad" [.var n]) (.var n) (.let_ n (.call "__lume_val" [.var n]) e)) else .let_ n a e) e
  tries : E → Bool
    | .call f l => f == "@try" || f == "@fail" || f == "@return" || (!f.startsWith "@fn:" && l.any tries)
    | .bin _ a b | .let_ _ a b => tries a || tries b
    | .ite a b c => tries a || tries b || tries c
    | .not a | .field a _ => tries a
    | .list l => l.any tries
    | .rec_ l => l.any fun (_, e) => tries e
    | .upd e l => tries e || l.any fun (_, e) => tries e
    | .mtch e l => tries e || l.any fun (_, _, e) => tries e
    | _ => false
  plain_ (e : E) : Except String E := if tries e then throw "a `?` in a place of another kind" else return e
  /-- what is worked out before, each with a name and whether it may leave the function, and what is left -/
  steps_ (e : E) : Except String (List (String × E × Bool) × E) := do
    let (ps, e) ← go e |>.run []
    return (e, ps)
  go (e : E) : StateT (List (String × E × Bool)) (Except String) E := do
    if !tries e then return e
    match e with
    | .call "@try" [a] =>
      let a ← go a
      let n := s!"_try{(← get).length}_"
      modify (· ++ [(n, a, true)]); return .var n
    | .call f l => if f.startsWith "@" && f != "@apply" then throw "a `?` in a place of another kind" else return .call f (← many l)
    | .bin o a b => do
      if (o == "and" || o == "or") && tries b then throw "a `?` in a place of another kind"
      match ← many [a, b] with | [a, b] => return .bin o a b | _ => throw "?"
    | .not a => return .not (← go a)
    | .field a f => return .field (← go a) f
    | .list l => return .list (← many l)
    | .rec_ l => return .rec_ ((l.map (·.1)).zip (← many (l.map (·.2))))
    | _ => throw "a `?` in a place of another kind"
  many : List E → StateT (List (String × E × Bool)) (Except String) (List E)
    | [] => return []
    | a :: r => do
      let a ← go a
      let atom := match a with | .var _ | .num _ | .str _ | .tru _ => true | _ => false
      if r.any tries && !atom then
        let n := s!"_try{(← get).length}_"
        modify (· ++ [(n, a, false)]); return .var n :: (← many r)
      return a :: (← many r)

/-- `fn name(a: int, ..) -> int  requires ..  ensures ..  = body` -/
def fun_ : P Fun := do
  let law := (← peek) == "law"
  let _ ← next; let n ← next
  -- `fn f[T, U](`: the kinds of value it is written for say nothing of the value
  if (← peek) == "[" then
    while (← peek) ≠ "]" && (← peek) ≠ "\n" do let _ ← next
    want "]"
  want "("
  let mut ps := []; let mut ts := []; let mut ds := []; let mut own := []
  while (← peek) ≠ ")" do
    let mut p ← next
    if p == "own" then own := own ++ [← peek]
    if p == "own" || p == "mut" then p ← next
    unless isName p do throw s!"the parameter '{p}'"
    -- with no type written it is `?`
    -- `args: ...any`: all that is given from here on, as a list
    let mut rest := false
    if (← peek) == ":" then
      let st ← get
      let _ ← next
      if (← peek).startsWith "." then
        rest := true
        while (← peek).startsWith "." do let _ ← next
      else set st
    let t ← if rest then (do let _ ← type_; pure (Ty.mk "list" [.mk "?" []])) else if (← peek) == ":" then let _ ← next; type_ else pure (.mk "?" [])
    let d ← if rest then pure (some (E.call "@rest" [])) else if (← peek) == "=" then let _ ← next; some <$> expr else pure none
    ps := ps ++ [p]; ts := ts ++ [t]; ds := ds ++ [d]
    if (← peek) == "," then let _ ← next
  want ")"
  let mut ret : Ty := .mk "?" []
  let mut ok := ""
  if (← peek) == "->" then
    let _ ← next
    ret ← type1
    if (← peek) == "?" then let _ ← next; ret := .mk "?" []; ok := "__lume_some"
    if (← peek) == "!" then let _ ← next; let _ ← type_; ret := .mk "?" []; ok := "__lume_ok"
  if (← peek) == "/" then
    let _ ← next
    let e ← next
    -- which effects a function says it has is not looked at: what it does is
    if e == "{" then while (← next) ≠ "}" do if (← peek) == "\n" then throw "effects"
  let mut req := []; let mut ens := []
  while ["requires", "ensures", "measure"].contains (← peek) do
    let w ← next; let e ← expr
    if w == "requires" then req := req ++ [e] else if w == "ensures" then ens := ens ++ [e]
  -- a body in braces has no `=`
  let b ← if (← peek) == "{" then do let _ ← next; steps else do want "="; expr
  let t ← peek
  if t ≠ "\n" then throw s!"more after the body: '{t}'"
  let b ← if ok.isEmpty then pure b else match leaves ok b with | .ok b => pure b | .error e => throw e
  return { name := n, params := ps, types := ts, defaults := ds, ret, body := b, req, ens, law, own }

/-- Whether a line has a `then` of its own: not one that stands in brackets. -/
def hasThen (t : String) : Bool := Id.run do
  let mut d : Int := 0; let mut q := false; let mut out := ""
  for c in t.toList do
    if c == '"' then q := !q
    if q then continue
    if "([{".contains c then d := d + 1
    if ")]}".contains c then d := d - 1
    if d == 0 then out := out.push c
  return (out.splitOn " then").length > 1

/-- where the first ` w ` stands in no brackets and in no text -/
def cut (t w : String) : Option (String × String) := Id.run do
  let ps := t.splitOn w
  if ps.length < 2 then return none
  let mut d : Int := 0; let mut q := false; let mut esc := false
  for i in [0:ps.length - 1] do
    for c in (if i == 0 then ps[0]! else w ++ ps[i]!).toList do
      if c == '"' && !esc then q := !q
      esc := c == '\\' && !esc
      if !q then
        if "([{".contains c then d := d + 1
        if ")]}".contains c then d := d - 1
    if d == 0 && !q then return some (w.intercalate (ps.take (i + 1)), w.intercalate (ps.drop (i + 1)))
  return none
/-- a `let` with no `in` of its own; `[e for x in xs]` has one that is not of the `let` -/
def bareLet (t : String) : Bool :=
  -- `let f = fn(x) => let y = a in b`: the `in` is of the `let` inside
  let inside := match t.splitOn " = " with
    | _ :: v :: _ => (v.startsWith "fn(" || v.startsWith "if " && (v.splitOn " fn(").length > 1) && ((" " ++ t).splitOn " let ").length + ((t.splitOn "(let ").length - 1) > (t.splitOn " in ").length - ((t.splitOn " for ").length - 1)
    | _ => false
  t.startsWith "let " && !(t.endsWith " in" || ((cut t " in ").isSome && !inside))

/-- What stands on lines further in, as one expression: `let`s, `if`s with their blocks, `return`s, and a value at the end. `none` for what is written in another way. -/
partial def block (ls : List (Nat × String)) : Option String := do
  let (base, _) ← ls.head?
  -- each line of this depth with the ones that are further in
  let rec parts : List (Nat × String) → List (String × List (Nat × String))
    | [] => []
    | (_, t) :: r => (t, r.takeWhile (·.1 > base)) :: parts (r.dropWhile (·.1 > base))
  if ls.any (·.1 < base) then none
  go (parts ls)
where
  has (t w : String) : Bool := (t.splitOn w).length > 1
  /-- a condition on its own line: `if c`, with the block below it -/
  isIf (t : String) (kids : List (Nat × String)) : Bool := (t.startsWith "if " || t.startsWith "elif " || t.startsWith "else if ") && !hasThen t && !kids.isEmpty
  returns (ls : List (Nat × String)) : Bool := match ls.head? with
    | none => false
    | some (b, _) => match (ls.filter (·.1 == b)).getLast? with | some (_, t) => t.startsWith "return " || t.startsWith "fail " | none => false
  /-- `if` with its `elif`s and its `else`: the conditions with their blocks, the block of the `else`, and what comes after -/
  chain (t : String) (kids : List (Nat × String)) (r : List (String × List (Nat × String))) :
      List (String × List (Nat × String)) × Option (List (Nat × String)) × List (String × List (Nat × String)) :=
    let c := (if t.startsWith "elif " then t.drop 5 else if t.startsWith "else if " then t.drop 8 else t.drop 3).trim
    match r with
    | ("else", k) :: r => ([(c, kids)], some k, r)
    | (u, k) :: r => if (u.startsWith "elif " || u.startsWith "else if ") && isIf u k then let (l, e, r) := chain u k r; ((c, kids) :: l, e, r) else ([(c, kids)], none, (u, k) :: r)
    | [] => ([(c, kids)], none, [])
  value (t : String) (kids : List (Nat × String)) : Option String :=
    if kids.isEmpty then some t
    else if t == "do" then (block kids).map fun b => s!"({b})"
    else if t.startsWith "match " || has t " match " then do
      -- the arms: `P => e`, or `P =>` with a block
      let (b, _) ← kids.head?
      let rec arms : List (Nat × String) → Option (List String)
        | [] => some []
        | (_, u) :: r => do
          let k := r.takeWhile (·.1 > b)
          let rest ← arms (r.dropWhile (·.1 > b))
          if k.isEmpty then return u :: rest
          if u.endsWith "=>" then return s!"{u} ({← block k})" :: rest
          return s!"{u} {" ".intercalate (k.map (·.2))}" :: rest
      return s!"({t} {" ".intercalate (← arms kids)})"
    else (join kids).map fun s => s!"{t} {s}"
  /-- lines of one expression; where a part of it has steps of its own, that part is a block -/
  join : List (Nat × String) → Option String
    | [] => some ""
    | (n, t) :: r => do
      let k := r.takeWhile (·.1 > n); let rest ← join (r.dropWhile (·.1 > n))
      let steps := k.any fun (_, u) => bareLet u
      let s ← if steps && (t.endsWith " then" || t.endsWith "else" || t.endsWith "=>") then (block k).map fun b => s!"({b})" else join k
      return s!"{t} {s} {rest}"
  go : List (String × List (Nat × String)) → Option String
    | [] => none
    | (t, kids) :: r => do
      if t.startsWith "while " || t.startsWith "for " || t.startsWith "var " then none
      -- the `in` of a `let` before it, on a line of its own; and a line that is whole `let .. in`s
      if t == "in" && kids.isEmpty then return ← go r
      if t.startsWith "let " && t.endsWith " in" && kids.isEmpty && !r.isEmpty then return s!"{t} {← go r}"
      -- what is done at the end, whatever comes before it
      if t.startsWith "defer " && !r.isEmpty then return s!"let given_ = ({← go r}) in let _ = {← value (t.drop 6) kids} in given_"
      if t.startsWith "return " then return ← value (t.drop 7) kids
      if t.startsWith "fail " then return ← value t kids
      if isIf t kids then
        let (cs, e, r) := chain t kids r
        let any_ := cs.any fun (_, k) => returns k
        if r.isEmpty then
          let mut out ← block (← e)
          for (c, k) in cs.reverse do out := s!"if {c} then ({← block k}) else ({out})"
          return out
        let rest ← go r
        if any_ || (e.map returns).getD false then
          let after (k : List (Nat × String)) : Option String := do if returns k then block k else return s!"let _ = ({← block k}) in {rest}"
          let mut out ← (match e with | some k => after k | none => some rest)
          for (c, k) in cs.reverse do out := s!"if {c} then ({← after k}) else ({out})"
          return out
        let mut out ← (match e with | some k => block k | none => some "0")
        for (c, k) in cs.reverse do out := s!"if {c} then ({← block k}) else ({out})"
        return s!"let _ = ({out}) in {rest}"
      if bareLet t then
        let (l, v) ← match t.splitOn " = " with | l :: v :: vs => some (l, " = ".intercalate (v :: vs)) | [l] => if l.endsWith " =" then some (l.dropRight 2, "do") else none | _ => none
        if isIf v kids then
          let (cs, e, r) := chain v kids r
          let mut out ← block (← e)
          for (c, k) in cs.reverse do out := s!"if {c} then ({← block k}) else ({out})"
          return s!"{l} = ({out}) in {← go r}"
        return s!"{l} = {← value v kids} in {← go r}"
      -- `if c then a` with its `else` on the lines after it
      let (r, more) := if t.startsWith "if " && hasThen t then (r.dropWhile fun (u, _) => u.startsWith "else" || u.startsWith "elif", r.takeWhile fun (u, _) => u.startsWith "else" || u.startsWith "elif") else (r, [])
      -- `if c then a` as a line of its own, with no `else`
      let t := if t.startsWith "if " && hasThen t && more.isEmpty && kids.isEmpty && !r.isEmpty && !has t " else " then s!"({t} else 0)" else t
      let v ← if more.isEmpty then value t kids else do
        let parts ← ((t, kids) :: more).mapM fun (u, k) => do
          if k.isEmpty then return u
          if u.endsWith "then" || u.endsWith "else" then return s!"{u} ({← block k})"
          return s!"{u} {← join k}"
        some (" ".intercalate parts)
      if r.isEmpty then return v
      return s!"let _ = {v} in {← go r}"

/-! ## Steps
  Lines with `var`, `for`, `while`, `break`: `lumec` writes them as one expression (`s_low` in its parser), and so does this. A variable that changes is bound again under
  its name. A loop is a function that calls itself at its end; it takes the variables it changes, and answers them. A statement in which a way leaves it by `break`,
  `continue` or `return` answers a tuple: which way it was, what is returned, and the variables. -/
inductive Step where
  | let_ (p : String) (ids : List String) (var : Bool) (e : String)
  | asg (x e : String) | mut_ (x e : String) | ret (e : String) | brk | cnt | exp (e : String)
  | ife (c : String) (a b : List Step) | wh (c : String) (b : List Step)
  | for_ (ids : List String) (tup : Bool) (range : Option (String × String)) (l : String) (b : List Step)
  | letIf (p : String) (ids : List String) (var : Bool) (b : Step) | fail (e : String)
  | mat (e : String) (arms : List (String × List String × List Step))
  deriving Inhabited
namespace Step
/-- the first `e?` of a text, not one in a text of the source: what is before `e`, `e`, and what is after the `?` -/
def asked (t : String) : Option (String × String × String) := Id.run do
  let cs := t.toList.toArray; let mut q := false; let mut esc := false; let mut inQ : Array Bool := #[]; let mut at_ : Option Nat := none
  for c in cs do
    let was := q
    if c == '"' && !esc then q := !q
    esc := c == '\\' && !esc
    inQ := inQ.push (was || q)
    if c == '?' && !was && at_.isNone then at_ := some (inQ.size - 1)
  let some k := at_ | return none
  -- back over names, dots and what stands in brackets
  let mut i := k; let mut d : Int := 0
  for _ in [0:k] do
    let c := cs[i - 1]!
    if inQ[i - 1]! then i := i - 1; continue
    if ")]}".contains c then d := d + 1
    else if "([{".contains c then
      if d == 0 then break
      d := d - 1
    else if d == 0 && !(c.isAlphanum || c == '_' || c == '.') then break
    i := i - 1
  return some (String.mk (cs.toList.take i), String.mk ((cs.toList.take k).drop i), String.mk (cs.toList.drop (k + 1)))
def asks (t : String) : Bool := (asked t).isSome
def add (x : String) (xs : List String) := if xs.contains x then xs else x :: xs
def union (xs ys : List String) : List String := xs.foldl (fun ys h => add h ys) ys
def stops (e : String) : Bool := ["ctfail(", "panic(", "panic ", "os_exit("].any (e.startsWith ·)
mutual
/-- the names that a block gives a new value, in the order `lumec` has them -/
partial def asgd : List Step → List String
  | [] => []
  | .letIf _ ids _ b :: t => union (asg1 b) ((asgd t).filter (!ids.contains ·))
  | .let_ p ids v e :: t => union (asg1 (.let_ p ids v e)) ((asgd t).filter (!ids.contains ·))
  | h :: t => union (asg1 h) (asgd t)
partial def asg1 : Step → List String
  | .asg x _ | .mut_ x _ => [x]
  | .ife _ a b => union (asgd a) (asgd b)
  | .wh _ b => asgd b
  | .for_ ids _ _ _ b => (asgd b).filter (!ids.contains ·)
  | .mat _ arms => arms.foldr (fun (_, ids, b) r => union ((asgd b).filter (!ids.contains ·)) r) []
  | _ => []
/-- the ways out: 1 `break`, 2 `continue`, 4 `return` -/
partial def div (l : List Step) : Nat := l.foldl (fun n h => n ||| div1 h) 0
partial def div1 : Step → Nat
  | .brk => 1 | .cnt => 2 | .ret _ | .fail _ => 4
  | .let_ _ _ _ e | .asg _ e | .mut_ _ e | .exp e => if asks e then 4 else 0
  | .letIf _ _ _ b => div1 b
  | .ife c a b => (if asks c then 4 else 0) ||| div a ||| div b
  | .for_ _ _ _ l b => (if asks l then 4 else 0) ||| (div b &&& 4)
  | .wh _ b => div b &&& 4
  | .mat e arms => arms.foldl (fun n (_, _, b) => n ||| div b) (if asks e then 4 else 0)
partial def ends (l : List Step) : Bool := l.any ends1
partial def ends1 : Step → Bool
  | .brk | .cnt | .ret _ | .fail _ => true
  | .ife _ a b => ends a && ends b
  | .mat _ arms => arms.all fun (_, _, b) => ends b
  | .wh c b => c == "true" && div b % 2 == 0
  | .exp e => stops e
  | _ => false
end
def hasLet (l : List Step) : Bool := l.any fun | .let_ .. | .letIf .. => true | _ => false
structure Cx where
  fin : Option String := none
  brk : Option String := none
  cnt : Option String := none
  /-- 0: a `return` is the value; 1: it is told to the statement around; 2: there can be none -/
  rt : Nat := 0
  m : List String := []
  vars : List String := []
  /-- the function answers `T?` or `T ! E` -/
  tries : Bool := false
/-- the last value of each way goes to a name -/
partial def into (x : String) (l : List Step) : List Step := match l.getLast? with
  | none => []
  | some h => l.dropLast ++ [match h with
    | .exp e => if stops e then h else .asg x e
    | .ife c a b => .ife c (into x a) (into x b)
    | .mat e arms => .mat e (arms.map fun (p, ids, b) => (p, ids, into x b))
    | h => h]
abbrev M := StateT Nat Option
def fresh : M Nat := modifyGet fun n => (n, n + 1)
def codes (k : Nat) (v : String) (m : List String) : String :=
  "{" ++ ", ".intercalate (s!"_0: {k}" :: s!"_1: {v}" :: (m.zip (List.range m.length)).map fun (x, i) => s!"_{i + 2}: {x}") ++ "}"
def value : List String → String
  | [] => "0" | [x] => x
  | m => "{" ++ ", ".intercalate ((m.zip (List.range m.length)).map fun (x, i) => s!"_{i}: {x}") ++ "}"
def unpack (m : List String) (t : String) (i : Nat) (b : String) : String :=
  (m.zip (List.range m.length)).foldr (fun (x, j) b => s!"let {x} = {t}._{i + j} in {b}") b
def return_ (cx : Cx) (e : String) : M String := match cx.rt with | 0 => pure e | 1 => pure (codes 3 s!"({e})" cx.m) | _ => failure
mutual
partial def low (cx : Cx) : List Step → M String
  | [] => if cx.fin.isNone && cx.tries then failure else return cx.fin.getD "0"
  | h :: t => do
    -- `e?` in a statement that leaves in more than one way is not read
    let text := match h with | .let_ _ _ _ e | .asg _ e | .mut_ _ e | .exp e | .ret e | .fail e | .ife e _ _ | .mat e _ | .wh e _ => e | .for_ _ _ r l _ => (match r with | some (a, b) => a ++ b | none => l) | _ => ""
    if let .for_ ids tup none l b := h then
      if asks l then return ← low cx (.let_ "_fl" ["_fl"] false l :: .for_ ids tup none "_fl" b :: t)
    if cx.rt == 0 && cx.fin.isNone then
      if let some (a, e, b) := asked text then
        let x := s!"_tq{← fresh}"
        match h with
        | .ife _ p q => return s!"let {x} = {e}? in {← low cx (.ife (a ++ x ++ b) p q :: t)}"
        | .mat _ l => return s!"let {x} = {e}? in {← low cx (.mat (a ++ x ++ b) l :: t)}"
        | _ => pure ()
    if cx.rt == 1 then
      if let some (a, e, b) := asked text then
        -- a value that is an error, or none, leaves the loop with it
        let x := s!"_tq{← fresh}"; let new := a ++ x ++ b
        let h ← match h with
          | .let_ p i v _ => pure (Step.let_ p i v new) | .asg y _ => pure (.asg y new) | .mut_ y _ => pure (.mut_ y new) | .exp _ => pure (.exp new)
          | .ret _ => pure (.ret new) | .fail _ => pure (.fail new) | .ife _ a b => pure (.ife new a b) | .mat _ l => pure (.mat new l) | _ => failure
        return s!"let {x} = {e} in if __lume_bad({x}) then ({codes 3 x cx.m}) else (let {x} = __lume_val({x}) in {← low cx (h :: t)})"
    if asks text && (cx.rt != 0 || cx.fin.isSome || (match h with | .wh .. | .for_ .. => true | _ => false)) then failure
    let last := t.isEmpty
    match h with
    | .exp e =>
      if last && cx.fin.isNone || stops e then return e
      return s!"let _ = {e} in {← low cx t}"
    | .let_ p ids v e =>
      if ids.any cx.m.contains && cx.rt != 0 then failure
      let vars := cx.vars.filter (!ids.contains ·)
      return s!"let {p} = {e} in {← low { cx with vars := if v then ids ++ vars else vars } t}"
    | .asg x e => if cx.vars.contains x then return s!"let {x} = {e} in {← low cx t}" else failure
    | .mut_ x e => if cx.vars.contains x then return s!"let {x} = {e} in {← low cx t}" else
      if last && cx.fin.isNone then return e else return s!"let _ = {e} in {← low cx t}"
    | .ret e => return_ cx e
    | .fail e => if cx.rt == 0 then return s!"fail {e}" else return_ cx s!"Err({e})"
    | .letIf p ids v b =>
      if ids.any cx.m.contains && cx.rt != 0 then failure
      if div1 b == 0 && (asg1 b).isEmpty then
        let e ← low { rt := 2, vars := cx.vars } [b]
        let vars := cx.vars.filter (!ids.contains ·)
        return s!"let {p} = ({e}) in {← low { cx with vars := if v then ids ++ vars else vars } t}"
      let x := s!"_lv_{ids.headD ""}"
      return s!"let {x} = 0 in {← low { cx with vars := x :: cx.vars } (into x [b] ++ .let_ p ids v x :: t)}"
    | .brk => match cx.brk with | some s => return s | none => failure
    | .cnt => match cx.cnt with | some s => return s | none => failure
    | .ife c a b =>
      if last then
        if b.isEmpty && cx.fin.isNone && !ends a then return s!"if {c} then ({← low { cx with fin := some "0" } a}) else (0)"
        return s!"if {c} then ({← low cx a}) else ({← low cx b})"
      if ends a && !hasLet b then return s!"if {c} then ({← low cx a}) else ({← low cx (b ++ t)})"
      if ends b && !hasLet a then return s!"if {c} then ({← low cx (a ++ t)}) else ({← low cx b})"
      joined cx h t
    | .mat e arms => if last then matched cx e arms else joined cx h t
    | _ => joined cx h t
partial def matched (cx : Cx) (e : String) (arms : List (String × List String × List Step)) : M String := do
  let l ← arms.mapM fun (p, ids, b) => return s!"{p} => ({← low { cx with vars := cx.vars.filter (!ids.contains ·) } b})"
  return s!"(match {e} {" ".intercalate l})"
partial def joined (cx : Cx) (h : Step) (t : List Step) : M String := do
  let m := asg1 h; let d := div1 h; let id ← fresh
  let j := s!"_j{id}"
  if d == 0 then
    let e ← val { fin := some (value m), rt := 2, vars := cx.vars, m, tries := cx.tries } h
    let r ← low cx t
    match m with
    | [] => return s!"let _ = {e} in {r}"
    | [x] => return s!"let {x} = {e} in {r}"
    | _ => return s!"let {j} = {e} in {unpack m j 0 r}"
  let e ← val { fin := some (codes 0 "0" m), brk := some (codes 1 "0" m), cnt := some (codes 2 "0" m), rt := 1, vars := cx.vars, m, tries := cx.tries } h
  let mut z : Option String := none
  if !ends1 h then z := some (← low cx t)
  let way (k : Nat) (e : String) (z : Option String) : Option String := match z with | none => some e | some x => some s!"if {j}._0 == {k} then ({e}) else ({x})"
  if d &&& 4 != 0 then z := way 3 (← return_ cx s!"{j}._1") z
  if d &&& 1 != 0 then match cx.brk with | some s => z := way 1 s z | none => failure
  if d &&& 2 != 0 then match cx.cnt with | some s => z := way 2 s z | none => failure
  return s!"let {j} = {e} in {unpack m j 2 (z.getD "0")}"
/-- a statement with others after it, as a value -/
partial def val (cx : Cx) : Step → M String
  | .ife c a b => return s!"(if {c} then ({← low cx a}) else ({← low cx b}))"
  | .mat e arms => matched cx e arms
  | .wh c b => do
    let n := s!"_w{← fresh}"; let m := asgd b
    let again := s!"{n}({", ".intercalate m})"; let exit := cx.fin.getD "0"
    let b ← low { cx with fin := some again, brk := some exit, cnt := some again, m } b
    return s!"(__nfn {n} ({", ".intercalate m}) {if c == "true" then b else s!"if {c} then ({b}) else ({exit})"} in {again})"
  | .for_ ids tup range l b => do
    let k ← fresh; let n := s!"_f{k}"; let ix := s!"_ix{k}"; let en := s!"_en{k}"
    let m := (asgd b).filter (!ids.contains ·); let exit := cx.fin.getD "0"
    let call (xs : List String) := s!"{n}({", ".intercalate (xs ++ m)})"
    let again := if range.isSome then call [s!"{ix} + 1", en] else call [en]
    let b ← low { cx with fin := some again, brk := some exit, cnt := some again, m, vars := cx.vars.filter (!ids.contains ·) } b
    let v := if tup then s!"{ix}v" else ids.headD "_"
    let b := if tup then (ids.zip (List.range ids.length)).foldr (fun (x, i) b => if x == "_" then b else s!"let {x} = {v}._{i} in {b}") b else b
    match range with
    | some (lo, hi) => return s!"(__nfn {n} ({", ".intercalate (ix :: en :: m)}) if {ix} < {en} then (let {v} = {ix} in {b}) else ({exit}) in {call [lo, hi]})"
    | none => return s!"(__nfn {n} ({", ".intercalate (ix :: m)}) (match {ix} Nil => ({exit}) Cons({v}, {en}) => ({b})) in {call [s!"__lume_iter({l})"]})"
  | _ => failure
end

abbrev Lines := List (Nat × String)
def has (t w : String) : Bool := (t.splitOn w).length > 1
/-- the names in a pattern -/
def names (p : String) : List String := ((p.split fun c => !(c.isAlphanum || c == '_')).filter fun w => !w.isEmpty && ((w.get 0).isLower || (w.get 0 == '_' && w.length > 1)) && w != "if").eraseDups
partial def read (ls : Lines) : Option (List Step) := do
  if ls.isEmpty then return []
  let (base, _) ← ls.head?
  if ls.any (·.1 < base) then none
  let rec parts : Lines → List (String × Lines)
    | [] => []
    | (_, t) :: r => (t, r.takeWhile (·.1 > base)) :: parts (r.dropWhile (·.1 > base))
  go (parts ls)
where
  /-- an expression, with the lines of it that are further in -/
  whole (t : String) (k : Lines) : Option String := if has t ".pop()" || k.any (fun (_, u) => has u ".pop()" || u.startsWith "var ") then none else block.value t k
  isElse (t : String) : Bool := t.startsWith "elif " || t.startsWith "else if "
  cond (t : String) : String := (if t.startsWith "elif " then t.drop 5 else if t.startsWith "else if " then t.drop 8 else t.drop 3).trim
  /-- one line that stands after `then`, `else` or `=>` -/
  one (t : String) (k : Lines) : Option (List Step) := go [(t, k)]
  rest : List (String × Lines) → Option (List Step × List (String × Lines))
    | (t, k) :: r =>
      if isElse t && !has t " then " then do let a ← read k; let (b, r) ← rest r; return ([.ife (cond t) a b], r)
      else if t == "else" then do return (← read k, r)
      else if t.startsWith "else" then none
      else some ([], (t, k) :: r)
    | [] => some ([], [])
  go : List (String × Lines) → Option (List Step)
    | [] => some []
    | (t, k) :: r => do
      if (["defer ", "errdefer ", "guard ", "loop", "assert ", "fn ", "todo", "yield "].any (t.startsWith ·)) || has t ": for " || has t ": while " then none
      if t == "break" then return .brk :: (← go r)
      if t == "continue" then return .cnt :: (← go r)
      if t.startsWith "break " || t.startsWith "continue " then none
      if t == "return" then none
      if t.startsWith "fail " then return .fail (← whole (t.drop 5) k) :: (← go r)
      if t.startsWith "return " then return .ret (← whole (t.drop 7) k) :: (← go r)
      if t.startsWith "while " && !k.isEmpty then
        if r.head?.any (·.1 == "else") then none
        return .wh (t.drop 6).trim (← read k) :: (← go r)
      if t.startsWith "for " && !k.isEmpty then
        if r.head?.any (·.1 == "else") || has t " step " then none
        let (v, src) ← cut (t.drop 4) " in "
        let v := v.trim; let src := src.trim
        let tup := v.startsWith "("
        let ids := if tup then ((v.drop 1).dropRight 1).splitOn "," |>.map (·.trim) else [v]
        if ids.any fun i => i.any fun c => !(c.isAlphanum || c == '_') then none
        let range := match cut src ".." with
          | some (a, b) => if b.startsWith "=" then some (a, s!"{b.drop 1} + 1") else some (a, b)
          | none => none
        if let some (a, b) := range then if a.trim.isEmpty || b.trim.isEmpty || a.contains '\'' then none
        return .for_ ids tup range src (← read k) :: (← go r)
      if t.startsWith "if " && !k.isEmpty && !hasThen t then
        let (b, r) ← rest r
        return .ife (cond t) (← read k) b :: (← go r)
      if t.startsWith "match " && !k.isEmpty then
        let (b, _) ← k.head?
        let rec arms : Lines → Option (List (String × List String × List Step))
          | [] => some []
          | (_, u) :: r => do
            let m := r.takeWhile (·.1 > b); let more ← arms (r.dropWhile (·.1 > b))
            let u := if u.startsWith "| " then u.drop 2 else u
            if u.endsWith "=>" then return ((u.dropRight 2).trim, names (u.dropRight 2), ← read m) :: more
            let (p, e) ← cut u " => "
            return (p.trim, names p, ← one e.trim m) :: more
        return .mat (t.drop 6).trim (← arms k) :: (← go r)
      if t.startsWith "let " || t.startsWith "var " then
        let (l, v) ← cut t " = "
        let p := (l.drop 4).trim
        if p.startsWith "{" || (cut t " in ").isSome then none
        let n := match cut p ":" with | some (a, _) => a | none => p
        if v.startsWith "if " && !hasThen v && !k.isEmpty then
          let (b, r) ← rest r
          return .letIf p (names n) (t.startsWith "var ") (.ife (cond v) (← read k) b) :: (← go r)
        return .let_ p (names n) (t.startsWith "var ") (← whole v k) :: (← go r)
      -- `x = e`, `x += e`
      let word (x : String) : Bool := !x.isEmpty && x.all fun c => c.isAlphanum || c == '_'
      if let some (l, v) := cut t " = " then
        if !word l then
          -- `x[i] = v`: the place is worked out, then the value, and `x` is what is given back
          let (x, i) ← cut l "["
          if !word x || !i.endsWith "]" || i.contains '[' || i.contains ';' then none
          let i := i.dropRight 1
          return .let_ s!"_pl_{x}" [s!"_pl_{x}"] false s!"[{i}]" :: .let_ s!"_pv_{x}" [s!"_pv_{x}"] false (← whole v k) :: .asg x s!"__lume_p_pset({x}, _pl_{x}, 0, _pv_{x})" :: (← go r)
        return .asg l (← whole v k) :: (← go r)
      for o in ["+", "-", "*", "/", "%"] do
        if let some (l, v) := cut t s!" {o}= " then
          if !word l then none
          return .asg l s!"{l} {o} ({← whole v k})" :: (← go r)
      let e ← whole t k
      if t.startsWith "if " && r.head?.any (·.1.startsWith "else") then none
      -- `x.push(v)`: x is what the call gives
      match t.splitOn "." with
      | x :: f :: _ => if word x && ["push", "append", "insert", "remove", "add", "extend"].any (fun m => f.startsWith (m ++ "(")) then return .mut_ x e :: (← go r)
      | _ => pure ()
      return .exp e :: (← go r)
end Step

/-- The steps of a body, where one of them is of the kinds that `block` does not read. -/
def stepped (ls : List (Nat × String)) (tries : Bool) : Option String := do
  let l ← Step.read ls
  let (s, _) ← (Step.low { tries } l).run 0
  return s

/-- A function whose body stands on the lines below it, with no `=`: its body is put behind an `=`. -/
def laid (src : String) : String := Id.run do
  let ls := (src.splitOn "\n").toArray
  let code (l : String) : String := Id.run do
    let mut out := ""; let mut q := false; let mut esc := false
    for c in l.toList do
      if c == '#' && !q then break
      if c == '"' && !esc then q := !q
      esc := c == '\\' && !esc
      out := out.push c
    return out.trimRight
  let indent (l : String) := (l.toList.takeWhile (· == ' ')).length
  /- whether a line has an `=` that stands in no brackets -/
  let equals (l : String) : Bool := Id.run do
    let mut d : Int := 0; let mut q := false
    for c in l.toList do
      if c == '"' then q := !q
      if q then continue
      if "([{".contains c then d := d + 1
      if ")]}".contains c then d := d - 1
      if c == '=' && d == 0 then return true
    return false
  let mut out : Array String := #[]; let mut i := 0; let mut ls := ls
  while i < ls.size do
    let l := ls[i]!; let t := code l
    i := i + 1
    if !["fn ", "pub fn ", "priv fn ", "unsafe fn ", "pub unsafe fn ", "priv unsafe fn "].any (t.startsWith ·) || t.endsWith "{" || t.endsWith "," || t.endsWith "(" then out := out.push l; continue
    if equals t then
      -- after the `=`: where a `let` on a line has no `in`, the lines are steps
      let mut body : List (Nat × String) := []; let mut j := i
      while j < ls.size do
        let u := code ls[j]!
        if u.isEmpty then j := j + 1; continue
        if indent u == 0 then break
        body := body ++ [(indent u, u.trim)]; j := j + 1
      let bare (u : String) := u.startsWith "var " || u.startsWith "for " || u.startsWith "while " || u.startsWith "defer " || bareLet u
      -- a `let` whose value goes on below, up to its `in`, is of the other kind
      let steps := body.any (bare ·.2) && !body.any fun (_, u) => u.endsWith " in" || u.startsWith "in "
      -- both kinds in one body: a line with a whole `let`, and at the same place below it another line
      let steps := steps || (body.zip (body.drop 1)).any fun ((n, u), (m, v)) => bareLet u && n == m && !v.startsWith "in " && !v.startsWith "+ " && (cut (u ++ " ;;") " ;;").isSome &&
        !["+", "=", "then", "else", "(", ",", "and", "or"].any (u.endsWith ·)
      -- an `if` with its block below it, and no `then`
      let steps := steps || (body.zip (body.drop 1)).any fun ((n, u), (m, v)) => u.startsWith "if " && !hasThen u && m > n && !v.startsWith "then" && !v.startsWith "and " && !v.startsWith "or " && !["+", "=", "then", "else", "(", ",", "and", "or"].any (u.endsWith ·)
      -- a `match` on the lines below an arm ends with those lines
      let mut last := 0; let mut open_ : List (Nat × Nat) := []
      for k in [i:j] do
        let u := code ls[k]!
        if u.isEmpty then continue
        for (at_, n) in open_ do
          if indent u < n then
            open_ := open_.filter (· != (at_, n)); ls := ls.set! last (code ls[last]! ++ ")")
        if last > 0 && u.trim.startsWith "match " && (code ls[last]!).endsWith "=>" then
          ls := ls.set! k (String.mk (List.replicate (indent u) ' ') ++ "(" ++ u.trim); open_ := (k, indent u) :: open_
        last := k
      for _ in open_ do ls := ls.set! last (code ls[last]! ++ ")")
      let (h, r) := match t.splitOn " =" with | h :: r => (h, (" =".intercalate r).trim) | [] => (t, "")
      if !steps || t.endsWith " =" && !(h ++ " =" == t) then out := out.push l; continue
      let ls_ := if r.isEmpty then body else (0, r) :: body
      match (block ls_).orElse fun _ => stepped ls_ (Step.has h " ? " || Step.has h "?" || Step.has h "!") with
      | none => out := out.push l
      | some b => out := out.push s!"{h} = {b}"; i := j
      continue
    -- the lines below it
    let mut body : List (Nat × String) := []; let mut j := i
    while j < ls.size do
      let u := code ls[j]!
      if u.isEmpty then j := j + 1; continue
      if indent u == 0 then break
      body := body ++ [(indent u, u.trim)]; j := j + 1
    let isC (u : String) := u.startsWith "requires " || u.startsWith "ensures " || u.startsWith "measure "
    let cs := body.takeWhile fun (_, u) => isC u
    let rest := body.drop cs.length
    match rest.head? with
    | none => out := out.push l
    | some (_, u) => if u.startsWith "=" || u.startsWith "requires" || u.startsWith "ensures" then out := out.push l else
      match (block rest).orElse fun _ => stepped rest (Step.has t "?" || Step.has t "!") with
      | none => out := out.push l
      | some b => out := out.push (s!"{t} {" ".intercalate (cs.map (·.2))} = {b}"); i := j
  return "\n".intercalate out.toList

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
  -- the end of the last arm: where a bracket is closed that was opened before the `match`, it ends there, or at the comma before
  -- where the `match` is what comes after a `then`, it ends before the `else` of that `if`
  -- what is opened in the lines of the arms before the last one, and not closed there, is closed in the last one and is not of the `match`
  let left (ls : List String) : Int := Id.run do
    let mut d : Int := 0
    for l in ls do
      let mut q := false; let mut esc := false
      for c in l.toList do
        if c == '"' && !esc then q := !q
        esc := c == '\\' && !esc
        if q then continue
        if "([{".contains c then d := d + 1
        if ")]}".contains c then d := d - 1
    return max d 0
  let shut (l : String) (then_ : Bool := false) (d₀ : Int := 0) : String := Id.run do
    let mut ifs := 0
    let cs := l.toList.toArray; let mut d : Int := d₀; let mut q := false; let mut esc := false; let mut comma := cs.size; let mut arm := false
    for k in [0:cs.size] do
      let c := cs[k]!
      if c == '"' && !esc then q := !q
      esc := c == '\\' && !esc
      if q then continue
      if c == '=' && cs[k + 1]? == some '>' && d == 0 then arm := true
      if then_ && d == 0 && c == ' ' then
        let w := String.mk ((cs.toList.drop (k + 1)).take 5)
        if w.startsWith "if " then ifs := ifs + 1
        if w == "else " then
          if ifs == 0 then return String.mk (cs.toList.take k) ++ ")" ++ String.mk (cs.toList.drop k)
          ifs := ifs - 1
      if "([{".contains c then d := d + 1
      if c == ',' && d == 0 && arm && comma == cs.size then comma := k
      if ")]}".contains c then
        d := d - 1
        if d < 0 then let m := min comma k; return String.mk (cs.toList.take m) ++ ")" ++ String.mk (cs.toList.drop m)
    return l ++ ")"
  for k in [0:ls.size] do
    let i := ls.size - 1 - k
    let l := code ls[i]!
    let parts := l.splitOn " match "
    if parts.length < 2 then continue
    let last := parts.getLast!
    let before := " match ".intercalate parts.dropLast
    -- the arms of this `match` are on the lines below, and it stands in an arm itself
    if last.trimRight.endsWith "{" || (last.splitOn "=>").length > 1 then continue
    -- the word may stand in a text
    if (((before.replace "\\\\" "").replace "\\\"" "").splitOn "\"").length % 2 == 0 then continue
    if (before.splitOn "=>").length < 2 then
      -- or it stands on a line of its own further in, and an arm of the one round it comes after its last line
      if indent l == 0 || !(before.trim.isEmpty || before.trim == "else" || before.trim.endsWith " then" || before.trim.endsWith " in" || before.trim.endsWith " else") then continue
      let mut j := i; let mut after := ""
      for m in [i+1:ls.size] do
        let t := code ls[m]!
        if t.isEmpty then continue
        if indent t ≤ indent l then after := t; break
        j := m
      if j == i || indent after == 0 || indent after ≥ indent l || (after.splitOn "=>").length < 2 || after.trim.startsWith "else" then continue
      ls := ls.set! i (before ++ " (match " ++ last)
      ls := ls.set! j (shut (code ls[j]!) (d₀ := left (((List.range ls.size).drop (i + 1)).take (j - i - 1) |>.map fun m => code ls[m]!)))
      continue
    let mut j := i
    for m in [i+1:ls.size] do
      let t := code ls[m]!
      if t.isEmpty then continue
      if indent t ≤ indent l then break
      j := m
    -- the arms may stand at the same place as the arm it is in: then all that follow are its own
    if j == i then
      for m in [i+1:ls.size] do
        let t := code ls[m]!
        if t.isEmpty then continue
        if indent t < indent l || indent l == 0 then break
        j := m
    if j == i then continue
    ls := ls.set! i (before ++ " (match " ++ last)
    -- the first line of its arms with an `else` that no `if` of that line has is where it ends
    if before.trimRight.endsWith " then" then
      let ends (l : String) : Bool := (shut l true).length > l.length && shut l true != shut l
      if let some m := (List.range (j + 1 - i)).find? fun n => n > 0 && !(code ls[i + n]!).isEmpty && ends (code ls[i + n]!) then
        ls := ls.set! (i + m) (shut (code ls[i + m]!) true)
        continue
    ls := ls.set! j (shut (code ls[j]!) (before.trimRight.endsWith " then") (left (((List.range ls.size).drop (i + 1)).take (j - i - 1) |>.map fun m => code ls[m]!)))
  return "\n".intercalate ls.toList

/-- The functions of a file: each one read, or the reason why not. -/
def tokens (src : String) : List String := Id.run do
  -- a line that begins with the end of a bracket, or with a text, goes on with what is before it
  let src := "\n".intercalate (Id.run do
    let mut out := #[]; let mut open_ := false; let mut inText := false
    for l in src.splitOn "\n" do
      -- the lines of a text of several lines are as they stand
      let was := inText
      if (l.splitOn "\"\"\"").length % 2 == 0 then inText := !inText
      if was then out := out.push l; continue
      -- `print x` on a line of its own
      let l := if l.startsWith " " && l.trimLeft.startsWith "print " && !(["=", "("].any ((l.trimLeft.drop 6).startsWith ·)) && !inText then "".pushn ' ' ((l.toList.takeWhile (· == ' ')).length) ++ "emit(__lume_text(" ++ (l.trimLeft.drop 6) ++ ") + \"\\n\")" else l
      -- a note at the very left, between the arms of a `match`, ends nothing
      let l := if l.startsWith "#" then " " ++ l else l
      out := out.push (if ["]", ")", "}", "\""].any (l.startsWith ·) || open_ && l.startsWith "let " then " " ++ l else l)
      if !(l.trimLeft.startsWith "#" || l.trim.isEmpty) then open_ := l.trimRight.endsWith " in" && l.startsWith " "
    return out.toList)
  let ls := (words (nested (laid src)).toList "" #[]).toList
  -- a constant that is a written number or text is put where its name stands
  let mut cs : List (String × List String) := []; let mut cur : List String := []
  for w in ls ++ ["\n"] do
    if w == "\n" then
      cur := match cur.reverse with | "priv" :: "const" :: r | "pub" :: "const" :: r => ("const" :: r).reverse | _ => cur
      if let ["const", n, "=", v] := (match cur.reverse with | "const" :: n :: ":" :: _ :: r => "const" :: n :: r | l => l) then
        if (n.get 0).isUpper && (v.toNat?.isSome || (v.startsWith "\"" && !v.contains '{')) then cs := (n, [v]) :: cs
      if let ["const", n, "=", "-", v] := (match cur.reverse with | "const" :: n :: ":" :: _ :: r => "const" :: n :: r | l => l) then
        if (n.get 0).isUpper && v.toNat?.isSome then cs := (n, [")", v, "-", "("]) :: cs
      cur := []
    else if cur.length < 9 then cur := w :: cur
  -- `= ` at the end of a line, and what stands below it
  let ls := if ls.contains "requires" || ls.contains "ensures" then (ls.foldl (fun (out : List String) w => if w == "=" && out.head? == some "=" then out else w :: out) []).reverse else ls
  if cs.isEmpty then return ls
  let mut out := []; let mut last := ""
  for w in ls do
    out := (if last == "." || last == "const" then [w] else (cs.lookup w).getD [w]) ++ out
    last := w
  return out.reverse
/-- The calls that the compiler gives another name when the program has no function of its own with that name: values with an owner count, promises, signals
    (`olower_tier_conc_nm` in `lumec`). -/
def methods : String := "par_map2 par_map par_filter2 par_filter par_reduce3 par_reduce recv1 recv try_recv1 try_recv try_send2 try_send close1 close cancel1 cancel is_done1 is_done sleep1 sleep next1 next send2 send force1 force len1 len map2 map filter2 filter each2 each sum1 sum sum2 sum_by product1 product product2 product_by fold3 fold reduce3 fold any2 any all2 all find2 find partition2 partition group_by2 group_by unique1 unique to_list1 to_list chunks2 chunks windows2 windows sorted1 sorted sorted2 sort_by sort_by2 sort_by first1 first last1 last enumerate1 enumerate push2 push append2 push extend2 extend zip2 zip reverse1 reverse take2 take drop2 drop take_while2 take_while drop_while2 drop_while range1 range1 range2 range chars1 to_list bytes1 bytes max1 max1 max2 max min1 min1 min2 min max_by2 max_by min_by2 min_by abs1 abs clamp3 clamp contains2 contains index_of2 index_of starts_with2 starts_with ends_with2 ends_with split2 split split1 words words1 words lines1 lines replace3 replace join1 join1 join2 join repeat2 repeat upper1 upper lower1 lower trim1 trim trim_start1 trim_start trim_end1 trim_end parse_int1 parse_int to_str1 to_str is_some1 is_some is_none1 is_none is_ok1 is_some is_err1 is_none unwrap1 unwrap unwrap_or2 unwrap_or println1 println println0 println0 get2 get get3 get2 has2 has remove2 remove keys1 keys values1 values entries1 entries insert2 insert2 insert3 insert3 add2 add union2 union intersect2 intersect difference2 difference to_set1 to_set to_map1 to_map is_empty1 is_empty flat_map2 flat_map flatten1 flatten count2 count2 pop1 pop same2 same"
/-- The method `n` with `k` things as the function of the library that it is, when the program names nothing so: with each name stands how many things it is given. -/
def methodName (n : String) (k : Nat) : Option String :=
  let rec go : List String → Option String
    | a :: f :: r => if a == s!"{n}{k}" then some ("__lume_p_" ++ f) else go r
    | _ => none
  if n == "some" && k == 1 then some "Some" else if n == "ok" && k == 1 then some "Ok" else if n == "err" && k == 1 then some "Err" else go (methods.splitOn " ")
def tierName (n : String) (k : Nat) : Option String :=
  let l : List (List String × Nat × String) := [(["rc", "rc_new"], 1, "__lume_rc_new"), (["arc", "arc_new"], 1, "__lume_arc_new"), (["clone", "rc_clone", "arc_clone"], 1, "__lume_rc_clone"),
    (["drop", "rc_drop", "arc_drop"], 1, "__lume_rc_drop"), (["get", "rc_get", "arc_get", "promise_await", "signal_get", "block_on"], 1, "__lume_rc_get"),
    (["strong_count", "rc_strong_count", "arc_strong_count"], 1, "__lume_rc_strong_count"), (["downgrade", "weak_downgrade"], 1, "__lume_weak_downgrade"),
    (["upgrade", "weak_upgrade"], 2, "__lume_weak_upgrade"), (["promise", "promise_new"], 1, "__lume_promise_new"), (["resolve", "promise_resolve"], 2, "__lume_promise_resolve"),
    (["signal", "signal_new", "cell"], 1, "__lume_signal_new"), (["set", "signal_set"], 2, "__lume_signal_set"), (["version", "signal_version"], 1, "__lume_signal_version")]
  (l.find? fun (ns, j, _) => j == k && ns.contains n).map (·.2.2)
partial def tier (known : List String) (own : List String) (bound : List String) : E → E
  | .call f l =>
    if f.startsWith "@nfn:" then (match f.splitOn ":", l with
      | [_, n, ps], [b, r] => .call f [tier known own (n :: ps.splitOn "," ++ bound) b, tier known own (n :: bound) r]
      | _, _ => .call f l) else
    if f.startsWith "@for" then .call f (l.dropLast.map (tier known own bound) ++ [tier known own ((((f.dropWhile (· != ':')).drop 1).splitOn ",") ++ bound) (l.getLastD (.num 0))]) else
    let bound := if f.startsWith "@fn:" then ((f.drop 4).splitOn ",") ++ bound else bound
    let l := l.map (tier known own bound)
    -- what is said to be of the system (`extern "c" fn f`) is asked for under a name of its own
    if known.contains ("__lume_ffi_" ++ f) && !own.contains f then .call ("__lume_ffi_" ++ f) l else
    -- what goes to another process is looked at when the program is made: the value is the same
    -- these two are routines of the runtime, by another name
    if f == "__lume_p_cotop" && !own.contains f && !known.contains f then .call "__lume_kind" [.call "__lume_co_root" l] else
    if let some g := [("__lume_p_vpack", "__lume_pack"), ("__lume_p_vunpack", "__lume_unpack")].lookup f then if !own.contains f && !known.contains f then .call g l else .call f l else
    if f == "__lume_p_cross" && l.length == 1 then l.headD (.num 0) else
    -- worked out when the program is made: the same value
    if f == "comptime" && l.length == 1 && !own.contains f then l.headD (.num 0) else
    -- the wait of a program that has tasks lets the others go on
    if f == "os_sleep_ms" && l.length == 1 && known.contains "__lume_p_osleep" && !own.contains f then .call "__lume_p_osleep" l else
    -- as many digits as are written when it is not said
    if f == "f64_str" && l.length == 1 && !own.contains f && !bound.contains f then .call f (l ++ [.num 10]) else
    if f == "panic" && l.length == 1 && !own.contains f && !bound.contains f then .call "ctfail" l else
    let n := if f.startsWith "." then f.drop 1 else f
    -- a function of a type, asked for by the name of the type
    let ofType : Option E := if !f.startsWith "." then none else match l with
      | .var t :: l => let g := s!"__impl_{t}_{n}"; if !t.isEmpty && (t.get 0).isUpper && known.contains g then some (.call g l) else none
      | _ => none
    if let some e := ofType then e else
    -- a method that one type of the program has: what is not given is as the type says
    let ofImpl : Option E := if !f.startsWith "." then none else
      match (known.filter fun g => g.startsWith "=__impl_").filterMap fun g => (match (g.drop 1).splitOn "/" with
          | g :: ds => if g.endsWith s!"_{n}" && known.contains g && ((g.drop 7).dropRight (n.length + 1)).all (· != '_') && l.length ≤ ds.length && (ds.drop l.length).all (· != "") then some (g, ds.drop l.length) else none
          | _ => none) with
      | [(g, ds)] => some (.call g (l ++ ds.map fun d => match d.toNat? with | some k => .num k | none => if d == "true" then .tru true else if d == "false" then .tru false else if d.startsWith "\"" then .str d else .var d))
      | _ => none
    if let some e := ofImpl then e else
    if own.contains n then .call n l else
    if f == n && bound.contains f then .call f l else
    -- a method of a trait: the code asks `__tr_NAME_aK` which one it is
    let plain (n : String) : E := .call (if bound.contains n then f else n) l
    match tierName n l.length with
    | some g => .call g l
    | none => match (if n.startsWith "__" then none else methodName n l.length) with
      | some g => if known.contains g || !g.startsWith "__" then .call g l else
        -- where the program has generators the library has a second one of these
        if known.contains (g.replace "__lume_p_" "__lume_p_g_") then .call (g.replace "__lume_p_" "__lume_p_g_") l else plain n
      | none => plain n
  | .bin o a b => .bin o (tier known own bound a) (tier known own bound b)
  | .let_ v a b => .let_ v (tier known own bound a) (tier known own (v :: bound) b)
  | .not a => .not (tier known own bound a)
  | .field a f => .field (tier known own bound a) f
  | .ite a b c => .ite (tier known own bound a) (tier known own bound b) (tier known own bound c)
  | .list l => .list (l.map (tier known own bound))
  | .rec_ l => .rec_ (l.map fun (f, e) => (f, tier known own bound e))
  | .upd e l => .upd (tier known own bound e) (l.map fun (f, e) => (f, tier known own bound e))
  | .mtch e l => .mtch (tier known own bound e) (l.map fun (p, xs, e) => (p, xs, tier known own (byName p ++ xs.flatMap patVars ++ bound) e))
  | e => e

/-! ## Code as a value
  `quote(e)` is `e` as a value: `Num(n)`, `Str(s)`, `Var(x)`, `Bin(op, l, r)`, `If(c, a, b)`, `LetIn(x, v, b)`, `Call(f, args)`, with what `unquote(a)` gives in its place;
  a name that is bound inside gets a name that nobody else has. `splice(a)` works `a` out while the program is made, and stands for the code that it is. -/
namespace Macro_
def isCon (f : String) : Bool := !f.isEmpty && (f.get 0).isUpper
def text (s : String) : E := .str ("\"" ++ s ++ "\"")
def bare (s : String) : String := (s.drop 1).dropRight 1
def listE (l : List E) : E := l.foldr (fun x r => .call "Cons" [x, r]) (.var "Nil")
partial def listed : E → Option (List E) | .var "Nil" => some [] | .call "Cons" [x, r] => (listed r).map (x :: ·) | _ => none
/-- `e` as a value; `names`: what the names that are bound inside are called; `un`: what is done with `unquote(a)`; `fresh`: a name for one -/
partial def quoted {m : Type → Type} [Monad m] (un : E → m E) (fresh : String → m String) (names : List (String × String)) : E → m E
  | .num n => return .call "Num" [.num n]
  | .str s => return .call "Str" [.str s]
  | .var x => return if isCon x then .call "Var" [text x] else .call "Var" [text ((names.lookup x).getD x)]
  | .bin o a b => return .call "Bin" [text o, ← quoted un fresh names a, ← quoted un fresh names b]
  | .ite c a b => return .call "If" [← quoted un fresh names c, ← quoted un fresh names a, ← quoted un fresh names b]
  | .let_ x v b => do let v ← quoted un fresh names v; let n ← fresh x; return .call "LetIn" [text n, v, ← quoted un fresh ((x, n) :: names) b]
  | .call "unquote" [a] => un a
  | .call f l => return .call "Call" [text f, listE (← l.mapM (quoted un fresh names))]
  | e => return .call "?" [e]
abbrev Run := StateT Nat Option
def pat (x : String) (e : E) : Run (List (String × E)) := do
  let rec go : Nat → List String → E → Option (List (String × E) × List String)
    | 0, _, _ => none
    | k + 1, t :: r, e =>
      if t == "_" then some ([], r)
      else if t.toNat?.isSome then match e with | .num n => if t.toNat?.map Int.ofNat == some n then some ([], r) else none | _ => none
      else if t.startsWith "\"" then match e with | .str s => if s == t then some ([], r) else none | _ => none
      else if !isCon t then some ([(t, e)], r)
      else match e, r with
        | .var c, r => if c == t && r.head? != some "(" then some ([], r) else none
        | .call c l, "(" :: r => if c != t then none else Id.run do
            let mut r := r; let mut out := []
            for x in l do
              if r.head? == some "," then r := r.tail
              match go k r x with | some (b, r') => out := out ++ b; r := r' | none => return none
            return if r.head? == some ")" then some (out, r.tail) else none
        | _, _ => none
    | _, [], _ => none
  match go 60 (words x.toList "" #[]).toList e with | some (b, []) => return b | _ => failure
mutual
/-- The value of an expression, that is made of numbers, texts and constructors. -/
partial def value (fs : List Fun) (env : List (String × E)) (e : E) : Run E := do
  let n ← get
  if n > 100000 then failure
  set (n + 1)
  match e with
  | .num _ | .str _ | .tru _ => return e
  | .var x => match env.lookup x with | some v => return v | none => if isCon x then return e else failure
  | .let_ x a b => value fs ((x, ← value fs env a) :: env) b
  | .ite c a b => match ← value fs env c with | .tru true => value fs env a | .tru false => value fs env b | _ => failure
  | .bin "neg" _ a => match ← value fs env a with | .num n => return .num (-n) | _ => failure
  | .bin o a b => match o, ← value fs env a, ← value fs env b with
    | "+", .num a, .num b => return .num (a + b) | "-", .num a, .num b => return .num (a - b) | "*", .num a, .num b => return .num (a * b)
    | "+", .str a, .str b => return text (bare a ++ bare b)
    | "==", .num a, .num b => return .tru (a == b) | "!=", .num a, .num b => return .tru (a != b) | "==", .str a, .str b => return .tru (a == b) | "!=", .str a, .str b => return .tru (a != b)
    | "<", .num a, .num b => return .tru (a < b) | "<=", .num a, .num b => return .tru (a ≤ b) | ">", .num a, .num b => return .tru (a > b) | ">=", .num a, .num b => return .tru (a ≥ b)
    | "and", .tru a, .tru b => return .tru (a && b) | "or", .tru a, .tru b => return .tru (a || b)
    | _, _, _ => failure
  | .mtch a l => arms fs env (← value fs env a) l
  | .call "quote" [q] => quoted (value fs env ·) (fun x => do let n ← get; set (n + 1); return s!"hyg{n}_{x}") [] q
  | .call "str" [a] => match ← value fs env a with | .num n => return text (toString n) | .str s => return .str s | _ => failure
  | .call f l => do
    let l ← l.mapM (value fs env)
    if isCon f then return .call f l
    let some g := fs.find? (·.name == f) | failure
    if g.params.length ≠ l.length then failure
    value fs (g.params.zip l) g.body
  | _ => failure
partial def arms (fs : List Fun) (env : List (String × E)) (v : E) : List (String × List String × E) → Run E
  | [] => failure
  | (p, xs, b) :: r => fun n => match pat (if xs.isEmpty then p else s!"{p}({", ".intercalate xs})") v n with
    | some (l, n) => value fs (l ++ env) b n
    | none => arms fs env v r n
end
/-- The code that such a value is; a number or a text by itself stands for itself. -/
partial def codeOf : E → Option E
  | .num n | .call "Num" [.num n] => some (.num n)
  | .str s | .call "Str" [.str s] => some (.str s)
  | .call "Var" [.str x] => some (.var (bare x))
  | .call "Bin" [.str o, a, b] => return .bin (bare o) (← codeOf a) (← codeOf b)
  | .call "If" [c, a, b] => return .ite (← codeOf c) (← codeOf a) (← codeOf b)
  | .call "LetIn" [.str x, v, b] => return .let_ (bare x) (← codeOf v) (← codeOf b)
  | .call "Call" [.str f, l] => return .call (bare f) (← (← listed l).mapM codeOf)
  | _ => none
partial def out (fs : List Fun) (e : E) : E := match e with
  | .call "quote" [q] => Id.run <| quoted (m := Id) (fun a => out fs a) (fun x => s!"_hyg_0_{x}") [] q
  | .call "splice" [a] => (((value fs [] a).run 0).bind fun (v, _) => codeOf v).getD e
  | .call f l => .call f (l.map (out fs))
  | .bin o a b => .bin o (out fs a) (out fs b)
  | .let_ v a b => .let_ v (out fs a) (out fs b)
  | .not a => .not (out fs a)
  | .field a f => .field (out fs a) f
  | .ite a b c => .ite (out fs a) (out fs b) (out fs c)
  | .list l => .list (l.map (out fs))
  | .rec_ l => .rec_ (l.map fun (f, e) => (f, out fs e))
  | .upd e l => .upd (out fs e) (l.map fun (f, e) => (f, out fs e))
  | .mtch e l => .mtch (out fs e) (l.map fun (p, xs, e) => (p, xs, out fs e))
  | e => e
end Macro_

def funs (src : String) (laws := false) (ls : List String := tokens src) (known : List String := []) (more : List String := []) : Array (String × Except String Fun) := Id.run do
  let mut out := #[]
  let mut cur : List String := []
  for w in ls ++ ["\n"] do
    -- after `=` the body is still to come
    if w == "\n" && cur.head? == some "=" then continue
    if w == "\n" then
      let c := cur.reverse
      let c := c.dropWhile fun w => ["pub", "priv", "unsafe"].contains w
      if c.head? == some "fn" || (laws && c.head? == some "law") then out := out.push (c.getD 1 "?", (fun_.run (c ++ ["\n"])).map (·.1))
      cur := []
    else cur := w :: cur
  let own := (out.map (·.1)).toList ++ more
  let read := out.toList.filterMap fun (_, r) => r.toOption
  let done_ := if ls.contains "quote" || ls.contains "splice" then out.map fun (n, r) => (n, r.map fun f => { f with body := Macro_.out read f.body }) else out
  let a := ls.toArray
  let records := (List.range a.size).filterMap fun i => if a[i]! == "type" && isName (a[i + 1]?.getD "") then a[i + 1]? else none
  let done_ := done_.map fun (n, r) => (n, r.bind fun f => return { f with body := ← placed read records f.body })
  return done_.map fun (n, r) => (n, r.map fun f => { f with body := tier known own f.params f.body })

/-! ## Functions that are made in a function
  `lumec` takes such a function out of the one that makes it: `__lambda_N`, that is given a record with what it takes from there before its own parameters. What stands
  in its place is the record `{__fn_id: N, __env: ..}`, and `__closure_call_K` goes to `__lambda_N` for that `N`. Here the source is written in the same way, and each
  of the three is proven of the code. A function of the program that is used as a value is `__fnval_N`, that calls it. -/
/-- The variables of `l` that an expression reads or calls, where it does not name them again itself. -/
partial def takes (l : List String) : E → List String
  | .call f xs => if f.startsWith "@nfn:" then (match f.splitOn ":", xs with
      | [_, n, ps], [b, r] => takes (l.filter fun x => x != n && !(ps.splitOn ",").contains x) b ++ takes (l.filter (· ≠ n)) r
      | _, _ => []) else takesCall l f xs
  | .var x => if l.contains x then [x] else []
  | .num _ | .tru _ | .str _ => []
  | .bin _ a b => takes l a ++ takes l b
  | .not a | .field a _ => takes l a
  | .ite a b c => takes l a ++ takes l b ++ takes l c
  | .let_ v a b => takes l a ++ takes (l.filter (· ≠ v)) b
  | .list xs => xs.flatMap (takes l)
  | .rec_ xs => xs.flatMap fun (_, e) => takes l e
  | .upd e xs => takes l e ++ xs.flatMap fun (_, e) => takes l e
  | .mtch e arms => takes l e ++ arms.flatMap fun (p, xs, b) => takes (l.filter fun x => !(byName p ++ xs.flatMap patVars).contains x) b
where takesCall (l : List String) (f : String) (xs : List E) : List String :=
  let own := if f.startsWith "@fn:" || f.startsWith "@for" then (f.dropWhile (· != ':')).drop 1 |>.splitOn "," else []
  if f.startsWith "@for" then xs.dropLast.flatMap (takes l) ++ takes (l.filter (!own.contains ·)) (xs.getLastD (.num 0))
  else (if l.contains f then [f] else []) ++ xs.flatMap (takes (l.filter (!own.contains ·)))
/-- What is taken from outside is read from the record that is given. -/
partial def fromEnv (l : List String) : E → E
  | .var x => if l.contains x then .field (.var "__env") x else .var x
  | .bin o a b => .bin o (fromEnv l a) (fromEnv l b)
  | .not a => .not (fromEnv l a)
  | .field a f => .field (fromEnv l a) f
  | .ite a b c => .ite (fromEnv l a) (fromEnv l b) (fromEnv l c)
  | .let_ v a b => .let_ v (fromEnv l a) (fromEnv (l.filter (· ≠ v)) b)
  | .call f xs => let xs := xs.map (fromEnv l); if l.contains f then .call "@apply" (.field (.var "__env") f :: xs) else .call f xs
  | .list xs => .list (xs.map (fromEnv l))
  | .rec_ xs => .rec_ (xs.map fun (f, e) => (f, fromEnv l e))
  | .upd e xs => .upd (fromEnv l e) (xs.map fun (f, e) => (f, fromEnv l e))
  | .mtch e arms => .mtch (fromEnv l e) (arms.map fun (p, xs, b) => (p, xs, fromEnv (l.filter fun x => !(byName p ++ xs.flatMap patVars).contains x) b))
  | e => e

/-- With the thing at `k` a second time, after it. -/
def again {α : Type} (k : Nat) (xs : List α) : List α := xs.take (k + 1) ++ xs.drop k
/-- The thing at this place that these functions are given is given to them once more, after it. -/
partial def lastTwice (l : List (String × Nat)) : E → E
  | .bin o a b => .bin o (lastTwice l a) (lastTwice l b)
  | .not a => .not (lastTwice l a)
  | .field a f => .field (lastTwice l a) f
  | .ite a b c => .ite (lastTwice l a) (lastTwice l b) (lastTwice l c)
  | .let_ v a b => .let_ v (lastTwice l a) (lastTwice l b)
  | .call f xs => let xs := xs.map (lastTwice l); .call f (match l.lookup f with | some k => again k xs | none => xs)
  | .list xs => .list (xs.map (lastTwice l))
  | .rec_ xs => .rec_ (xs.map fun (f, e) => (f, lastTwice l e))
  | .upd e xs => .upd (lastTwice l e) (xs.map fun (f, e) => (f, lastTwice l e))
  | .mtch e arms => .mtch (lastTwice l e) (arms.map fun (p, xs, b) => (p, xs, lastTwice l b))
  | e => e

/-- The functions taken out so far, the last one first: those written here, and those of the program that are used as a value. -/
abbrev L := StateM (List (Fun × Bool))
/-- `lift own first env e`: `own` are the functions of the program with how many things they are given, and `first` is the number of the first one taken out here.
    They are counted in the order in which `lumec` goes through the source, the inner ones first. -/
partial def lift (own : String → Option Nat) (first : Nat) (env : List String) : E → L E
  | .var x => do
    if env.contains x || (x.get 0).isUpper then return .var x
    let some k := own x | return .var x
    let n := first + (← get).length
    let ps := (List.range k).map (s!"__a{·}")
    modify (({ name := s!"__fnval_{n}", params := "__env" :: ps, types := (List.range (k + 1)).map fun _ => .mk "?" [], ret := .mk "?" [], body := .call x (ps.map .var) }, false) :: ·)
    return made n []
  | .call f xs => do
    if f.startsWith "@fn:" then
      let ps := (f.drop 4).splitOn "," |>.filter (· ≠ "")
      let b ← lift own first (ps ++ env) (xs.headD (.num 0))
      let l := (takes (env.filter (!ps.contains ·)) b).eraseDups
      let n := first + (← get).length
      modify (({ name := s!"__lambda_{n}", params := "__env" :: ps, types := (List.range (ps.length + 1)).map fun _ => .mk "?" [], ret := .mk "?" [], body := fromEnv l b }, true) :: ·)
      return made n l
    return .call f (← xs.mapM (lift own first env))
  | .bin o a b => return .bin o (← lift own first env a) (← lift own first env b)
  | .not a => return .not (← lift own first env a)
  | .field a f => return .field (← lift own first env a) f
  | .ite a b c => return .ite (← lift own first env a) (← lift own first env b) (← lift own first env c)
  | .let_ v a b => return .let_ v (← lift own first env a) (← lift own first (v :: env) b)
  | .list xs => return .list (← xs.mapM (lift own first env))
  | .rec_ xs => return .rec_ (← xs.mapM fun (f, e) => return (f, ← lift own first env e))
  | .upd e xs => return .upd (← lift own first env e) (← xs.mapM fun (f, e) => return (f, ← lift own first env e))
  | .mtch e arms => return .mtch (← lift own first env e) (← arms.mapM fun (p, xs, b) => return (p, xs, ← lift own first (byName p ++ xs.flatMap patVars ++ env) b))
  | e => return e
where made (n : Nat) (l : List String) : E := .rec_ [("__env", .rec_ (l.map fun x => (x, .var x))), ("__fn_id", .num n)]

/-! ## Loops
  A loop is a function that `lumec` takes out of the one it stands in: `__fn_F_K_..` for lines with `for` and `while`, `__for_F_K` for `[e for x in xs]`, K from 1 up in the order
  it comes to them. After its own parameters come the names that it takes from around it. -/
abbrev O := StateM (Nat × List Fun)
partial def outOf (called : Nat → String) (env : List String) : E → O E
  | .call f xs => do
    if f.startsWith "@nfn:" then
      let ([_, n, ps], [b, r]) := (f.splitOn ":", xs) | return .call f xs
      let ps := (ps.splitOn ",").filter (· ≠ "")
      let caps := (takes (env.filter fun x => x != n && !ps.contains x) b).eraseDups.reverse
      let k ← modifyGet fun (k, l) => (k, (k + 1, l))
      let b ← outOf called (ps ++ caps) (given n (called k) caps b)
      put_ (called k) (ps ++ caps) b
      outOf called env (given n (called k) caps r)
    else if f.startsWith "@for" then
      let v := (((f.dropWhile (· != ':')).drop 1).splitOn ",").headD "_"
      let as ← xs.dropLast.mapM (outOf called env)
      let b ← outOf called (v :: "_cacc_" :: env) (xs.getLastD (.num 0))
      let caps := (takes (env.filter fun x => x != v && x != "_cacc_") b).eraseDups.reverse
      let k ← modifyGet fun (k, l) => (k, (k + 1, l))
      let n := called k; let more := caps.map E.var
      if f.startsWith "@forl:" then
        put_ n ("__fxs" :: "_cacc_" :: caps) (.mtch (.var "__fxs") [("Nil", [], .var "_cacc_"), ("Cons", [v, "__frest"], .call n (.var "__frest" :: b :: more))])
      else
        put_ n (v :: "__fend" :: "_cacc_" :: caps) (.ite (.bin "<" (.var v) (.var "__fend")) (.call n (.bin "+" (.var v) (.num 1) :: .var "__fend" :: b :: more)) (.var "_cacc_"))
      return .call n (as ++ more)
    else
      -- a loop in a function written in place takes from the parameters of that one too
      let env := if f.startsWith "@fn:" then ((f.drop 4).splitOn ",").filter (· ≠ "") ++ env else env
      return .call f (← xs.mapM (outOf called env))
  | .bin o a b => return .bin o (← outOf called env a) (← outOf called env b)
  | .not a => return .not (← outOf called env a)
  | .field a f => return .field (← outOf called env a) f
  | .ite a b c => return .ite (← outOf called env a) (← outOf called env b) (← outOf called env c)
  | .let_ v a b => return .let_ v (← outOf called env a) (← outOf called (v :: env) b)
  | .list xs => return .list (← xs.mapM (outOf called env))
  | .rec_ xs => return .rec_ (← xs.mapM fun (f, e) => return (f, ← outOf called env e))
  | .upd e xs => return .upd (← outOf called env e) (← xs.mapM fun (f, e) => return (f, ← outOf called env e))
  | .mtch e arms => return .mtch (← outOf called env e) (← arms.mapM fun (p, xs, b) => return (p, xs, ← outOf called (byName p ++ xs.flatMap patVars ++ env) b))
  | e => return e
where
  put_ (n : String) (ps : List String) (b : E) : O Unit :=
    modify fun (k, l) => (k, l ++ [{ name := n, params := ps, types := ps.map fun _ => .mk "?" [], ret := .mk "?" [], body := b }])
  /-- every call of the loop is given what it takes from around it too -/
  given (n g : String) (caps : List String) : E → E
    | .call f xs => let xs := xs.map (given n g caps); if f == n then .call g (xs ++ caps.map .var) else .call f xs
    | .bin o a b => .bin o (given n g caps a) (given n g caps b)
    | .not a => .not (given n g caps a)
    | .field a f => .field (given n g caps a) f
    | .ite a b c => .ite (given n g caps a) (given n g caps b) (given n g caps c)
    | .let_ v a b => .let_ v (given n g caps a) (given n g caps b)
    | .list xs => .list (xs.map (given n g caps))
    | .rec_ xs => .rec_ (xs.map fun (f, e) => (f, given n g caps e))
    | .upd e xs => .upd (given n g caps e) (xs.map fun (f, e) => (f, given n g caps e))
    | .mtch e arms => .mtch (given n g caps e) (arms.map fun (p, xs, b) => (p, xs, given n g caps b))
    | e => e

/-! ## Statements -/
/-- Division of Lume: toward zero. -/
def tdiv (a b : Int) : Int := if 0 ≤ a then (if 0 ≤ b then a / b else -(a / -b)) else (if 0 ≤ b then -(-a / b) else -a / -b)

/-- What a quotient by a written number is, said with no quotient: this is how `omega` is told of it. -/
theorem tdiv_spec (x k : Int) (h : 0 < k) :
    (0 ≤ x ∧ k * tdiv x k ≤ x ∧ x < k * tdiv x k + k) ∨ (x < 0 ∧ x ≤ k * tdiv x k ∧ k * tdiv x k < x + k) := by
  have hk : (0 : Int) ≤ k := by omega
  have h0 : k ≠ 0 := by omega
  unfold tdiv
  by_cases hx : 0 ≤ x
  · rw [if_pos hx, if_pos hk]
    have a := Int.emod_add_ediv x k; have b := Int.emod_nonneg x h0; have c := Int.emod_lt_of_pos x h
    left; exact ⟨hx, by omega, by omega⟩
  · rw [if_neg hx, if_pos hk]
    have a := Int.emod_add_ediv (-x) k; have b := Int.emod_nonneg (-x) h0; have c := Int.emod_lt_of_pos (-x) h
    have d : k * -(-x / k) = -(k * (-x / k)) := Int.mul_neg _ _
    right; exact ⟨by omega, by omega, by omega⟩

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
  /-- of what was asked on ways that are one now: one of each of these holds, and all that stands in it -/
  either : List (List (List T)) := []
  /-- the buffers that were wiped, and may not be used any more -/
  wiped : List T := []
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
  -- the order that the runtime gives, held against 0 from the other side, is written as the source writes it
  let (a, b, c) := if a.lit? == some 0 && (b.text.startsWith "(F_forder " || b.text.startsWith "(F_torder ") then
      (b, a, ([("l", "g"), ("g", "l"), ("le", "ge"), ("ge", "le")].lookup c).getD c) else (a, b, c)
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

/-- Reading and writing a byte of a buffer is written in place by the compiler, and where one of its questions fails the routine of the runtime is called with
    the same things. The questions in place are the ones that the routine asks, and what is done after them is what it does. So the whole is read as the call.
    Only this text, line for line, is taken for it. Where the compiler leaves a question out, because it was asked before, what it would say is asked for here:
    `#odd r` that the word is a small number, `#buf r` that the value was seen to be a buffer (`#isbuf`), `#lit n r` that the word is this number. -/
def buffers (c : Array Line) : Array Line := Id.run do
  let i (o : String) (a : List String) : Line := .ins o a
  let mut out : Array Line := #[]; let mut k := 0; let mut secret := false; let mut kept : List String := []
  let same (at_ : Nat) (l : List Line) : Bool := (List.range l.length).all fun j => match c[at_ + j]?, l[j]? with
    | some (.ins o a), some (.ins p b) => o == p && a == b | some (.lab a), some (.lab b) => a == b | _, _ => false
  while k < c.size do
    let mut done := false
    -- a function that may not show what it is given (`@secret`): it asks once whether all of it is small, with `and`, and stops by reading where nothing is
    if let some (.ins "movq" [s, "%rax"]) := c[k]? then if s.endsWith "(%rbp)" then
      let mut ss := [s]; let mut j := k + 1
      while (match c[j]?, c[j+1]? with | some (.ins "movq" [s, "%rcx"]), some (.ins "andq" ["%rcx", "%rax"]) => s.endsWith "(%rbp)" | _, _ => false) do
        if let some (.ins "movq" [s, _]) := c[j]? then ss := ss ++ [s]
        j := j + 2
      if same j [i "andq" ["$1", "%rax"], i "decq" ["%rax"], i "orq" ["%rsp", "%rax"], i "movq" ["(%rax)", "%rax"]] then
        if let some (.ins "movq" [x, _]) := c[j+4]? then if x != "%rax" then
          for s in ss do out := ((out.push (i "movq" [s, "%rax"])).push (i "testb" ["$1", "%al"])).push (i "jz" ["#fault"])
          -- what was read is of no use to anybody
          out := out.push (i "#gone" ["%rax"]); k := j + 4; secret := true; done := true
    -- from there on every word is `2n+1`, and an operation is one of these
    if !done && secret then
      let ops : List (String × List Line) := [
        ("ct_eq", [i "xorq" ["%rcx", "%rax"], i "movq" ["%rax", "%rcx"], i "negq" ["%rcx"], i "orq" ["%rcx", "%rax"], i "shrq" ["$63", "%rax"], i "xorq" ["$1", "%rax"], i "leaq" ["1(%rax,%rax)", "%rax"]]),
        ("ct_select", [i "xorq" ["%rax", "%rcx"], i "andq" ["%rdx", "%rcx"], i "xorq" ["%rcx", "%rax"]]),
        ("bit_xor", [i "xorq" ["%rcx", "%rax"], i "orq" ["$1", "%rax"]]), ("bit_and", [i "andq" ["%rcx", "%rax"]]), ("bit_or", [i "orq" ["%rcx", "%rax"]]),
        ("mul", [i "sarq" ["$1", "%rax"], i "decq" ["%rcx"], i "imulq" ["%rcx", "%rax"], i "incq" ["%rax"]]),
        ("sub", [i "subq" ["%rcx", "%rax"], i "incq" ["%rax"]]), ("add", [i "decq" ["%rax"], i "addq" ["%rcx", "%rax"]])]
      if let some (n, l) := ops.find? fun (_, l) => same k l then out := out.push (i "#secret" [n]); k := k + l.length; done := true
      else match c[k]?, c[k+1]?, c[k+2]? with
        | some (.ins "sarq" [n, "%rax"]), some (.ins "orq" ["$1", "%rax"]), _ => out := out.push (i "#secret" ["bit_shr", n]); k := k + 2; done := true
        | some (.ins "decq" ["%rax"]), some (.ins "salq" [n, "%rax"]), some (.ins "incq" ["%rax"]) => out := out.push (i "#secret" ["bit_shl", n]); k := k + 3; done := true
        | _, _, _ => pure ()
    -- whether two numbers are the same, asked without a jump: 1 or 0
    if !done && same k [i "xorq" ["%rcx", "%rax"], i "movq" ["%rax", "%rcx"], i "negq" ["%rcx"], i "orq" ["%rcx", "%rax"], i "shrq" ["$63", "%rax"], i "xorq" ["$1", "%rax"]] then
      out := out.push (i "#cteq" []); k := k + 6; done := true
    if !done then if let some (.ins "movq" ["%rsi", "%rax"]) := c[k]? then
      let b? : Option (Bool × String) := match c[k+1]?, c[k+2]? with
        | some (.ins "testb" ["$1", "%al"]), some (.ins "jz" [b]) => some (false, b)
        | some (.ins "sarq" ["$1", "%rax"]), some (.ins "js" [b]) => some (true, b)
        | _, _ => none
      if let some (small, b) := b? then if b.startsWith ".Lb" then
        let e := ".Lc" ++ b.drop 3
        let low : List Line := (if small then [] else [i "testb" ["$1", "%al"], i "jz" [b]]) ++ [i "sarq" ["$1", "%rax"], i "js" [b]]
        let ask := [i "testq" ["%rdi", "%rdi"], i "jz" [b], i "testq" ["$7", "%rdi"], i "jnz" [b], i "cmpb" ["$15", "(%rdi)"], i "jne" [b]]
        let get := [i "cmpq" ["%rcx", "%rax"], i "jge" [b], i "movzbq" ["8(%rdi,%rax)", "%rax"], i "leaq" ["1(%rax,%rax)", "%rax"]]
        let put := [i "cmpq" ["%rcx", "%rax"], i "jge" [b], i "movq" ["%rdx", "%r11"], i "sarq" ["$1", "%r11"], i "jnc" [b], i "testq" ["%r11", "%r11"], i "js" [b],
          i "cmpq" ["$255", "%r11"], i "jg" [b], i "movq" ["%rax", "%rcx"], i "movq" ["%r11", "%rax"], i "movb" ["%al", "8(%rdi,%rcx)"], i "movq" ["%rdi", "%rax"]]
        let u64 := [i "subq" ["$8", "%rcx"], i "cmpq" ["%rcx", "%rax"], i "jg" [b], i "movq" ["8(%rdi,%rax)", "%rax"], i "addq" ["%rax", "%rax"], i "jo" [b], i "incq" ["%rax"]]
        for seen in [false, true] do
          let head := i "movq" ["%rsi", "%rax"] :: low ++ (if seen then [] else ask) ++ [i "movq" ["(%rdi)", "%rcx"], i "shrq" ["$8", "%rcx"]]
          -- a written byte: the number stands two lines after the last question
          let n := match c[k + head.length + 3]? with | some (.ins "movq" [n, "%rax"]) => if n.startsWith "$" && ((n.drop 1).toNat?.any (· ≤ 255)) then n else "" | _ => ""
          let lit := [i "cmpq" ["%rcx", "%rax"], i "jge" [b], i "movq" ["%rax", "%rcx"], i "movq" [n, "%rax"], i "movb" ["%al", "8(%rdi,%rcx)"], i "movq" ["%rdi", "%rax"]]
          for (f, body, asks) in [("buf_get", get, []), ("buf_set", put, []), ("buf_get_u64le", u64, [])] ++ (if n == "" then [] else [("buf_set", lit, [i "#lit" [n, "%rdx"]])]) do
            if done then break
            let l := head ++ body
            if same k l then
              let asks : List Line := (if small then [i "#odd" ["%rsi"]] else []) ++ (if seen then [i "#buf" ["%rdi"]] else []) ++ asks
              -- the call is right after it, or behind the function
              let warm := [i "jmp" [e], .lab b, i "call" [f], .lab e]
              if same (k + l.length) warm then out := ((out ++ asks.toArray).push (i "call" [f])).push (.lab e); k := k + l.length + warm.length; done := true
              else if same (k + l.length) [.lab e] && (List.range c.size).any fun j => same j [.lab b, i "call" [f], i "jmp" [e]] then
                out := (out ++ asks.toArray).push (i "call" [f]); k := k + l.length; done := true
    -- a number of an arena, read or written in spot: the questions are those of the routine, and where one fails the routine is called with the same things
    if !done then
      let at3 := match c[k]? with | some (.ins "movq" ["%r9", "%r11"]) => 3 | _ => 1
      if let some (.ins j1 [b]) := c[k + at3 - (if at3 == 3 then 1 else 0)]? then if (j1 == "jnc" || j1 == "jz") && b.startsWith ".Lb" then
        let e := ".Lc" ++ b.drop 3
        let seal_ : List Line := [i "testq" ["%rdi", "%rdi"], i "jz" [b], i "testq" ["$7", "%rdi"], i "jnz" [b], i "movq" ["(%rdi)", "%rax"], i "cmpq" ["$6163", "%rax"], i "jne" [b],
          i "cmpq" ["16(%rdi)", "%rsi"], i "jne" [b], i "cmpq" ["24(%rdi)", "%rdx"], i "jne" [b], i "movq" ["8(%rdi)", "%rax"], i "andq" ["$6", "%rax"], i "salq" ["$4", "%rax"],
          i "leaq" ["__rt_az_win(%rip)", "%r10"], i "addq" ["%rax", "%r10"], i "movq" ["8(%rdi)", "%rax"], i "cmpq" ["(%r10)", "%rax"], i "jne" [b], i "movq" ["%rsi", "%rax"], i "andq" ["%rdx", "%rax"],
          i "andq" ["%rcx", "%rax"], i "testb" ["$1", "%al"], i "jz" [b], i "movq" ["%rsi", "%rax"], i "orq" ["%rdx", "%rax"], i "orq" ["%rcx", "%rax"], i "js" [b], i "movq" ["16(%r10)", "%rax"],
          i "subq" ["%rsi", "%rax"], i "cmpq" ["%rax", "%rdx"], i "jg" [b], i "movq" ["%rdx", "%rax"], i "subq" ["%rcx", "%rax"]]
        let spot (n : Nat) : List Line := [i "cmpq" [s!"${2 * n}", "%rax"], i "jl" [b], i "movq" ["$0", "24(%r10)"], i "leaq" ["(%rsi,%rcx)", "%rax"], i "sarq" ["$1", "%rax"], i "addq" ["8(%r10)", "%rax"]]
        let half_ := [i "movq" ["%r9", "%r11"], i "sarq" ["$1", "%r11"], i "jnc" [b]]
        let warm (f : String) := [i "jmp" [e], .lab b, i "call" [f], .lab e]
        -- how many bytes, as the call is told in `r8`, is the line before, or the one before that
        let told (n : Nat) (back : Nat) : Bool := k ≥ back && same (k - back) [i "movq" [s!"${2 * n + 1}", "%r8"]]
        let all_ : List (String × List Line × Bool) := [
          ("__lume_arena_get", seal_ ++ spot 1 ++ [i "movzbq" ["-1(%rax)", "%rax"], i "leaq" ["1(%rax,%rax)", "%rax"]], told 1 1),
          ("__lume_arena_get", seal_ ++ spot 8 ++ [i "movq" ["-1(%rax)", "%rax"], i "addq" ["%rax", "%rax"], i "jo" [b], i "incq" ["%rax"]], told 8 1),
          ("__lume_arena_put", half_ ++ [i "testq" ["%r11", "%r11"], i "js" [b], i "cmpq" ["$255", "%r11"], i "jg" [b]] ++ seal_ ++ spot 1 ++
            [i "movq" ["%rax", "%r10"], i "movq" ["%r11", "%rax"], i "movb" ["%al", "-1(%r10)"], i "movq" ["%r9", "%rax"]], told 1 2),
          ("__lume_arena_put", half_ ++ seal_ ++ spot 8 ++ [i "movq" ["%r11", "-1(%rax)"], i "movq" ["%r9", "%rax"]], told 8 2)]
        for (f, l, ok) in all_ do
          if !done && ok && same k (l ++ warm f) then out := (out.push (i "call" [f])).push (.lab e); k := k + l.length + 4; done := true
    -- what is owned here is written in the list of what is to be given back if the program stops, and taken off it: nothing of that is seen by the program
    if !done then if let (some (.ins "movq" ["__rt_cu(%rip)", "%rax"]), some (.ins "movq" ["%rax", a]), some (.ins "movq" ["%rax", b])) := (c[k]?, c[k+1]?, c[k+4]?) then
      if a.endsWith "(%rbp)" && b.endsWith "(%rbp)" && a != b && same k [i "movq" ["__rt_cu(%rip)", "%rax"], i "movq" ["%rax", a], i "leaq" [a, "%rax"], i "movq" ["%rax", "__rt_cu(%rip)"], i "movq" ["%rax", b]] then
        kept := b :: kept; out := out.push (i "#gone" ["%rax"]); k := k + 5; done := true
    if !done then if let (some (.ins "movq" [b, "%rax"]), some (.ins "je" [x])) := (c[k]?, c[k+3]?) then if kept.contains b && x.startsWith ".Lcue" then
      let y := ".Lcux" ++ x.drop 5
      let l := [i "movq" [b, "%rax"], i "movq" ["__rt_cu(%rip)", "%rcx"], i "cmpq" ["%rcx", "%rax"], i "je" [x], i "movq" ["%rax", "%rdi"], i "call" ["__lume_cu_off"], i "jmp" [y], .lab x,
        i "movq" ["0(%rax)", "%rcx"], i "movq" ["%rcx", "__rt_cu(%rip)"], i "movq" ["$1", "%rax"], .lab y]
      if same k l then
        for r in ["%rdi", "%rsi", "%rdx", "%rcx", "%r8", "%r9", "%r10", "%r11"] do out := out.push (i "#gone" [r])
        out := out.push (i "movq" ["$1", "%rax"]); k := k + l.length; done := true
    -- a list that only grows in a loop is kept in a form that can be written to (`tnode`), and made a list again after (`tfin`): it stands for the list all the way
    if !done then if let some (.ins "call" [g]) := c[k]? then if g == "__lume_p_tnode" || g == "__lume_p_tfin" then
      out := out.push (i "movq" ["%rdi", "%rax"])
      for r in ["%rdi", "%rsi", "%rdx", "%rcx", "%r8", "%r9", "%r10", "%r11"] do out := out.push (i "#gone" [r])
      k := k + 1; done := true
    -- what is read of it in that form is what is read of the list. In the library, where these are functions of the source, they stay
    if !done then if let some (.ins "call" [g]) := c[k]? then if (g == "__lume_p_aget" || g == "__lume_p_tlen") && !(c.any fun l => match l with | .lab l => l.startsWith ".Ltail___lume_" || l.startsWith ".Lloop___lume_" | _ => false) then
      out := out.push (i "call" [if g == "__lume_p_aget" then "lidx" else "#tlen"]); k := k + 1; done := true
    if !done then if let some (.ins "movq" [x, "%rcx"]) := c[k+2]? then
      if x.endsWith "(%rbp)" && same k [i "leaq" ["__c_Nil_0(%rip)", "%rsi"], i "movq" ["$17", "%rdx"], i "movq" [x, "%rcx"], i "call" ["__lume_p_pset"]] then
        out := (out.push (i "movq" [x, "%rsi"])).push (i "call" ["__lume_p_push"]); k := k + 4; done := true
    -- the same with the value worked out last
    if !done then if let some (.ins "movq" [x, "%rdi"]) := c[k+1]? then
      if x.endsWith "(%rbp)" && same k [i "movq" ["%rax", "%rcx"], i "movq" [x, "%rdi"], i "leaq" ["__c_Nil_0(%rip)", "%rsi"], i "movq" ["$17", "%rdx"], i "call" ["__lume_p_pset"]] then
        out := ((out.push (i "movq" ["%rax", "%rsi"])).push (i "movq" [x, "%rdi"])).push (i "call" ["__lume_p_push"]); k := k + 5; done := true
    -- a call of the system: the six things have to be small numbers, and are given to the system as it wants them; the numbers 57 and 58 begin a process
    if !done then if let (some (.ins "movq" ["%rdi", "%rax"]), some (.ins "je" [x])) := (c[k]?, c[k+16]?) then
      if x.startsWith ".Lsx" then
        let (y, z) := (".Lsy" ++ x.drop 4, ".Lsz" ++ x.drop 4)
        let six := ["%rdi", "%rsi", "%rdx", "%rcx", "%r8", "%r9"]
        let l := [i "movq" ["%rdi", "%rax"]] ++ (six.drop 1).map (i "andq" [·, "%rax"]) ++ [i "andq" ["$1", "%rax"], i "testq" ["%rax", "%rax"], i "jz" ["__rt_need_int"]]
          ++ six.map (i "sarq" ["$1", ·]) ++ [i "cmpq" ["$57", "%rdi"], i "je" [x], i "cmpq" ["$58", "%rdi"], i "jne" [y], .lab x, i "movq" ["%rdi", "%rax"], i "movq" ["%rsi", "%rdi"],
            i "movq" ["%rdx", "%rsi"], i "movq" ["%rcx", "%rdx"], i "movq" ["%r8", "%r10"], i "movq" ["%r9", "%r8"], i "xorq" ["%r9", "%r9"], i "syscall" [], i "jmp" [z],
            .lab y, i "call" ["__rt_sysc"], .lab z, i "movq" ["%rax", "%rdi"], i "call" ["mkint"]]
        if same k l then out := out.push (i "call" ["sys_call"]); k := k + l.length; done := true
    if !done then if let (some (.ins "testq" ["%rax", "%rax"]), some (.ins "jz" [b])) := (c[k]?, c[k+1]?) then
      if b.startsWith ".Lba" then
        -- where the bytes of a buffer lie
        let e := ".Lbz" ++ b.drop 4
        let l := [i "testq" ["%rax", "%rax"], i "jz" [b], i "testq" ["$7", "%rax"], i "jnz" [b], i "cmpb" ["$15", "(%rax)"], i "jne" [b], i "leaq" ["8(%rax)", "%rdi"], i "call" ["mkint"], i "jmp" [e],
          .lab b, i "leaq" ["__rt_nbuf_msg(%rip)", "%r8"], i "jmp" ["__rt_die3"], .lab e]
        if same k l then out := ((out.push (i "movq" ["%rax", "%rdi"])).push (i "call" ["buf_addr"])).push (.lab e); k := k + l.length; done := true
      else
        -- whether a value is a buffer, asked before a loop
        let l := [i "testq" ["%rax", "%rax"], i "jz" [b], i "testb" ["$7", "%al"], i "jnz" [b], i "cmpb" ["$15", "(%rax)"], i "jne" [b]]
        if same k l then out := out.push (i "#isbuf" [b]); k := k + l.length; done := true
    if !done then
      if let some x := c[k]? then out := out.push x
      k := k + 1
  return out

/-- From Lume 1.3 on a function that gives two buffers away, one of them to be changed, asks first that they are not the same one, and stops with a text that says so when
    they are. Such a question is only taken for one where its lines can do nothing else: they write nothing but registers that no caller counts on, what they put on the stack
    they take off again, they call only what looks (`__lume_isbuf`, `eqv`, `mkint`) and `ctfail`, which stops, and every way that comes out at the end has a 1.
    So whoever passes it has a 1 in `%rax`, and this is what stands for it. That the program may stop there is not in the source, and is said beside the proofs. -/
def sameBuffer (c : Array Line) : Array Line := Id.run do
  if !c.any fun l => match l with | .ins "call" ["__lume_isbuf"] => true | _ => false then return c
  let free := ["%rax", "%rdi", "%rsi", "%rcx", "%rdx", "%r8", "%r9", "%r10", "%r11"]
  let mut out := #[]; let mut k := 0
  while k < c.size do
    let mut to := none
    if let (some (.ins "movq" [_, "%rdi"]), some (.ins "call" ["__lume_isbuf"])) := (c[k]?, c[k+1]?) then
      let some (.ins _ [e]) := (List.range 12).findSome? fun j => match c[k + 2 + j]? with | some (.ins "jne" [l]) => if l.startsWith ".Le" then c[k + 2 + j]? else none | _ => none
        | out := out.push c[k]!; k := k + 1; continue
      let stop := ".Lx" ++ e.drop 3
      let some n := (List.range 200).findSome? fun j => match c[k + j]? with | some (.lab l) => if l == stop then some j else none | _ => none
        | out := out.push c[k]!; k := k + 1; continue
      let block := (List.range n).filterMap fun j => c[k + j]?
      let labs := stop :: block.filterMap fun l => match l with | .lab l => some l | _ => none
      let mut good := block.any fun l => match l with | .ins "call" ["ctfail"] => true | _ => false
      let mut depth := 0; let mut one := false; let mut ended := false
      for l in block do
        match l with
        | .lab l =>
          -- who comes from above to the end of a question has a 1
          if l.startsWith ".Lx" && !(one || ended) then good := false
          if (l.startsWith ".Lx" || l.startsWith ".Le") && depth != 0 then good := false
          one := l.startsWith ".Lx"; ended := false
        | .ins "movq" [s, d] => if !free.contains d || s == "%rsp" then good := false
                                one := s == "$1" && d == "%rax"; ended := false
        | .ins "leaq" [_, d] => if !free.contains d then good := false
                                one := false; ended := false
        | .ins "pushq" _ => depth := depth + 1; one := false; ended := false
        | .ins "popq" [d] => if depth == 0 || !free.contains d then good := false
                             depth := depth - 1; one := false; ended := false
        | .ins "call" [f] => if !["__lume_isbuf", "eqv", "mkint", "ctfail"].contains f then good := false
                             one := false; ended := f == "ctfail"
        | .ins o [l] =>
          if !o.startsWith "j" then good := false
          else if l == "__rt_die3" then pure ()
          else if !labs.contains l then good := false
          else if l.startsWith ".Lx" && (!(one || ended) || o != "jmp" || depth != 0) then good := false
          if o == "jmp" then ended := true
        | .ins o _ => if !["testq", "testb", "cmpq", "cmpb"].contains o then good := false
                      ended := false
      if good && one && depth == 0 then to := some (k + n + 1)
    match to with
    | some j => out := out.push (.ins "movq" ["$1", "%rax"]); k := j
    | none => out := out.push c[k]!; k := k + 1
  return out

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
      else out := (name, buffers (sameBuffer cur)) :: out; name := n; cur := #[]
    else if t.startsWith "." then continue
    else
      let op := t.takeWhile (fun c => !c.isWhitespace)
      cur := cur.push (.ins op (splitArgs (t.drop op.length)))
  return (name, buffers (sameBuffer cur)) :: out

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

/-- What was looked through already, of what is there before a claim is made, and rests on nothing that is not allowed. -/
initialize sound : IO.Ref (Std.HashSet Name) ← IO.mkRef {}
/-- Everything that a theorem is made of, down to the axioms: one that is not allowed, or nothing. `base` is what was there before the theorem. -/
def restsOn (base env : Environment) (n : Name) : IO (Option Name) := do
  let mut todo := [n]; let mut seen : Std.HashSet Name := {}
  let known ← sound.get
  while !todo.isEmpty do
    let c := todo.headD .anonymous; todo := todo.tail
    if known.contains c || seen.contains c then continue
    seen := seen.insert c
    let go (es : List Expr) (todo : List Name) : List Name := es.foldl (fun t e => e.getUsedConstants.toList ++ t) todo
    match env.find? c with
    | some (.axiomInfo v) => if allowed.contains c then todo := go [v.type] todo else return some c
    | some (.defnInfo v) => todo := go [v.type, v.value] todo
    | some (.thmInfo v) => todo := go [v.type, v.value] todo
    | some (.opaqueInfo v) => todo := go [v.type, v.value] todo
    | some (.quotInfo _) => pure ()
    | some (.ctorInfo v) => todo := go [v.type] todo
    | some (.recInfo v) => todo := go [v.type] todo
    | some (.inductInfo v) => todo := go [v.type] (v.ctors ++ todo)
    | none => return some c
  let l := seen.toList.filter base.contains
  if !l.isEmpty then sound.modify fun s => l.foldl (·.insert ·) s
  return none

/-- States a claim, has Lean make a proof with the tactic and its kernel check it (`addDecl`), and looks what the proof rests on. -/
def prove (i : Nat) (fs : List (String × Nat)) (vars : List String) (stmt : T) (by_ : String := "asm_auto") (beats : Nat := 400000) : CommandElabM (Except String Unit) := do
  let id := Name.mkSimple s!"path{i}"
  -- the name of a long value of which nothing more is said: the claim is made for every number in its place
  let long (w : String) : Bool := w.length > 5 && (w.startsWith "d" || w.startsWith "u") && (w.drop 1).all (·.isDigit)
  let vars := vars ++ ((stmt.split fun c => !(c.isAlphanum || c == '_')).filter fun w => long w && !vars.contains w).eraseDups
  let named_ (f : String) : String := if f.startsWith "W_" || f.startsWith "F_" then f else "F_" ++ f
  let all (l : List String) : String := if l.isEmpty then "" else s!"∀ {" ".intercalate l}, "
  let text := all (fs.map fun (f, n) => s!"({named_ f} : {String.join (List.replicate n "Int → ")}Int)") ++ all (vars.map fun v => s!"({v} : Int)") ++ stmt
  let tactic := if fs.isEmpty then s!"({by_})" else s!"(intro {" ".intercalate (fs.map (named_ ·.1))}; ({by_}))"
  let before ← get
  match Parser.runParserCategory before.env `term text, Parser.runParserCategory before.env `tactic tactic with
  | .error e, _ => return .error s!"a statement Lean does not read: {e}"
  | _, .error e => return .error s!"a tactic Lean does not read: {e}"
  | .ok t, .ok tac =>
    let act : TermElabM (Except String Unit) := do
      let type ← Term.elabType t
      Term.synthesizeSyntheticMVarsNoPostponing
      let type ← instantiateMVars type
      let goal ← Meta.mkFreshExprSyntheticOpaqueMVar type
      let left ← Tactic.run goal.mvarId! (Tactic.withoutRecover (Tactic.evalTactic tac))
      if let g :: _ := left then return .error s!"unsolved goals {← (MessageData.ofGoal g).toString}"
      let value ← instantiateMVars goal
      if type.hasMVar || value.hasMVar || type.hasFVar || value.hasFVar then return .error "a proof that is not whole"
      addDecl (.thmDecl { name := id, levelParams := [], type, value })
      match ← restsOn before.env (← getEnv) id with
      | some a => return .error s!"rests on {a}"
      | none => return .ok ()
    let r : Except String Unit ← try
        liftCoreM <| withTheReader Core.Context (fun c => { c with maxHeartbeats := beats * 1000 }) <| Core.withCurrHeartbeats <| Meta.MetaM.run' <| Term.TermElabM.run' <| Term.withoutErrToSorry act
      catch e => pure (.error (← e.toMessageData.toString))
    set before
    return match r with | .error e => .error (e.take 30000) | _ => r

/-- What was read already of the relations on a way, for `LumeSource`: the same long texts come again and again. -/
initialize readAlready : IO.Ref (Std.HashMap String (Option (String × Char × String))) ← IO.mkRef {}

/-- Until when, in milliseconds of the clock, the ways are followed; 0: no matter how long. A function of nothing but its arguments for all that is proven: what is asked of the
clock is only when to give up. -/
initialize followUntil : IO.Ref Nat ← IO.mkRef 0
-- the number is looked at, or the compiler would ask the clock only once
@[noinline] def overTime (n : Nat) : IO Bool := do let u ← followUntil.get; let now ← IO.monoMsNow; return n != 1000000007 && u != 0 && now > u
unsafe def isOverNow (n : Nat) : Bool := match unsafeIO (overTime n) with | .ok b => b | .error _ => false
@[implemented_by isOverNow] opaque isOver (n : Nat) : Bool

/-- The names in a text. -/
def namesIn (vars : List String) (t : T) : List String :=
  let ws : Std.HashSet String := (t.split fun c => !(c.isAlphanum || c == '_')).foldl (·.insert ·) {}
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
  -- in one go: each bracket that is open, and for a call its place in the answer and where the part of it that is read now begins
  let mut out : Array (T × List T) := #[]; let mut open_ : List (Option (Nat × String.Pos × Array T)) := []; let mut p : String.Pos := 0
  let done_ (out : Array (T × List T)) (f : Option (Nat × String.Pos × Array T)) (p : String.Pos) : Array (T × List T) := match f with
    | some (k, b, l) => let l := (l.push (t.extract b p)).toList; out.set! k (l.head!, l.tail!)
    | none => out
  while p < t.endPos do
    let c := t.get p; let n := t.next p
    if c == '(' then
      let d := t.get n
      if (d == 'F' || d == 'W') && t.get (t.next n) == '_' then open_ := some (out.size, n, #[]) :: open_; out := out.push ("", [])
      else open_ := none :: open_
    else if c == ')' then match open_ with
      | f :: r => out := done_ out f p; open_ := r
      | [] => pure ()
    else if c == ' ' then match open_ with
      | some (k, b, l) :: r => open_ := some (k, n, l.push (t.extract b p)) :: r
      | _ => pure ()
    p := n
  for f in open_ do out := done_ out f t.endPos
  return out.toList.reverse

/-- The thing at `k` of a list that is written out up to there. -/
partial def thingAt (t : T) (k : Nat) : Option T :=
  if !t.startsWith "(F_con_Cons " then none else
  match (callsIn t).find? fun (f, xs) => t == s!"({f} {" ".intercalate xs})" with
  | some (_, [a, b]) => if k == 0 then some a else thingAt b (k - 1)
  | _ => none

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
