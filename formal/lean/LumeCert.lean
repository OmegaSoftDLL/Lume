/-
  formal/lean/LumeCert.lean: the judge from outside for the certificates of Lume.

  `LUME_CERT=app.cert.json lean formal/lean/LumeCert.lean`

  It reads what `lume certify` writes, makes a Lean theorem of every proof term and has Lean prove it from nothing. Nothing of
  Lume runs here: not lumec, not lcaas, not lcert. A term is confirmed only when Lean's kernel accepts the theorem and it rests on
  no axiom but the three of Lean. What this file cannot read is an error, never a pass.

  What a confirmation says: the formula in the certificate is true of all integers (and, for an induction, of every case that is
  written). What it does not say: that the formula is what the source means, that no case is missing, or anything about the
  machine code. The first two are what `lcert --check-source` does, inside Lume.

  Lume's `/` cuts toward zero: `ldiv` below, equal to Lean's `Int.tdiv`; a written divisor is read only when it is positive.
  A call that is not computed here (a function of the program, `select`) is any number at all: a term that holds only
  thanks to what that call does is refused, not passed. Of `bit_and` only the range under a mask is used, of `bit_xor` that
  its order is free and that the same key twice undoes it; for that one the names are numbers of 64 bits, as they are in Lume. Its own tests are in `tests/`: every term of accept.json has to be
  confirmed, none of refuse.json, and empty.json has to be reported EMPTY.
-/
import Lean
open Lean Elab Command Meta

namespace LumeCert

/-- Division as Lume computes it, for a written divisor. -/
def ldiv (a k : Int) : Int := if 0 ≤ a then a / k else -((-a) / k)
/-- The remainder as Lume computes it: it has the sign of `a`. -/
def lmod (a k : Int) : Int := a - k * ldiv a k

theorem ldiv_is_tdiv (a : Int) (k : Nat) : ldiv a k = Int.tdiv a k := by
  unfold ldiv
  split
  · next h => obtain ⟨n, rfl⟩ := Int.eq_ofNat_of_zero_le h; rfl
  · next h =>
    have h' : 0 ≤ -a := by omega
    obtain ⟨n, hn⟩ := Int.eq_ofNat_of_zero_le h'
    have ha : a = -(n : Int) := by omega
    subst ha
    rw [Int.neg_neg, Int.neg_tdiv]
    rfl

/-- Division and remainder by a number that is not written: Lean's own, that cut toward zero as well. `/ 0` stops a program of Lume
    before it has a value; here it has the value 0, so a term must not be true thanks to it: the fact below asks `0 < b`. -/
def vdiv (a b : Int) : Int := Int.tdiv a b
def vmod (a b : Int) : Int := Int.tmod a b
/-- The low bits `2^k - 1` of a number in two's complement are its floor remainder; an arithmetic shift right is its floor division. -/
def low (a m : Int) : Int := a % m
def shr (a m : Int) : Int := a / m
/-- A shift left is a product while nothing is lost; past that it is `u`, a number nobody knows. -/
def shl (a m u : Int) : Int := if 0 ≤ a ∧ a * m < 9223372036854775808 then a * m else u
/-- The bit operations of the machine, on 64 bits in two's complement. -/
def band (a b : Int) : Int := (BitVec.ofInt 64 a &&& BitVec.ofInt 64 b).toInt
def bor (a b : Int) : Int := (BitVec.ofInt 64 a ||| BitVec.ofInt 64 b).toInt
def bxor (a b : Int) : Int := (BitVec.ofInt 64 a ^^^ BitVec.ofInt 64 b).toInt
/-- `ct_eq`, the comparison in constant time, as a number. -/
def cteq (a b : Int) : Int := if a = b then 1 else 0
/-- A length: some number that is not negative. -/
def len (a : Int) : Int := if 0 ≤ a then a else -a

/-! ## S-expressions -/
inductive Sx where
  | atom : String → Sx
  | list : List Sx → Sx
  deriving Inhabited, BEq

partial def Sx.toStr : Sx → String
  | .atom s => s
  | .list xs => "(" ++ " ".intercalate (xs.map Sx.toStr) ++ ")"

partial def tokens (cs : List Char) (cur : List Char) (acc : Array String) : Array String :=
  let push := if cur.isEmpty then acc else acc.push (String.mk cur.reverse)
  match cs with
  | [] => push
  | '(' :: r => tokens r [] (push.push "(")
  | ')' :: r => tokens r [] (push.push ")")
  | '"' :: r => text r (push) ['"']
  | c :: r => if c.isWhitespace then tokens r [] push else tokens r (c :: cur) acc

where
  /-- a text in quotes is one word, whatever is in it -/
  text (cs : List Char) (acc : Array String) (w : List Char) : Array String :=
    match cs with
    | [] => acc.push "(" -- a text that does not end: the parenthesis makes the term not end either
    | '\\' :: c :: r => text r acc (c :: '\\' :: w)
    | '"' :: r => tokens r [] (acc.push (String.mk ('"' :: w).reverse))
    | c :: r => text r acc (c :: w)

