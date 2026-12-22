/-
  formal/lean/LumeRun.lean: the same programs in the model of LumeLang.lean and in Lume.

  It makes programs at random, that the types of the model accept, and runs each one in the model (`eval`, the very function the theorems of
  LumeLang.lean are about). It writes them as a program of Lume and, beside it, what it has to print. A difference is a mistake of Lume or of the model.

      lean -o LumeLang.olean LumeLang.lean
      LUME_RUN_SEED=1 LUME_RUN_COUNT=200 LUME_RUN_OUT=run1 LEAN_PATH=. lean LumeRun.lean
      lume run run1.src > run1.got        and compare run1.got with run1.expected
      each run1.trap*.src has to stop with a status other than 0

  This ties the model to the compiler by test, not by proof: it says that on these programs they agree.
-/
import LumeLang
open LumeLang

/-! ## Numbers at random, the same for the same seed -/
abbrev G := StateM UInt64
def rnd (n : Nat) : G Nat := do
  let s ← get
  let s := s ^^^ (s <<< 13); let s := s ^^^ (s >>> 7); let s := s ^^^ (s <<< 17)
  set s
  return s.toNat % (max n 1)
def pick [Inhabited α] (l : List α) : G α := do return l.getD (← rnd l.length) default

deriving instance Inhabited for Ty, Exp

/-- The same, with the names in use and the functions made of each `match`. -/
structure Out where
  fns : Array String := #[]
  n : Nat := 0
abbrev M := StateT Out G
def fresh (p : String) : M String := do let s ← get; set { s with n := s.n + 1 }; return s!"{p}{s.n}"

partial def someTy (d : Nat) : G Ty := do
  match ← rnd (if d = 0 then 3 else 8) with
  | 0 => return .int | 1 => return .bool | 2 => return .text
  | 3 => return .list (← someTy (d - 1)) | 4 => return .pair (← someTy (d - 1)) (← someTy (d - 1))
  | 5 => return .either (← someTy (d - 1)) (← someTy (d - 1))
  -- what a function is given is a simple type: 2026.51.26 does not read `fn(list[int]) -> int` as a type ([P0002])
  | 6 => return .fn (← someTy 0) (← someTy (d - 1))
  | _ => return .int

def nums : List Int := [0, 1, 2, 3, 7, 10, 255, -1, -2, -9, 1000003, 4611686018427387903, 4611686018427387904, -4611686018427387905, 9223372036854775807]

def tyText : Ty → String
  | .int => "int" | .bool => "bool" | .text => "str" | .flt => "f64"
  | .list t => s!"list[{tyText t}]" | .pair a b => s!"({tyText a}, {tyText b})" | .either a b => s!"E2[{tyText a}, {tyText b}]"
  | .fn a b => s!"fn({tyText a}) -> {tyText b}"
def numText (n : Int) : String := if n ≥ 0 then toString n else s!"(0 - {n.natAbs})"


