/-
  formal/lean/LumeRuntime.lean: the arithmetic of the runtime, judged from outside.

      LUME_ASM=app.s LEAN_PATH=. lean LumeRuntime.lean

  LumeAsm.lean and LumeData.lean take as given what `addv`, `__rt_sub`, `__rt_mul`, `__rt_div`, `__rt_mod`, `cmpv`, `eqv`, `mkint`, `__rt_un2` and `rt_int` do
  with whole numbers. Here that is proven, from their own code: every path is followed, through every piece of the runtime they call, for every two numbers
  of 64 bits, each in its word: `2n+1` when it is small, and else the address of a box, two words in memory, 3 and the number.

  What a theorem says: when the piece gives an answer, it is the word of the sum (or difference, product, ..), and it is a box only when the number does not fit
  in a word; when it stops with "overflow", the result has no place in 64 bits (`%` stops for the two numbers for which `/` does); when it stops with "division by zero", the divisor is 0; and it never stops
  because a number is no number.

  Taken as given: the meaning of the instructions (`LumeAsm.instr` and `step` below), and that `__lume_alloc_a` gives a new place, at a multiple of 8, that no
  one else has. Texts, records and floats are not looked at here.
-/
import LumeAsm
open Lean Elab Command LumeAsm

namespace LumeRuntime

/-! ## The check of a product: the word that is left, divided by one of the two, is the other one only when nothing was cut off -/
theorem tdiv_spec (w y : Int) (h : y ≠ 0) : ∃ r, w = y * tdiv w y + r ∧ -(if 0 ≤ y then y else -y) < r ∧ r < (if 0 ≤ y then y else -y) := by
  have pos : ∀ a b : Int, 0 < b → a = b * (a / b) + a % b ∧ 0 ≤ a % b ∧ a % b < b := fun a b hb =>
    ⟨(Int.ediv_add_emod a b).symm, Int.emod_nonneg a (by omega), Int.emod_lt_of_pos a hb⟩
  unfold tdiv
  by_cases ha : 0 ≤ w <;> by_cases hy : 0 ≤ y <;> simp only [ha, hy, if_true, if_false]
  · obtain ⟨h1, h2, h3⟩ := pos w y (by omega)
    exact ⟨w % y, h1, by omega, h3⟩
  · obtain ⟨h1, h2, h3⟩ := pos w (-y) (by omega)
    refine ⟨w % -y, ?_, by omega, h3⟩
    rw [Int.mul_neg, ← Int.neg_mul]; exact h1
  · obtain ⟨h1, h2, h3⟩ := pos (-w) y (by omega)
    refine ⟨-(-w % y), ?_, by omega, by omega⟩
    rw [Int.mul_neg]; omega
  · obtain ⟨h1, h2, h3⟩ := pos (-w) (-y) (by omega)
    refine ⟨-(-w % -y), ?_, by omega, by omega⟩
    rw [Int.neg_mul] at h1; omega

theorem tdiv_mul (x y : Int) (h : y ≠ 0) : tdiv (x * y) y = x := by
  obtain ⟨r, h1, h2, h3⟩ := tdiv_spec (x * y) y h
  have e : (x - tdiv (x * y) y) * y = r := by rw [Int.sub_mul, Int.mul_comm (tdiv _ _) y]; omega
  generalize hd : x - tdiv (x * y) y = d at e
  have : d = 0 := by
    by_cases hd0 : d = 0
    · exact hd0
    · exfalso
      by_cases hy : 0 ≤ y
      · simp only [hy, if_true] at h2 h3
        by_cases p : 0 < d
        · have := Int.mul_le_mul_of_nonneg_right (show (1 : Int) ≤ d by omega) hy; omega
        · have := Int.mul_le_mul_of_nonneg_right (show d ≤ (-1 : Int) by omega) hy; omega
      · simp only [hy, if_false] at h2 h3
        by_cases p : 0 < d
        · have := Int.mul_le_mul_of_nonneg_right (show (1 : Int) ≤ d by omega) (show 0 ≤ -y by omega); simp only [Int.mul_neg] at this; omega
        · have := Int.mul_le_mul_of_nonneg_right (show d ≤ (-1 : Int) by omega) (show 0 ≤ -y by omega); simp only [Int.mul_neg] at this; omega
  omega