/-- The number of bytes of a written text, when it is plain and its escapes are the usual ones. -/
def textLen (s : String) : Option Nat :=
  let rec go : List Char → Nat → Option Nat
    | ['"'], n => some n
    | '\\' :: c :: r, n => if c == 'n' || c == 't' || c == 'r' || c == '"' || c == '\\' then go r (n + 1) else none
    | c :: r, n => if c.toNat < 128 && c != '"' then go r (n + 1) else none
    | [], _ => none
  match s.toList with
  | '"' :: r => go r 0
  | _ => none

/-- One expression and nothing after it. -/
def parse (s : String) : Except String Sx := Id.run do
  let mut stack : List (List Sx) := []
  let mut done : Option Sx := none
  for t in tokens s.toList [] #[] do
    if done.isSome then return .error "text after the term"
    if t == "(" then stack := [] :: stack
    else
      let mut x := Sx.atom t
      if t == ")" then
        match stack with
        | [] => return .error "a parenthesis too many"
        | top :: rest => x := .list top.reverse; stack := rest
      match stack with
      | [] => done := some x
      | top :: rest => stack := (x :: top) :: rest
  match done, stack with
  | some x, [] => return .ok x
  | _, _ => return .error "the term does not end"

partial def Sx.has (v : String) : Sx → Bool
  | .atom s => s == v
  | .list xs => xs.any (Sx.has v)
/-- `w` for the free `v`s; `w` holds no name that a `let` or a range inside may bind (the callers see to it). -/
partial def Sx.subst (v : String) (w : Sx) : Sx → Sx
  | .atom s => if s == v then w else .atom s
  | .list [.atom "let", .atom n, e, x] => .list [.atom "let", .atom n, Sx.subst v w e, if n == v then x else Sx.subst v w x]
  | .list [.atom q, .atom n, lo, hi, x] =>
    if q == "forall_range" || q == "exists_range" then
      .list [.atom q, .atom n, Sx.subst v w lo, Sx.subst v w hi, if n == v then x else Sx.subst v w x]
    else .list [.atom q, Sx.subst v w (.atom n), Sx.subst v w lo, Sx.subst v w hi, Sx.subst v w x]
  | .list xs => .list (xs.map (Sx.subst v w))

/-! ## From a term to a statement of Lean -/
def isNum (s : String) : Option Int := s.toInt?
def isName (s : String) : Bool :=
  !s.isEmpty && (s.get 0).isAlpha || s.startsWith "_" || s.startsWith "?"