/-- An expression of the type asked for, and the same one written in Lume. `sig`: the functions it may call, by name and type. `Γ`: the names in reach. -/
partial def make (sig : List (String × Ty × Ty)) (Γ : List (String × Ty)) (t : Ty) (d : Nat) : M (Exp × String) := do
  let vars := (List.range Γ.length).filter (fun i => (Γ[i]?.map (·.2)) == some t)
  if !vars.isEmpty && (← rnd 3) == 0 then
    let i ← pick vars
    return (.var i, ((Γ[i]?).map (·.1)).getD "?")
  let sub (t : Ty) := make sig Γ t (d - 1)
  let two (o : Exp → Exp → Exp) (w : String) (s : Ty) : M (Exp × String) := do
    let (a, x) ← sub s
    let (b, y) ← sub s
    -- a comparison is written with its two answers: in 2026.51.26 a function without a name whose body is `x < 3` gives an int, not a bool ([T0001])
    if w == "==" || w == "<" then return (o a b, s!"(if {x} {w} {y} then true else false)")
    return (o a b, s!"({x} {w} {y})")
  let ps := String.join (Γ.map fun (n, t) => s!", {n}: {tyText t}")
  let as := String.join (Γ.map fun (n, _) => s!", {n}")
  if d > 0 then
    match ← rnd 13 with
    | 0 =>
      let (c, x) ← sub .bool
      let (a, y) ← sub t
      let (b, z) ← sub t
      return (.ite c a b, s!"(if {x} then {y} else {z})")
    | 1 =>
      let s ← someTy 1
      let v ← fresh "v"
      let (a, x) ← sub s
      let (b, y) ← make sig ((v, s) :: Γ) t (d - 1)
      return (.let_ a b, s!"(let {v}: {tyText s} = {x} in {y})")
    | 2 =>
      let s ← someTy 1
      let h ← fresh "v"; let r ← fresh "v"; let m ← fresh "m"; let on ← fresh "v"
      let (l, x) ← sub (.list s)
      let (a, y) ← sub t
      let (c, z) ← make sig ((h, s) :: (r, .list s) :: Γ) t (d - 1)
      modify fun o => { o with fns := o.fns.push s!"fn {m}({on}: {tyText (.list s)}{ps}) -> {tyText t} = match {on}\n  Nil => {y}\n  Cons({h}, {r}) => {z}\n" }
      return (.matchL l a c, s!"{m}({x}{as})")
    | 3 =>
      let s ← someTy 1
      let u ← someTy 1
      let h ← fresh "v"; let r ← fresh "v"; let m ← fresh "m"; let on ← fresh "v"
      let (l, x) ← sub (.either s u)
      let (a, y) ← make sig ((h, s) :: Γ) t (d - 1)
      let (c, z) ← make sig ((r, u) :: Γ) t (d - 1)
      modify fun o => { o with fns := o.fns.push s!"fn {m}({on}: {tyText (.either s u)}{ps}) -> {tyText t} = match {on}\n  L2({h}) => {y}\n  R2({r}) => {z}\n" }
      return (.matchE l a c, s!"{m}({x}{as})")
    | 4 =>
      let s ← someTy 0
      let v ← fresh "v"
      let (f, x) ← sub (.fn s t)
      let (a, y) ← sub s
      return (.app f a, s!"(let {v}: {tyText (.fn s t)} = {x} in {v}({y}))")
    | 5 =>
      let s ← someTy 1
      let p ← fresh "v"; let q ← fresh "v"
      let (a, x) ← sub (.pair t s)
      return (.fst a, s!"(let ({p}, {q}) = {x} in {p})")
    | 6 =>
      let s ← someTy 1
      let p ← fresh "v"; let q ← fresh "v"
      let (a, x) ← sub (.pair s t)
      return (.snd a, s!"(let ({p}, {q}) = {x} in {q})")
    | 7 | 8 =>
      let fs := (List.range sig.length).filter (fun i => (sig[i]?.map (·.2.2)) == some t)
      if !fs.isEmpty then
        let i ← pick fs
        if let some (n, s, _) := sig[i]? then
          let (a, x) ← sub s
          return (.call i a, s!"{n}({x})")
    | _ => pure ()
  match t with
  | .int =>
    let lit : M (Exp × String) := do
      let k ← rnd 5
      let big ← pick nums
      let few ← rnd 20
      let n : Int := if k == 0 then big else (few : Int) - 6
      return (.num n, numText n)
    if d = 0 then lit else
    match ← rnd 7 with
    | 0 | 1 => two .add "+" .int
    | 2 => two .sub "-" .int
    | 3 => two .mul "*" .int
    | 4 => two .div "/" .int
    | 5 => let (a, x) ← sub .text; return (.size a, s!"count({x})")
    | _ => lit
  | .bool =>
    let lit : M (Exp × String) := do let b := (← rnd 2) == 0; return (.tru b, if b then "true" else "false")
    if d = 0 then lit else
    match ← rnd 4 with
    | 0 => two .eq "==" .int
    | 1 => two .lt "<" .int
    | 2 => two .same "==" .text
    | _ => lit
  | .text =>
    if d = 0 then let s ← pick ["", "a", "lume", "é", "x y"]; return (.str s, s!"\"{s}\"") else two .cat "+" .text
  | .list s =>
    if d = 0 then return (.nil, "Nil") else
    let (a, x) ← sub s
    let (b, y) ← sub (.list s)
    return (.cons a b, s!"Cons({x}, {y})")
  | .pair a b =>
    let (a, x) ← sub a
    let (b, y) ← sub b
    return (.pair a b, s!"({x}, {y})")
  | .either a b =>
    if (← rnd 2) == 0 then let (a, x) ← sub a; return (.left a, s!"L2({x})")
    else let (b, y) ← sub b; return (.right b, s!"R2({y})")
  | .fn a b =>
    let v ← fresh "v"
    let (e, x) ← make sig ((v, a) :: Γ) b (d - 1)
    return (.lam a e, s!"(fn({v}: {tyText a}) => {x})")
  | .flt => return (.flt 0, "0.0")