theorem mul_check (x y w k : Int) (h : w = x * y + k * 18446744073709551616) (hy : y ≠ 0)
    (fy : -9223372036854775808 ≤ y ∧ y < 9223372036854775808) (fw : -9223372036854775808 ≤ w ∧ w < 9223372036854775808) :
    (tdiv w y ≠ x ∨ w = x * y) ∧ (tdiv w y = x ∨ ¬ (-9223372036854775808 ≤ x * y ∧ x * y < 9223372036854775808)) := by
  constructor
  · by_cases e : tdiv w y = x
    · right
      obtain ⟨r, h1, h2, h3⟩ := tdiv_spec w y hy
      rw [e, Int.mul_comm y x] at h1
      by_cases p : 0 ≤ y <;> simp only [p, if_true, if_false] at h2 h3 <;> omega
    · exact Or.inl e
  · by_cases f : (-9223372036854775808 ≤ x * y ∧ x * y < 9223372036854775808)
    · left
      have : w = x * y := by omega
      rw [this]; exact tdiv_mul x y hy
    · exact Or.inr f

theorem mul_check' (x y w k : Int) (h : w = y * x + k * 18446744073709551616) (hy : y ≠ 0)
    (fy : -9223372036854775808 ≤ y ∧ y < 9223372036854775808) (fw : -9223372036854775808 ≤ w ∧ w < 9223372036854775808) :
    (tdiv w y ≠ x ∨ w = y * x) ∧ (tdiv w y = x ∨ ¬ (-9223372036854775808 ≤ y * x ∧ y * x < 9223372036854775808)) := by
  rw [Int.mul_comm] at h ⊢; exact mul_check x y w k h hy fy fw

theorem small_mul (m n : Int) : (m ≠ 0 ∨ m * n = 0) ∧ (m ≠ -1 ∨ m * n = (-1) * n) := by
  constructor
  · by_cases h : m = 0
    · right; rw [h, Int.zero_mul]
    · exact Or.inl h
  · by_cases h : m = -1
    · right; rw [h]
    · exact Or.inl h