/-- every name of the certificate gets a name of its own here, so no name of Lean can be meant by it -/
def nameOf (s : String) : TSyntax `ident := mkIdent (.str .anonymous ("«" ++ s ++ "»"))

def cmpOps : List String := ["==", "!=", ">=", "<=", ">", "<", "and", "or", "not", "implies", "true", "false", "forall_range",
  "exists_range", "sep_disjoint"]
partial def isProp : Sx → Bool
  | .atom s => s == "true" || s == "false"
  | .list (.atom "if" :: _ :: t :: _) => isProp t
  | .list [.atom "let", _, _, b] => isProp b
  | .list (.atom op :: _) => cmpOps.contains op
  | _ => false

def _root_.Nat.isPowerOfTwo' (n : Nat) : Bool := (List.range 64).any (2 ^ · == n)

mutual
partial def int (b : List String) : Sx → StateT (Array String) CommandElabM Term
  | .atom s => do
    match isNum s with
    | some n => let k := Syntax.mkNumLit (toString n.natAbs)
                if n < 0 then `((-$k : Int)) else `(($k : Int))
    | none =>
      if !isName s || cmpOps.contains s then throwError "not a number: {s}"
      unless b.contains s do modify fun a => if a.contains s then a else a.push s
      return nameOf s
  | .list [.atom "+", x, y] => do let l ← int b x; let r ← int b y; `(($l + $r : Int))
  | .list [.atom "-", x, y] => do let l ← int b x; let r ← int b y; `(($l - $r : Int))
  | .list [.atom "-", x] => do let l ← int b x; `((-$l : Int))
  | .list [.atom "*", x, y] => do let l ← int b x; let r ← int b y; `(($l * $r : Int))
  | .list [.atom "/", x, .atom k] => cut b "/" x k
  | .list [.atom "%", x, .atom k] => cut b "%" x k
  | .list [.atom "count", .atom v] => do
    match textLen v with
    | some n => `(($(Syntax.mkNumLit (toString n)) : Int))
    | none => let n ← unknown b (.list [.atom "count", .atom v]); `((len $n : Int))
  | .list [.atom op, x, y] => do
    let written (s : Sx) : Option Nat := match s with
      | .atom k => (isNum k).bind fun n => if n < 0 then none else some n.toNat
      | _ => none
    let two (f : Name) : StateT (Array String) CommandElabM Term := do
      let l ← int b x; let r ← int b y; `(($(mkCIdent f) $l $r : Int))
    if op == "/" || op == "%" then
      let l ← int b x; let d ← int b y
      if op == "/" then `((vdiv $l $d : Int)) else `((vmod $l $d : Int))
    else if op == "bit_and" || op == "bv_and" then
      match written y with
      | some m => if (m + 1).isPowerOfTwo' && m < 2 ^ 62 then do
                    let l ← int b x; `((low $l $(Syntax.mkNumLit (toString (m + 1))) : Int))
                  else two ``band
      | none => two ``band
    else if op == "bit_or" || op == "bv_or" then two ``bor
    else if op == "bit_xor" || op == "bv_xor" then two ``bxor
    else if op == "ct_eq" then two ``cteq
    else if op == "bit_shr" || op == "bv_shr" then
      match written y with
      | some k => if k < 63 then do let l ← int b x; `((shr $l $(Syntax.mkNumLit (toString (2 ^ k))) : Int))
                  else unknown b (.list [.atom op, x, y])
      | none => unknown b (.list [.atom op, x, y])
    else if op == "bit_shl" || op == "bv_shl" then
      let u ← unknown b (.list [.atom op, x, y])
      match written y with
      | some k => if k < 62 then do let l ← int b x; `((shl $l $(Syntax.mkNumLit (toString (2 ^ k))) $u : Int)) else return u
      | none => return u
    else unknown b (.list [.atom op, x, y])
  | .list [.atom "if", c, x, y] => do
    if isProp x || isProp y then throwError "a truth value used as a number"
    let p ← prop b c; let l ← int b x; let r ← int b y
    `((if $p then $l else $r : Int))
  | .list [.atom "let", .atom v, x, y] => do
    if isProp x then throwError "a truth value under a name"
    let e ← int b x; let r ← int (v :: b) y
    `((let $(nameOf v) : Int := $e; $r))
  | .list (.atom op :: xs) => unknown b (.list (.atom op :: xs))
  | t => throwError "not read as a number: {t.toStr.take 80}"
/-- A call this file does not compute (a function of the program, `bit_xor`, `select`) is any number at all, the same one wherever the
    same text stands. A term true of every number is true of that one, so this can only refuse too much. -/
partial def unknown (b : List String) : Sx → StateT (Array String) CommandElabM Term
  | .list (.atom op :: xs) => do
    let t := Sx.list (.atom op :: xs)
    if isProp t || !isName op || op == "let" || op == "if" then throwError "not read as a number: {t.toStr.take 80}"
    if b.any t.has then throwError "a call over a name that is bound: {t.toStr.take 80}"
    let n := t.toStr
    modify fun a => if a.contains n then a else a.push n
    return nameOf n
  | t => throwError "not read as a number: {t.toStr.take 80}"
partial def cut (b : List String) (op : String) (x : Sx) (k : String) : StateT (Array String) CommandElabM Term := do
    match isNum k with
    | some n => if n ≤ 0 then throwError "divisor {k}"
                let d := Syntax.mkNumLit (toString n.natAbs)
                let l ← int b x
                if op == "/" then `((ldiv $l $d : Int)) else `((lmod $l $d : Int))
    | none => let l ← int b x; let d ← int b (.atom k)
              if op == "/" then `((vdiv $l $d : Int)) else `((vmod $l $d : Int))
partial def prop (b : List String) : Sx → StateT (Array String) CommandElabM Term
  | .atom "true" => `(True)
  | .atom "false" => `(False)
  | .list [.atom "and"] => `(True)
  | .list [.atom "and", x] => prop b x
  | .list [.atom "and", x, y] => do let l ← prop b x; let r ← prop b y; `(($l ∧ $r))
  | .list (.atom "and" :: x :: rest) => do let l ← prop b x; let r ← prop b (.list (.atom "and" :: rest)); `(($l ∧ $r))
  | .list [.atom "or", x, y] => do let l ← prop b x; let r ← prop b y; `(($l ∨ $r))
  | .list [.atom "not", x] => do let l ← prop b x; `((¬ $l))
  | .list [.atom "implies", x, y] => do let l ← prop b x; let r ← prop b y; `((¬ $l ∨ $r))
  | .list [.atom "if", c, x, y] => do
    let p ← prop b c; let l ← prop b x; let r ← prop b y
    `((($p ∧ $l) ∨ (¬ $p ∧ $r)))
  | .list [.atom "let", .atom v, x, y] => do
    if isProp x then throwError "a truth value under a name"
    let e ← int b x; let r ← prop (v :: b) y
    `((∀ $(nameOf v) : Int, $(nameOf v) = $e → $r))
  | .list [.atom "forall_range", .atom v, lo, hi, p] => do
    let l ← int b lo; let h ← int b hi; let q ← prop (v :: b) p
    `((∀ $(nameOf v) : Int, $l ≤ $(nameOf v) → $(nameOf v) ≤ $h → $q))
  | .list [.atom "sep_disjoint", x, y] => do let l ← int b x; let r ← int b y; `(($l ≠ $r))
  | .list [.atom op, x, y] => do
    if isProp x || isProp y then
      -- `(== A k)` with A a truth value and k a written number says A (k is 1) or not A (k is 0)
      let one (s : Sx) : StateT (Array String) CommandElabM Term := do
        if isProp s then prop b s else match s with
          | .atom k => match isNum k with
            | some n => if n == 0 then `(False) else if n == 1 then `(True) else throwError "a truth value beside {k}"
            | none => throwError "a truth value beside {k}"
          | _ => throwError "a truth value beside a number"
      let l ← one x; let r ← one y
      match op with
      | "==" => return ← `((($l ∧ $r) ∨ (¬ $l ∧ ¬ $r)))
      | "!=" => return ← `((($l ∧ ¬ $r) ∨ (¬ $l ∧ $r)))
      | _ => throwError "{op} over truth values"
    -- a written text may only be compared for being the same: it is some number, the same one for the same text
    let side (s : Sx) : StateT (Array String) CommandElabM Term := match s with
      | .atom t => if t.startsWith "\"" && (op == "==" || op == "!=") then do
                     modify fun a => if a.contains t then a else a.push t
                     return nameOf t
                   else int b s
      | _ => int b s
    let l ← side x; let r ← side y
    match op with
    | "==" => `(($l = $r)) | "!=" => `(($l ≠ $r)) | ">=" => `(($l ≥ $r))
    | "<=" => `(($l ≤ $r)) | ">" => `(($l > $r)) | "<" => `(($l < $r))
    | _ => throwError "not read: {op}"
  -- a name used as a statement is a truth value, 0 or 1 where it is used as a number; a written number says whether it is 0
  | .atom s => match isNum s with
    | some n => if n == 0 then `(False) else if n == 1 then `(True) else throwError "not read as a statement: {s}"
    | none => if !isName s || cmpOps.contains s then throwError "not read as a statement: {s}" else do let x ← int b (.atom s); `(($x ≠ 0))
  | t => throwError "not read as a statement: {t.toStr.take 80}"