/-- A function of Lume that writes a value of the type, and the same writing in the model. -/
partial def show_ (t : Ty) : M String := do
  let f ← fresh "s"
  let put (s : String) : M String := do modify fun o => { o with fns := o.fns.push s }; return f
  let hd := s!"fn {f}(x: {tyText t}) -> str = "
  match t with
  | .int => put s!"{hd}str(x)\n"
  | .bool => put s!"{hd}if x then \"T\" else \"F\"\n"
  | .text => put s!"{hd}\"'\" + x + \"'\"\n"
  | .list s =>
    let g ← show_ s
    put s!"{hd}match x\n  Nil => \".\"\n  Cons(h, t) => {g}(h) + \",\" + {f}(t)\n"
  | .pair a b =>
    let g ← show_ a
    let h ← show_ b
    put s!"{hd}let (p, q) = x in \"(\" + {g}(p) + \";\" + {h}(q) + \")\"\n"
  | .either a b =>
    let g ← show_ a
    let h ← show_ b
    put s!"{hd}match x\n  L2(p) => \"L\" + {g}(p)\n  R2(q) => \"R\" + {h}(q)\n"
  | .fn _ _ => put s!"{hd}\"function\"\n"
  | .flt => put s!"{hd}\"?\"\n"
partial def showVal : Val → String
  | .num n => toString n | .tru b => if b then "T" else "F" | .str s => s!"'{s}'" | .nil => "." | .cons a b => s!"{showVal a},{showVal b}"
  | .pair a b => s!"({showVal a};{showVal b})" | .left a => s!"L{showVal a}" | .right a => s!"R{showVal a}" | .clo _ _ => "function" | .flt _ => "?"


def w : World := ⟨fun _ => 0, fun _ a _ => a, fun _ _ => false⟩

/-- A program: what the model runs, and its text. -/
def program : M (List Fn × Exp × String) := do
  modify fun o => { o with fns := #[] }
  let mut sig : List (String × Ty × Ty) := []
  for _ in [0:← rnd 3] do sig := sig ++ [(← fresh "f", ← someTy 2, ← someTy 1)]
  let mut P : List Fn := []
  let mut fs := ""
  for (n, a, r) in sig do
    let v ← fresh "v"
    -- a function may call the ones before it and itself; the fuel ends those that do not
    let (body, x) ← make (sig.take (P.length + 1)) [(v, a)] r (2 + (← rnd 3))
    P := P ++ [{ param := a, ret := r, body, req := .tru true, ens := .tru true }]
    fs := fs ++ s!"fn {n}({v}: {tyText a}) -> {tyText r} = {x}\n"
  let t ← someTy 2
  let (e, x) ← make sig [] t (3 + (← rnd 3))
  let g ← show_ t
  return (P, e, String.join (← get).fns.toList ++ fs ++ s!"print({g}({x}))\n")

#eval show IO Unit from do
  let num (k : String) (d : Nat) := do return ((← IO.getEnv k).bind String.toNat?).getD d
  let seed ← num "LUME_RUN_SEED" 1; let want ← num "LUME_RUN_COUNT" 100
  let out := (← IO.getEnv "LUME_RUN_OUT").getD "run"
  let mut s : UInt64 := UInt64.ofNat (seed * 2654435761 + 88172645463325252)
  let mut o : Out := {}
  let head := "type E2[a, b] = L2(a) | R2(b)\n"
  let src ← IO.FS.Handle.mk s!"{out}.src" .write
  let exp ← IO.FS.Handle.mk s!"{out}.expected" .write
  src.putStr head
  let mut made := 0; let mut traps := 0; let mut other := 0
  while made < want do
    let (((P, e, t), o'), s') := (program.run o).run s
    s := s'
    o := o'
    match eval w true P 40 [] e with
    | .val v => src.putStr t; exp.putStrLn (showVal v); made := made + 1
    | .trap =>
      if traps < want / 10 then
        IO.FS.writeFile s!"{out}.trap{traps}.src" (head ++ t)
        traps := traps + 1
    | _ => other := other + 1
  IO.println s!"{out}: {made} programs with an answer, {traps} that trap, {other} left out (the fuel ended)"