macro "lume_small" : tactic => `(tactic| (intros; exact small_mul _ _))

macro "lume_mul" : tactic => `(tactic| (intros; rename_i a b c d; first | exact mul_check _ _ _ _ a b c d | exact mul_check' _ _ _ _ a b c d))

/-- The place in the code: the function, the line, what is to be taken up again after a call: function, line, places of the frame, how deep the stack was. -/
structure At where
  f : String
  i : Nat
  up : List (String × Nat × List (Int × Sum) × Nat) := []
  /-- how deep the stack was when the frame was made -/
  base : Nat := 0

/-- How a run ends: with a word, or in one of the stops. -/
inductive End where | ret | stop (f : String)

def stops : List String := ["__rt_ovf", "__rt_div0", "__rt_not_int", "__rt_not_bool", "__rt_not_str", "rt_pstr"]

def nameOf (x : Sum) : Option T := match x.ts, x.k with | [(a, 1)], 0 => some a | _, _ => none
def box? (p : Path) (x : Sum) : Option (List (Int × Sum)) := (nameOf x).bind fun a => (p.objs.lookup a).map (·.2)

def place? (s : String) : Option (Int × String) :=
  match s.splitOn "(" with
  | [k, r] => if r.endsWith ")" && !r.contains ',' && r ≠ "%rip)" && r ≠ "%rbp)" && r ≠ "%rsp)" then (if k == "" then some 0 else k.toInt?).map (·, r.dropRight 1) else none
  | _ => none

/-- The value of a place in memory. -/
def load (p : Path) (s : String) : Except String Sum := do
  let some (k, r) := place? s | throw s!"the memory {s}"
  let x ← read p r
  let some b := box? p x | throw s!"the memory {s}"
  match b.lookup k with | some y => return y | none => throw s!"the memory {s}"

/-- One instruction: LumeAsm.instr, and what it does not have. -/
def step (op : String) (a : List String) (p : Path) : R Next := do
  let old := LumeAsm.instr [] op a p
  let lit (n : Int) (d : String) : R Next := do return .go { (← write p d (.ofInt n)) with cmp := some (.ofInt n, .ofInt 0), exact_ := none, bit := none }
  match op, a with
  | "movq", [s, d] =>
    if (place? s).isSome then return .go (← write p d (← load p s))
    if let some (k, r) := place? d then
      let some o := nameOf (← read p r) | throw s!"the memory {d}"
      let some (t, b) := p.objs.lookup o | throw s!"the memory {d}"
      if k < 0 || k % 8 ≠ 0 || k + 8 > roomOf o then throw s!"a write to {d}, past the {roomOf o} bytes that were asked for"
      let y ← read p s
      return .go { p with objs := (o, t, (k, y) :: b.filter (·.1 ≠ k)) :: p.objs.filter (·.1 ≠ o) }
    old
  | "movzbq", [s, d] => if (place? s).isNone then old else
    let some n := (← load p s).lit? | throw "a byte of a number"
    return .go (← write p d (.ofInt (n % 256)))
  | "cmpb", [n, s] =>
    let some n := lit? n | throw "cmpb"
    let some m := (← load p s).lit? | throw "a byte of a number"
    return .go { p with cmp := some (.ofInt (m % 256), .ofInt n), exact_ := none, bit := none }
  | "testq", [n, d] => if n == d then old else
    let some n := lit? n | throw "testq"
    let x ← read p d
    if (box? p x).isSome && n < 8 then return .go { p with cmp := some (.ofInt 0, .ofInt 0), exact_ := none, bit := none }
    if let some m := x.lit? then
      if n = 1 then return .go { p with cmp := some (.ofInt (m % 2), .ofInt 0), exact_ := none, bit := none }
      if n = 7 then return .go { p with cmp := some (.ofInt (m % 8), .ofInt 0), exact_ := none, bit := none }
    match odd? p x with
    | some true => if n = 1 || n = 7 then return .go { p with cmp := some (.ofInt 1, .ofInt 0), exact_ := none, bit := none } else throw "testq"
    | some false => if n = 1 then return .go { p with cmp := some (.ofInt 0, .ofInt 0), exact_ := none, bit := none } else
        if p.shut.contains x.text then return .go { p with cmp := some (.ofInt 0, .ofInt 0), exact_ := none, bit := none } else throw "testq"
    | none => throw "testq of a word that is not known"
  | "andq", [s, d] =>
    let x ← read p d; let y ← read p s
    if y.lit? == some 7 && (box? p x).isSome then lit 0 d
    else if y.lit? == some 7 && odd? p x == some true && x.lit?.isNone then
      let (p, w) ← fresh p "a"
      return .go { (← write p d (.name w)) with cmp := some (.name w, .ofInt 0), exact_ := none, bit := none, par := (w, true) :: p.par, bound := (w, 0, 7) :: p.bound, hyps := p.hyps ++ [s!"({w} % 2 = 1)", s!"(0 ≤ {w} ∧ {w} < 8)"] }
    else if y.lit? == some 1 then
      match odd? p x with
      | some o => return ← lit (if o then 1 else 0) d
      | none => old
    else if let (some m, some n) := (x.lit?, y.lit?) then
      if n = 255 && m ≥ 0 then lit (m % 256) d else throw "andq of two numbers"
    else
      match ← old with
      | .go q =>
        let w := (← read q d).text
        return .go { q with hyps := q.hyps ++ [s!"(({w} < 0 ∧ {x.text} < 0 ∧ {y.text} < 0) ∨ (0 ≤ {w} ∧ (0 ≤ {x.text} ∨ 0 ≤ {y.text})))"] }
      | n => return n
  | "orq", [s, d] =>
    let x ← read p d; let y ← read p s
    let (p, w) ← fresh p "o"
    -- two addresses of boxes: still a multiple of 8; an odd one makes it odd
    let q := { (← write p d (.name w)) with cmp := none, exact_ := none, bit := none, bound := (w, -half, half - 1) :: p.bound }
    if odd? p x == some true || odd? p y == some true then return .go { q with par := (w, true) :: p.par }
    if (box? p x).isSome && (box? p y).isSome then return .go { q with par := (w, false) :: p.par, shut := w :: p.shut }
    throw "orq"
  | "xorq", [s, d] =>
    if s == d then return ← old
    let x ← read p d; let y ← read p s
    let (p, w) ← fresh p "x"
    let par := match odd? p x, odd? p y with | some a, some b => (w, a != b) :: p.par | _, _ => p.par
    return .go { (← write p d (.name w)) with par, cmp := none, exact_ := none, bit := none, bound := (w, -half, half - 1) :: p.bound, hyps := p.hyps ++ [fitsT w, s!"(({w} < 0 ∧ (({x.text} < 0 ∧ 0 ≤ {y.text}) ∨ (0 ≤ {x.text} ∧ {y.text} < 0))) ∨ (0 ≤ {w} ∧ (({x.text} < 0 ∧ {y.text} < 0) ∨ (0 ≤ {x.text} ∧ 0 ≤ {y.text}))))"] }
  | "sarq", ["$1", d] =>
    let x ← read p d
    let o := odd? p x
    -- the bit that goes out is the lowest one
    match ← old with
    | .go q => return .go { q with zero := o }
    | n => return n
  | "sarq", [s, d] =>
    match lit? s, (← read p d).lit? with
    | some k, some n => return ← lit (n.fdiv (2 ^ k.toNat)) d
    | _, _ => old
  | "addq", [s, d] =>
    -- half of the address of a box, twice: the address
    if s == d then if let some h := nameOf (← read p d) then
      if let some (b, _, _) := p.objs.find? fun (b, _, _) => h == s!"({b} / 2)" then
        return .go { (← write p d (.name b)) with cmp := none, exact_ := none, bit := none }
    old
  | "imulq", [s, d] =>
    let x ← read p d; let y ← read p s
    let e := x.mul y
    let (l, h) := range p e
    if -half ≤ l && h < half then return ← old
    let (p, w) ← fresh p "w"; let (p, k) ← fresh p "k"
    return .go { (← write p d (.name w)) with hyps := p.hyps ++ [s!"({w} = {e.text} + {k} * 18446744073709551616)", fitsT w], bound := (w, -half, half - 1) :: p.bound, exact_ := some (e, some w), cmp := none, bit := none, signs := (w, x, y) :: p.signs, defs := (w, k) :: p.defs }
  | "cqto", [] => return .go p
  | "idivq", [s] =>
    let x ← read p "%rax"; let y ← read p s
    let q : Sum := .name s!"(tdiv {x.text} {y.text})"
    let r := x.sub (y.mul q)
    -- the processor stops on a division by 0 and on the one quotient that does not fit: neither may come here
    let p := { p with need := p.need ++ [s!"({y.text} ≠ 0)", s!"({x.text} ≠ -9223372036854775808 ∨ {y.text} ≠ -1)"] }
    -- a product, divided by one of the two again
    let mut p := p
    if let some w := nameOf x then if let (some (u, v), some k) := (p.signs.lookup w, p.defs.lookup w) then
      let u? := if v == y then some u else if u == y then some v else none
      if let some u := u? then
        let e := (u.mul y).text
        let a := s!"(({q.text} ≠ {u.text} ∨ {w} = {e}) ∧ ({q.text} = {u.text} ∨ (¬ {fitsT e})))"
        p := { p with owed := ([s!"({w} = {e} + {k} * 18446744073709551616)", s!"({y.text} ≠ 0)", fits y, fitsT w], a) :: p.owed, hyps := p.hyps ++ [s!"({y.text} = 0 ∨ {a})"] }
    return .go { setReg (setReg p "rax" q) "rdx" r with cmp := none, exact_ := none, bit := none, hyps := p.hyps ++ [s!"({y.text} = 0 ∨ ({x.text} = -9223372036854775808 ∧ {y.text} = -1) ∨ ({fits q} ∧ {fits r}))"] }
  | _, _ =>
    if op == "jc" || op == "jnc" then
      let some o := p.zero | throw "a jump on a bit that is not known"
      return if o == (op == "jc") then .jump (a.headD "") p else .go p
    if op.startsWith "j" && op ≠ "jmp" then if let some (x, y) := p.cmp then if let (some x, some y) := (x.lit?, y.lit?) then if p.bit.isNone then
      if let some t := [("je", decide (x = y)), ("jz", decide (x = y)), ("jne", decide (x ≠ y)), ("jnz", decide (x ≠ y)), ("jl", decide (x < y)), ("jle", decide (x ≤ y)),
          ("jg", decide (x > y)), ("jge", decide (x ≥ y)), ("js", decide (x < 0)), ("jns", decide (x ≥ 0))].lookup op then return if t then .jump (a.headD "") p else .go p
    old

/-- Every way through a piece of the runtime and the pieces it calls. -/
def follow (cs : List (String × Array Line)) (f : String) (p : Path) : R (List (Path × End)) := do
  let mut todo : List (At × Path) := [({ f, i := 0 }, p)]; let mut out := []; let mut n := 0
  while !todo.isEmpty do
    let (a, p) :: rest := todo | break
    todo := rest; n := n + 1
    if n > 20000 || todo.length > 200 then throw "more ways than are followed"
    let some c := cs.lookup a.f | throw s!"no code of {a.f}"
    let next (p : Path) := ({ a with i := a.i + 1 }, p)
    let some l := c[a.i]? |
      -- the code goes on into the next piece
      throw s!"{a.f} ends without ret"
    let .ins op args := l | todo := next p :: todo; continue
    let enter (g : String) (p : Path) (up : List (String × Nat × List (Int × Sum) × Nat)) : R (List (At × Path) × List (Path × End)) := do
      if stops.contains g then return ([], [(p, .stop g)])
      let some b := cs.lookup g | throw s!"no code of {g}"
      -- a piece that makes a frame makes it as a function does
      if b.size > 1 && (match b[0]?, b[1]? with | some (Line.ins "pushq" ["%rbp"]), some (Line.ins "movq" ["%rsp", "%rbp"]) => true | _, _ => false) then
        if let .error e := framed b 0 stops then throw s!"{e} (in {g})"
      return ([({ f := g, i := 0, up, base := p.stack.length }, { p with slots := [] })], [])
    let to (l : String) (p : Path) : R (List (At × Path) × List (Path × End)) := do
      if l.startsWith ".L" then
        let some j := c.findIdx? (isLab l) | throw s!"no label {l} in {a.f}"
        if j ≤ a.i then throw s!"a loop in {a.f}"
        return ([({ a with i := j }, p)], [])
      enter l p a.up
    let (more, done_) ← (do match op, args with
      | "movq", ["%rsp", "%rbp"] => return ([({ a with i := a.i + 1, base := p.stack.length }, p)], [])
      | "movq", ["%rbp", "%rsp"] => return ([next { p with stack := p.stack.drop (p.stack.length - a.base) }], [])
      | "subq", [_, "%rsp"] => return ([next p], [])
      | "ret", _ => match a.up with
        | [] => return ([], [(p, .ret)])
        | (g, i, slots, _) :: up => return ([({ f := g, i, up, base := (a.up.head!).2.2.2 }, { p with slots })], [])
      | "call", ["__lume_alloc_a"] =>
        let some size := (← readReg p "rdi").lit? | throw "an object with a size that is not written"
        let (p, o) ← fresh { p with regs := p.regs.filter fun (r, _) => !["rax", "r10"].contains r, cmp := none, exact_ := none, bit := none } s!"s{size}o"
        return ([next (setReg { p with objs := (o, "", []) :: p.objs, par := (o, false) :: p.par, bound := (o, -half, half - 1) :: p.bound, hyps := p.hyps ++ [fitsT o, s!"({o} % 2 = 0)", s!"({o} ≠ 0)"] } "rax" (.name o))], [])
      | "call", [g] => enter g p ((a.f, a.i + 1, p.slots, a.base) :: a.up)
      | _, _ => match ← step op args p with
        | .go p => return ([next p], [])
        | .jump l p => to l p
        | .again _ _ | .three _ _ _ => throw "a case that is not made here"
        | .cases p q => return ([next p, next q], [])
        | .fork l y m => let (g, r) ← to l y; return (g ++ [next m], r)
        | .ret _ | .stop => throw "an end that is not seen here" : R (List (At × Path) × List (Path × End))) |> fun x k => match x k with
          | .error e => .error s!"{e} ({op} {", ".intercalate args} in {a.f})"
          | r => r
    out := out ++ done_
    todo := more ++ todo
  return out

/-- What a piece has to give for the numbers `n` and `m`. -/
inductive Spec where
  /-- the word of this number -/
  | word (v : Sum)
  /-- a claim about what is in the registers -/
  | regs (f : Path → Except String (List T))

def specs (second : T := "m") : List (String × List String × Bool × Spec) :=
  let n := Sum.name "n"; let m := Sum.name second
  let q : Sum := .name s!"(tdiv {n.text} {m.text})"
  let rax (p : Path) := (readReg p "rax").map Sum.text
  [("addv", ["rdi", "rsi"], false, .word (n.add m)), ("__rt_sub", ["rdi", "rsi"], false, .word (n.sub m)), ("__rt_mul", ["rdi", "rsi"], false, .word (n.mul m)),
   ("__rt_div", ["rdi", "rsi"], false, .word q), ("__rt_mod", ["rdi", "rsi"], false, .word (n.sub (m.mul q))),
   ("mkint", ["rdi"], true, .word n),
   ("cmpv", ["rdi", "rsi"], false, .regs fun p => do let c ← rax p; return [s!"((n < {second} ∧ {c} < 0) ∨ (n = {second} ∧ {c} = 0) ∨ (n > {second} ∧ {c} > 0))"]),
   ("eqv", ["rdi", "rsi"], false, .regs fun p => do let c ← rax p; return [s!"((n = {second} ∧ {c} = 1) ∨ (n ≠ {second} ∧ {c} = 0))"]),
   ("rt_int", ["rdi"], false, .regs fun p => do return [s!"({← rax p} = n)"]),
   ("__rt_un2", ["rax", "rcx"], false, .regs fun p => do return [s!"({← rax p} = n)", s!"({(← readReg p "rcx").text} = {second})"])]

/-- The claims at the end of a way. -/
def claims (s : Spec) (p : Path) : End → Except String (List T)
  -- the one quotient that does not fit; with the same two numbers `%` stops too
  | .stop "__rt_ovf" => match s with | .word v => .ok [if (v.text.splitOn "tdiv").length > 1 then s!"(n = -9223372036854775808 ∧ {if (v.text.splitOn " m").length > 1 || (v.text.splitOn "(m").length > 1 then "m" else "n"} = -1)" else s!"(¬ {fits v})"] | _ => .ok ["False"]
  | .stop "__rt_div0" => match s with | .word v => if (v.text.splitOn "tdiv").length > 1 then .ok [s!"({if (v.text.splitOn " m").length > 1 || (v.text.splitOn "(m").length > 1 then "m" else "n"} = 0)"] else .ok ["False"] | _ => .ok ["False"]
  | .stop _ => .ok ["False"]
  | .ret => match s with
    | .regs f => f p
    | .word v => do
      let x ← readReg p "rax"
      match box? p x with
      | some b =>
        let some y := b.lookup 8 | throw "a box with no number"
        if (b.lookup 0).bind Sum.lit? ≠ some 3 then throw "a box that is not marked as a number"
        return [s!"({y.text} = {v.text})", s!"(¬ {smallT v.text})"]
      | none => return [s!"({x.text} = 2 * {v.text} + 1)"]

def judge (cs : List (String × Array Line)) (f : String) (regs : List String) (raw : Bool) (s : Spec) : CommandElabM (Except String Nat) := do
  let kept := ["rbx", "r12", "r13", "r14", "r15"]
  let more := ["rdx", "rcx", "r8", "r9", "r10", "r11", "rsi", "rdi", "rax"]
  let first : Path := { regs := (kept ++ more).map fun r => (r, .name s!"old_{r}"), vars := (kept ++ more).map (s!"old_{·}"),
                        hyps := (kept ++ more).map fun r => fitsT s!"old_{r}", bound := (kept ++ more).map fun r => (s!"old_{r}", -half, half - 1) }
  let starts : List Path := (["n", "m"].zip regs).foldl (init := [first]) fun l (v, r) => l.flatMap fun p =>
    if raw then [{ setReg p r (.name v) with vars := p.vars ++ [v], hyps := p.hyps ++ [fitsT v], bound := (v, -half, half - 1) :: p.bound }] else
    let w := s!"b_{v}"
    [{ setReg p r ⟨[(v, 2)], 1⟩ with vars := p.vars ++ [v], hyps := p.hyps ++ [smallT v], bound := (v, -(half / 2), half / 2 - 1) :: p.bound },
     { setReg p r (.name w) with vars := p.vars ++ [v, w], hyps := p.hyps ++ [s!"(¬ {smallT v})", fitsT v, fitsT w, s!"({w} % 2 = 0)", s!"({w} ≠ 0)"], objs := (w, "", [(0, .ofInt 3), (8, .name v)]) :: p.objs, par := (w, false) :: p.par, bound := (v, -half, half - 1) :: (w, -half, half - 1) :: p.bound }]
  -- the same box may be given twice
  let same : List Path := starts.filterMap fun p => if (p.objs.lookup "b_n").isSome && (p.objs.lookup "b_m").isSome then
      some { p with regs := p.regs.map fun (r, x) => (r, x.subst "b_m" (.name "b_n")), objs := p.objs.filter (·.1 ≠ "b_m") } else none
  -- two boxes that are not the same one are at two places
  let starts := starts.map fun p => if (p.objs.lookup "b_n").isSome && (p.objs.lookup "b_m").isSome then { p with hyps := p.hyps ++ ["(b_n ≠ b_m)"] } else p
  let r := (do
    let mut l := []
    for p in starts do l := l ++ (← follow cs f p).map (·, s)
    -- one box, given twice: what is asked for is said of `n` and `n`
    let s' := ((specs "n").find? (·.1 == f)).map (·.2.2.2) |>.getD s
    for p in same do l := l ++ (← follow cs f p).map (·, s')
    return l : R _).run' 0
  match r with
  | .error e => return .error s!"not read: {e}"
  | .ok paths =>
    let mut i := 0
    for ((p, e), s) in paths do
      -- a product with 0 and with -1
      let small := "((m ≠ 0 ∨ (m * n) = 0) ∧ (m ≠ -1 ∨ (m * n) = (-1) * n))"
      let p := if f == "__rt_mul" && p.vars.contains "m" then { p with hyps := p.hyps ++ [small] } else p
      if f == "__rt_mul" then if let .error e ← prove i [] ["m", "n"] small "lume_small" then return .error s!"a product with 0 and with -1: {e}"
      match claims s p e with
      | .error e => return .error s!"path {i}: {e}"
      | .ok gs =>
        for (h, g) in p.owed do
          if let .error e ← prove i [] p.vars (String.join (h.map (· ++ " → ")) ++ g) "lume_mul" then return .error s!"path {i} of {paths.length}, the check of a product: {g} :: {e}"
        for g in p.need ++ gs do
          let given := String.join (p.hyps.map (· ++ " → "))
          let near := String.join ((p.hyps.filter fun h => (h.splitOn "old_").length < 2).map (· ++ " → "))
          if let .ok _ ← prove i [] p.vars (near ++ g) "(intros; omega)" 1000000 then continue
          if let .error _ ← prove i [] p.vars (near ++ g) then
            if let .error e ← prove i [] p.vars (given ++ g) then return .error s!"path {i} of {paths.length} not proven: {g} :: {e}"
      i := i + 1
    return .ok paths.length

elab "#lume_runtime" : command => do
  let some a ← liftIO (IO.getEnv "LUME_ASM") | logInfo "LUME_ASM names the code"; return
  let only := ((← liftIO (IO.getEnv "LUME_ONLY")).getD "").splitOn "," |>.filter (· ≠ "")
  let cs := code (← liftIO (IO.FS.readFile a))
  let mut ok := 0; let mut paths := 0; let mut bad := 0; let mut left := 0
  for (f, regs, raw, s) in specs do
    if !only.isEmpty && !only.contains f then continue
    match ← judge cs f regs raw s with
    | .ok n => ok := ok + 1; paths := paths + n; logInfo m!"proven {f}, {n} paths"
    | .error e => if e.startsWith "not read" then left := left + 1; logInfo m!"left out {f}: {e.drop 10}" else bad := bad + 1; logError m!"NOT PROVEN {f}: {e}"
  logInfo m!"{a}: {ok} pieces of the runtime proven on {paths} paths, {bad} not proven, {left} left out"

end LumeRuntime

open LumeRuntime in
#lume_runtime