end

partial def Sx.binds : Sx → Bool
  | .list (.atom o :: xs) => o == "let" || o == "forall_range" || o == "exists_range" || xs.any Sx.binds
  | .list xs => xs.any Sx.binds
  | _ => false

/-- Where a term has to be shown (never where it is assumed), a `forall_range` and a `let` speak of one more name, with a hypothesis
    on it. `exists_range` becomes the five numbers Lume's kernel tries: that one of them does it is more than the term asks for, so
    confirming it confirms the term. Anywhere else `exists_range` is not read. -/
partial def shown : Sx → StateT Nat (Except String) Sx
  | .list [.atom "implies", h, c] => return .list [.atom "implies", ← assumed h, ← shown c]
  | .list (.atom "and" :: xs) => return .list (.atom "and" :: (← xs.mapM shown))
  | .list [.atom "or", x, y] => return .list [.atom "or", ← shown x, ← shown y]
  | .list [.atom "if", c, x, y] => return .list [.atom "if", ← assumed c, ← shown x, ← shown y]
  | .list [.atom "let", .atom v, e, x] => do
    if isProp e then throw "a truth value under a name"
    let n ← fresh v
    return .list [.atom "implies", .list [.atom "==", n, ← assumed e], ← shown (Sx.subst v n x)]
  | .list [.atom "forall_range", .atom v, lo, hi, x] => do
    let n ← fresh v
    return .list [.atom "implies", .list [.atom "and", .list [.atom ">=", n, ← assumed lo], .list [.atom "<=", n, ← assumed hi]], ← shown (Sx.subst v n x)]
  | .list [.atom "exists_range", .atom v, lo, hi, p] => do
    if p.binds || lo.binds || hi.binds then throw "a name inside exists_range"
    let one := Sx.atom "1"
    let ws := [lo, hi, .list [.atom "+", lo, one], .list [.atom "-", hi, one], .list [.atom "/", .list [.atom "+", lo, hi], .atom "2"]]
    let alt (w : Sx) : Sx := .list [.atom "and", .list [.atom ">=", w, lo], .list [.atom "<=", w, hi], Sx.subst v w p]
    return ws.foldr (fun w r => .list [.atom "or", alt w, r]) (.atom "false")
  | t => assumed t
where
  /-- no term can hold this name: a `#` with a space is never one word of it -/
  fresh (v : String) : StateT Nat (Except String) Sx := do modify (· + 1); return .atom s!"_{v} #{← get}"
  assumed (t : Sx) : StateT Nat (Except String) Sx :=
    if t.has "exists_range" then throw "exists_range in a place where it is not judged" else return t

/-- The statements a proof term stands for. An induction, a transition system or a termination is a list of them; that the list is
    enough is proven in LumeRules.lean. -/
partial def split : Sx → Except String (List Sx)
  | .list (.atom "induction-list" :: [a, b]) => return (← split a) ++ (← split b)
  | .list (.atom "induction-adt" :: c :: cs) => do return (← (c :: cs).mapM split).flatten
  | .list [.atom "temporal-always", a, b] => .ok [a, b]
  | .list [.atom "temporal-eventually", a, b] => .ok [a, b]
  | .list [.atom "temporal-until", a, b, c, d] => .ok [a, b, c, d]
  | .list (.atom "terminates" :: .atom _ :: .list (.atom "measure" :: m :: ms) :: c :: cs) =>
    (c :: cs).mapM fun
      | .list (.atom "call" :: h :: as) =>
        if as.length != ms.length + 1 then .error "a call with another number of measures"
        else .ok (.list [.atom "implies", h, lex as (m :: ms)])
      | _ => .error "a call is expected"
  | t => .ok [t]
where
  lex : List Sx → List Sx → Sx
    | a :: as, m :: ms =>
      let here := Sx.list [.atom "and", .list [.atom "<", a, m], .list [.atom ">=", m, .atom "0"]]
      if as.isEmpty then here
      else .list [.atom "or", here, .list [.atom "and", .list [.atom "==", a, m], lex as ms]]
    | _, _ => .atom "false"

/-! ## The proof -/
theorem sq_nonneg (x : Int) : 0 ≤ x * x := by
  rcases Int.le_total 0 x with h | h
  · exact Int.mul_nonneg h h
  · exact Int.mul_nonneg_of_nonpos_of_nonpos h h

theorem ite_cases (c : Prop) [Decidable c] (a b : Int) :
    (c ∧ (if c then a else b) = a) ∨ (¬ c ∧ (if c then a else b) = b) := by
  by_cases h : c
  · exact .inl ⟨h, if_pos h⟩
  · exact .inr ⟨h, if_neg h⟩

/-- Every number of the form `if c then a else b` that is left gets a name and the two cases it has. -/
partial def _root_.Lean.Expr.foldSub (e : Expr) (a : Array Expr) (f : Array Expr → Expr → Array Expr) : Array Expr :=
  let a := f a e
  match e with
  | .app g x => x.foldSub (g.foldSub a f) f
  | .lam _ d b _ | .forallE _ d b _ => b.foldSub (d.foldSub a f) f
  | .letE _ t v b _ => b.foldSub (v.foldSub (t.foldSub a f) f) f
  | .mdata _ b | .proj _ _ b => b.foldSub a f
  | _ => a

elab "name_the_ifs" : tactic => Tactic.withMainContext do
  let rec find (e : Expr) : Option Expr :=
    e.find? fun t => t.isAppOfArity ``ite 5 && !t.hasLooseBVars && t.getAppArgs[0]!.isConstOf ``Int
  let mut goal ← Tactic.getMainGoal
  for _ in [0:200] do
    let t ← instantiateMVars (← goal.getType)
    match find t with
    | none => break
    | some e =>
      let args := e.getAppArgs
      -- the inner one first, so that a case never holds an `if` that has no name yet
      let inner := (args.toList.drop 1).findSome? find
      let e := inner.getD e
      let args := e.getAppArgs
      let pf ← goal.withContext do mkAppOptM ``ite_cases #[args[1]!, args[2]!, args[3]!, args[4]!]
      let ty ← goal.withContext do instantiateMVars (← inferType pf)
      let g ← goal.assert `h ty pf
      let (_, g') ← g.generalize #[{ expr := e, xName? := some `z }]
      goal := g'
  Tactic.replaceMainGoal [goal]

/-- The product of two names is one unknown for `omega`; these are the facts about it that Lume's kernel uses too. -/
theorem mul_facts (x y : Int) :
    (0 ≤ x ∧ 0 ≤ y → 0 ≤ x * y) ∧ (x ≤ 0 ∧ y ≤ 0 → 0 ≤ x * y) ∧ (0 ≤ x ∧ y ≤ 0 → x * y ≤ 0) ∧ (x ≤ 0 ∧ 0 ≤ y → x * y ≤ 0) := by
  refine ⟨fun h => Int.mul_nonneg h.1 h.2, fun h => Int.mul_nonneg_of_nonpos_of_nonpos h.1 h.2, fun h => ?_, fun h => ?_⟩
  · exact Int.mul_nonpos_of_nonneg_of_nonpos h.1 h.2
  · exact Int.mul_nonpos_of_nonpos_of_nonneg h.1 h.2

theorem near_square (x k : Int) : 0 ≤ x * x + 2 * k * x + k * k := by
  have h := sq_nonneg (x + k)
  have e : (x + k) * (x + k) = x * x + 2 * k * x + k * k := by
    rw [Int.add_mul, Int.mul_add, Int.mul_add, Int.mul_assoc 2 k x, Int.mul_comm x k]
    generalize x * x = p; generalize k * x = q; generalize k * k = r; omega
  omega

theorem mul_mono (x t y : Int) :
    (x ≤ t ∧ 0 ≤ y → x * y ≤ t * y) ∧ (t ≤ x ∧ 0 ≤ y → t * y ≤ x * y) :=
  ⟨fun h => Int.mul_le_mul_of_nonneg_right h.1 h.2, fun h => Int.mul_le_mul_of_nonneg_right h.1 h.2⟩

theorem vdiv_facts (a b : Int) : 0 ≤ a ∧ 0 < b →
    0 ≤ vdiv a b ∧ vdiv a b ≤ a ∧ vdiv a b * b ≤ a ∧ a < vdiv a b * b + b ∧ (a < b → vdiv a b = 0) := by
  intro ⟨ha, hb⟩
  have e : vdiv a b = a / b := Int.tdiv_eq_ediv ha (Int.le_of_lt hb)
  have h1 := Int.ediv_add_emod a b
  have h2 := Int.emod_nonneg a (Int.ne_of_gt hb)
  have h3 := Int.emod_lt_of_pos a hb
  have h4 := Int.ediv_nonneg ha (Int.le_of_lt hb)
  have h5 := Int.ediv_le_self b ha
  rw [e]
  have h6 := Int.mul_comm b (a / b)
  exact ⟨h4, h5, by omega, by omega, fun h => Int.ediv_eq_zero_of_lt ha h⟩

/-- A quotient against a written number `k`: `a` against `k` times the divisor. -/
theorem vdiv_most (a b k : Int) : 0 ≤ a ∧ 0 < b → (a ≤ k * b → vdiv a b ≤ k) ∧ (k * b ≤ a → k ≤ vdiv a b) := by
  intro ⟨ha, hb⟩
  have e : vdiv a b = a / b := Int.tdiv_eq_ediv ha (Int.le_of_lt hb)
  rw [e]
  refine ⟨fun h => ?_, fun h => (Int.le_ediv_iff_mul_le hb).2 h⟩
  have : a / b < k + 1 := (Int.ediv_lt_iff_lt_mul hb).2 (by rw [Int.add_mul]; omega)
  omega

theorem vmod_facts (a b : Int) : 0 < b →
    -b < vmod a b ∧ vmod a b < b ∧ (0 ≤ a → 0 ≤ vmod a b ∧ vmod a b ≤ a ∧ (a < b → vmod a b = a)) := by
  intro hb
  have hn : ∀ c : Int, 0 ≤ c → 0 ≤ vmod c b ∧ vmod c b < b ∧ vmod c b ≤ c ∧ (c < b → vmod c b = c) := by
    intro c hc
    have e : vmod c b = c % b := Int.tmod_eq_emod hc (Int.le_of_lt hb)
    rw [e]
    refine ⟨Int.emod_nonneg c (Int.ne_of_gt hb), Int.emod_lt_of_pos c hb, ?_, fun h => Int.emod_eq_of_lt hc h⟩
    have h1 := Int.ediv_add_emod c b
    have h2 := Int.mul_nonneg (Int.le_of_lt hb) (Int.ediv_nonneg hc (Int.le_of_lt hb))
    omega
  rcases Int.le_total 0 a with h | h
  · have := hn a h
    exact ⟨by omega, this.2.1, fun _ => ⟨this.1, this.2.2.1, this.2.2.2⟩⟩
  · have h' : 0 ≤ -a := by omega
    have := hn (-a) h'
    have e : vmod a b = -(vmod (-a) b) := by
      unfold vmod; rw [Int.tmod_def, Int.tmod_def, Int.neg_tdiv, Int.mul_neg]; omega
    refine ⟨by omega, by omega, fun h0 => ?_⟩
    have ha : a = 0 := by omega
    subst ha
    have : vmod 0 b = 0 := Int.zero_tmod b
    omega

/-- What is kept by a mask that is not negative is not negative and not more than the mask. -/
theorem band_facts (a m : Int) : 0 ≤ m ∧ m < 9223372036854775808 → 0 ≤ band a m ∧ band a m ≤ m := by
  intro ⟨h0, h1⟩
  obtain ⟨k, rfl⟩ := Int.eq_ofNat_of_zero_le h0
  have hk : k < 9223372036854775808 := by omega
  have e : (BitVec.ofInt 64 (k : Int)).toNat = k := by
    simp only [BitVec.toNat_ofInt]; omega
  have le : (BitVec.ofInt 64 a &&& BitVec.ofInt 64 (k : Int)).toNat ≤ k := by
    rw [BitVec.toNat_and, e]; exact Nat.and_le_right
  have t : band a k = ((BitVec.ofInt 64 a &&& BitVec.ofInt 64 (k : Int)).toNat : Int) := by
    unfold band; rw [BitVec.toInt_eq_toNat_cond]; split
    · rfl
    · omega
  rw [t]; omega
theorem band_comm (a b : Int) : band a b = band b a := by unfold band; rw [BitVec.and_comm]
theorem bxor_comm (a b : Int) : bxor a b = bxor b a := by unfold bxor; rw [BitVec.xor_comm]
theorem same_bits (x : BitVec 64) : BitVec.ofInt 64 x.toInt = x := by
  apply BitVec.eq_of_toNat_eq
  rw [BitVec.toNat_ofInt, BitVec.toInt_eq_toNat_cond]
  have := x.isLt
  split <;> omega
/-- The same key twice gives a 64-bit number back. -/
theorem bxor_undo (a k : Int) : -9223372036854775808 ≤ a ∧ a < 9223372036854775808 → bxor (bxor a k) k = a := by
  intro ⟨h0, h1⟩
  unfold bxor
  rw [same_bits, BitVec.xor_assoc, BitVec.xor_self, BitVec.xor_zero, BitVec.toInt_ofInt]
  simp only [Int.bmod]; omega

/-- Adds the facts above for every product, division and remainder of two numbers that are not written. `quotients` adds the ones of
    a quotient against each written number, that are many: they are tried last. -/
def addFacts (quotients : Bool) : Tactic.TacticM Unit := Tactic.withMainContext do
  let goal ← Tactic.getMainGoal
  let t ← instantiateMVars (← goal.getType)
  let isLit (e : Expr) : Bool := e.int?.isSome
  let add (a : Array Expr) (e : Expr) := if a.contains e then a else a.push e
  let mut prods : Array Expr := #[]
  let mut facts : Array Expr := #[]
  let mut sides : Array (Expr × Expr) := #[]
  let all := (t.foldSub #[] fun a e => if e.hasLooseBVars then a else add a e)
  let written := all.filter fun e => match e.int? with | some n => n.natAbs ≤ 1000000 | none => false
  for e in all do
    if e.isAppOfArity ``HMul.hMul 6 then
      let x := e.getArg! 4; let y := e.getArg! 5
      unless isLit x || isLit y do prods := add prods e
    else if e.isAppOfArity ``vdiv 2 then
      facts := facts.push (mkApp2 (mkConst ``vdiv_facts) (e.getArg! 0) (e.getArg! 1))
      prods := add prods (← mkAppM ``HMul.hMul #[e, e.getArg! 1])
      if quotients && written.size ≤ 12 then
        for k in written do facts := facts.push (mkApp3 (mkConst ``vdiv_most) (e.getArg! 0) (e.getArg! 1) k)
    else if e.isAppOfArity ``band 2 then
      let a := e.getArg! 0; let b := e.getArg! 1
      facts := (facts.push (mkApp2 (mkConst ``band_facts) a b)).push (mkApp2 (mkConst ``band_facts) b a)
      facts := facts.push (mkApp2 (mkConst ``band_comm) a b)
    else if e.isAppOfArity ``bxor 2 then
      let a := e.getArg! 0; let b := e.getArg! 1
      facts := facts.push (mkApp2 (mkConst ``bxor_comm) a b)
      if a.isAppOfArity ``bxor 2 then
        if a.getArg! 1 == b then facts := facts.push (mkApp2 (mkConst ``bxor_undo) (a.getArg! 0) b)
    else if e.isAppOfArity ``vmod 2 then facts := facts.push (mkApp2 (mkConst ``vmod_facts) (e.getArg! 0) (e.getArg! 1))
    else if e.isAppOfArity ``LE.le 4 || e.isAppOfArity ``LT.lt 4 || e.isAppOfArity ``GE.ge 4 || e.isAppOfArity ``GT.gt 4 then
      sides := (sides.push (e.getArg! 2, e.getArg! 3)).push (e.getArg! 3, e.getArg! 2)
  for p in prods do
    let x := p.getArg! 4; let y := p.getArg! 5
    facts := facts.push (mkApp2 (mkConst ``mul_facts) x y)
    if x == y then
      facts := facts.push (mkApp (mkConst ``sq_nonneg) x)
      -- the square of a neighbour, for what is `(x + 1) * (x + 1)` written out
      for k in [1, -1] do facts := facts.push (mkApp2 (mkConst ``near_square) x (toExpr (k : Int)))
    facts := facts.push (mkApp2 (mkConst ``Int.mul_comm) x y)
    for (a, b) in sides do
      if a == x then facts := facts.push (mkApp3 (mkConst ``mul_mono) x b y)
      if a == y then facts := facts.push (mkApp3 (mkConst ``mul_mono) y b x)
  let mut g := goal
  for f in facts do
    g ← g.assert `f (← inferType f) f
  Tactic.replaceMainGoal [g]

elab "lume_facts" : tactic => addFacts false
elab "lume_quotients" : tactic => addFacts true

/-- Negations go down to the comparisons, so that `omega` sees only `and`, `or` and comparisons. -/
macro "push_not" : tactic => `(tactic| try simp only [not_or, Classical.not_and_iff_or_not_not, Classical.not_not, Classical.not_imp,
  Int.not_le, Int.not_lt, ge_iff_le, gt_iff_lt, ne_eq, not_true_eq_false, not_false_eq_true,
  eq_self, true_and, and_true, false_and, and_false, true_or, or_true, false_or, or_false] at *)
macro "lume_start" : tactic => `(tactic|
  (intros
   refine Classical.byContradiction (fun no => ?_)
   revert no
   try simp only [ldiv, lmod, low, shr, shl, len, cteq]
   name_the_ifs
   intros
   push_not))
/-- the same with the facts about products -/
macro "lume_hard" : tactic => `(tactic|
  (intros
   refine Classical.byContradiction (fun no => ?_)
   revert no
   lume_facts
   try simp only [ldiv, lmod, low, shr, shl, len, cteq]
   name_the_ifs
   intros
   push_not))
/-- and with the facts about quotients -/
macro "lume_hardest" : tactic => `(tactic|
  (intros
   refine Classical.byContradiction (fun no => ?_)
   revert no
   lume_quotients
   try simp only [ldiv, lmod, low, shr, shl, len, cteq]
   name_the_ifs
   intros
   push_not))
/-- `omega` first as it is, then with the divisions opened, then with the products multiplied out. -/
macro "lume_auto" : tactic => `(tactic| first
  | (intros; omega)
  | (intros; simp only [ldiv, lmod, low, shr, shl, len, cteq]; omega)
  | (lume_start; all_goals omega)
  | (lume_start; all_goals (try simp only [Int.sub_mul, Int.mul_sub, Int.add_mul, Int.mul_add] at *); all_goals omega)
  | (lume_hard; all_goals omega)
  | (lume_hard; all_goals (try simp only [Int.sub_mul, Int.mul_sub, Int.add_mul, Int.mul_add, Int.mul_assoc] at *); all_goals omega)
  | (lume_hardest; all_goals omega))

def allowed : List Name := [``propext, ``Classical.choice, ``Quot.sound]

/-- States `t` as a theorem of its own and says whether Lean accepted it. -/
def confirm (id : Name) (t : Sx) : CommandElabM (Option String) := do
  try
    let (stmt, vars) ← (prop [] t).run #[]
    let ids := vars.map nameOf
    let cmd ← if ids.isEmpty then `(theorem $(mkIdent id) : $stmt := by lume_auto)
              else if t.has "bit_xor" || t.has "bv_xor" then
                -- here it matters that a number of Lume has 64 bits
                let stmt ← ids.foldrM (fun x s => `(-9223372036854775808 ≤ $x → $x < 9223372036854775808 → $s)) stmt
                `(theorem $(mkIdent id) : ∀ $[$ids]* : Int, $stmt := by lume_auto)
              else `(theorem $(mkIdent id) : ∀ $[$ids]* : Int, $stmt := by lume_auto)
    let before := (← get).messages
    modify ({ · with messages := {} })
    withScope (fun s => { s with opts := s.opts.set `maxRecDepth 100000 |>.set `maxHeartbeats 4000000 }) (elabCommand cmd)
    let bad ← (← get).messages.toList.filterMapM fun m =>
      if m.severity == .error then return some (← m.data.toString) else return none
    modify ({ · with messages := before })
    unless bad.isEmpty do return some ("not proven: " ++ ((bad.head!.replace "\n" " ").take 160))
    let full := (← getCurrNamespace) ++ id
    unless (← getEnv).contains full do return some "no theorem was made"
    let ax ← collectAxioms full
    match ax.find? (!allowed.contains ·) with
    | some a => return some s!"rests on {a}"
    | none => return none
  catch e => return some ("not read: " ++ (← e.toMessageData.toString))

/-- A hypothesis that can never hold proves anything; such a contract promises nothing. -/
def neverHolds (id : Name) : Sx → CommandElabM Bool
  | .list [.atom "implies", h, _] => do
    if h == .list [.atom "and"] then return false
    return (← confirm id (.list [.atom "not", h])).isNone
  | _ => return false

structure Tally where
  ok : Nat := 0
  bad : Array String := #[]
  empty : Array String := #[]
  /-- terms Lume itself says it did not prove (`"checked": false`); they are named, not judged -/
  unclaimed : Array String := #[]

/-- `wcet_budget(est <= bound)`: only the comparison is judged. That `est` is the cost of the code is the kernel of Lume's to say. -/
def budget (t : String) : Except String (List Sx) :=
  if t.startsWith "wcet_budget(" && t.endsWith ")" then
    match ((t.drop 12).dropRight 1).splitOn " <= " with
    | [e, b] => if e.isNat && b.isNat then .ok [.list [.atom "and", .list [.atom "<", .atom "0", .atom e], .list [.atom "<=", .atom e, .atom b]]]
                else .error "not a budget"
    | _ => .error "not a budget"
  else .error "not a budget"

/-- `structural_recursion(f)`: a claim with nothing in it that a judge from outside could check. -/
def claim (t : String) : Except String (List Sx) :=
  if t.startsWith "structural_recursion(" then .error "a claim of structural recursion, with nothing in the certificate to check" else .error "not a claim"

def judge (terms : Array (String × String × String × Bool)) : CommandElabM Tally := do
  let mut r : Tally := {}
  let mut i := 0
  for (name, kind, term, claimed) in terms do
    i := i + 1
    unless claimed do r := { r with unclaimed := r.unclaimed.push name }; continue
    match if term.startsWith "structural_recursion(" then claim term else budget term <|> (parse term >>= split >>= (·.mapM fun p => (shown p).run' 0)) with
    | .error e => r := { r with bad := r.bad.push s!"{name}: {e}" }
    | .ok parts =>
      let mut why : Option String := none
      let mut j := 0
      for p in parts do
        j := j + 1
        if why.isNone then why ← confirm (.mkSimple s!"o{i}_{j}") p
      match why with
      | some e => r := { r with bad := r.bad.push s!"{name}: {e}" }
      | none =>
        r := { r with ok := r.ok + 1 }
        if parts.length == 1 && kind == "contract" then
          if ← neverHolds (.mkSimple s!"v{i}") parts.head! then r := { r with empty := r.empty.push name }
  return r

def readCert (path : String) : IO (Array (String × String × String × Bool)) := do
  let j ← IO.ofExcept (Json.parse (← IO.FS.readFile path))
  let ts ← IO.ofExcept (j.getObjVal? "proof_terms" >>= Json.getArr?)
  ts.mapM fun t => IO.ofExcept do
    return (← (← t.getObjVal? "name").getStr?, ← (← t.getObjVal? "kind").getStr?, ← (← t.getObjVal? "term").getStr?,
      match t.getObjVal? "checked" with | .ok (.bool false) => false | _ => true)

elab "#lume_judge" : command => do
  let some path ← IO.getEnv "LUME_CERT" | return
  let terms ← readCert path
  let r ← judge terms
  for e in r.bad do logError m!"NOT CONFIRMED {e}"
  for e in r.empty do logError m!"EMPTY {e}: its requires can never hold, so the contract promises nothing"
  for n in r.unclaimed do logError m!"NOT CLAIMED {n}: Lume says itself that this term is not proven"
  if terms.isEmpty then logError "the certificate has no proof term"
  logInfo m!"{path}: {r.ok} of {terms.size} confirmed by Lean {Lean.versionString}, {r.bad.size} not confirmed, {r.empty.size} empty, {r.unclaimed.size} not claimed by Lume"

end LumeCert

#lume_judge
