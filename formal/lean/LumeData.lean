/-
  formal/lean/LumeData.lean: the machine code of text, lists, records, enums and `match`, judged from outside.

      lean -o LumeCert.olean LumeCert.lean;  lean -o LumeAsm.olean LumeAsm.lean;  lean -o LumeSource.olean LumeSource.lean;
      lean -o LumeFollow.olean LumeFollow.lean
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
import LumeFollow
open Lean Elab Command LumeAsm LumeSource

namespace LumeData

/-- The quotients in a text, as `callsIn` gives the calls. -/
def quotsIn (t : T) : List (T × List T) := (callsIn (t.replace "(tdiv " "(F_tdiv ")).filterMap fun (f, xs) => if f == "F_tdiv" then some ("tdiv", xs.map (·.replace "(F_tdiv " "(tdiv ")) else none

/-- Every call in some texts as a name of its own, the same for the same text: what holds for all numbers in place of the calls holds for the calls. -/
def named (ts : List T) : List T × List String := Id.run do
  let mut names : Std.HashMap String String := {}; let mut order := #[]; let mut out := #[]
  for t in ts do
    let cs := t.toList.toArray
    let mut r := ""; let mut i := 0
    while i < cs.size do
      if cs[i]! == '(' && (cs[i+1]? == some 'F' || cs[i+1]? == some 'W') && cs[i+2]? == some '_' then
        let mut j := i + 1; let mut d := 1; let mut call := "("
        while j < cs.size && d > 0 do
          let c := cs[j]!
          if c == '(' then d := d + 1 else if c == ')' then d := d - 1
          call := call.push c; j := j + 1
        let n := match names.get? call with | some n => n | none => s!"zz{names.size}"
        if !names.contains call then names := names.insert call n; order := order.push n
        r := r ++ n; i := j
      else r := r.push cs[i]!; i := i + 1
    out := out.push r
  return (out.toList, order.toList)

/-- What was asked with names in place of calls and how that came out, written with the names in the order they come: the same thing is asked on many ways, and of many functions.
What is said to be shown here was shown by Lean of all numbers. -/
initialize asked_ : IO.Ref (Std.HashMap String (Bool × Nat)) ← IO.mkRef {}
/-- A text cut at its names. -/
def atoms (t : T) : List String := ((t.split fun c => c == ' ' || c == '(' || c == ')').filter fun w => !w.isEmpty && (w.front.isAlpha || w.front == '_') && w != "tdiv" && w != "Int" && w != "LumeAsm.tdiv" && w != "False" && w != "True").eraseDups
/-- The text with its names numbered as they come. -/
def plainly (t : T) : T := Id.run do
  let mut names : Std.HashMap String String := {}; let mut r := ""; let mut w := ""
  for c in t.toList ++ [' '] do
    if c.isAlphanum || c == '_' || c == '.' then w := w.push c else
      if !w.isEmpty then
        if (w.front.isAlpha || w.front == '_') && !w.contains '.' && w != "tdiv" && w != "Int" && w != "False" && w != "True" then
          let n := match names.get? w with | some n => n | none => s!"v{names.size}"
          if !names.contains w then names := names.insert w n
          r := r ++ n
        else r := r ++ w
        w := ""
      r := r.push c
  return r

/-- The claim `l`, the last one from the ones before it, for all that is named in it. -/
def plain_ (i : Nat) (l : List T) (vars : List String) (by_ : String) (beats : Nat) : CommandElabM (Except String Unit) := do
  let text := " ".intercalate l
  let key := by_ ++ plainly (" → ".intercalate l)
  if let some (b, n) := (← asked_.get).get? key then
    if b then return .ok () else if beats ≤ n then return .error "asked before, and not shown"
  let stmt := (String.join (l.dropLast.map (· ++ " → ")) ++ l.getLastD "").replace "(tdiv " "(LumeAsm.tdiv "
  -- what the quotients are is said beside
  let qs := (quotsIn text).eraseDups.filterMap fun (_, xs) => match xs with
    | [x, k] => ((literal? k).orElse fun _ => literal? ((k.drop 1).dropRight 1)).bind fun n => if n > 0 then some s!"have := LumeAsm.tdiv_spec {x.replace "(tdiv " "(LumeAsm.tdiv "} {k} (by decide); " else none
    | _ => none
  if !qs.isEmpty && qs.length < 13 then
    if let .ok _ ← LumeAsm.prove i [] vars stmt s!"(intro {" ".intercalate vars}; intros; {String.join qs}omega)" (if l.getLastD "" == "False" && qs.length > 3 then min beats 8000 else beats) then
      asked_.modify (·.insert key (true, beats)); return .ok ()
  let r ← LumeAsm.prove i [] vars stmt by_ beats
  let u ← until_.get
  -- where the time ended nothing is known
  if r matches .ok _ then asked_.modify (·.insert key (true, beats)) else if u == 0 || (← IO.monoMsNow) < u then asked_.modify (·.insert key (false, beats))
  return r

/-- `given` implies `goal`, for all the numbers and functions that are named. -/
def prove (i : Nat) (all given : List T) (goal : T) (vars : List String) (by_ := "asm_auto") (beats := 400000) : CommandElabM (Except String Unit) := do
  let u ← until_.get
  let now ← IO.monoMsNow
  if u > 0 && now > u then return .error "the time is over"
  -- no single proof goes on for much longer than the time that is left
  let beats := if u > 0 then min beats ((u - now) * 15 + 3000) else beats
  -- first with a name in place of every call, which is much faster
  if by_ == "(intros; omega)" || by_ == "asm_auto" then
    let (l, names) := named (given ++ [goal])
    if !names.isEmpty then
      let of (l : List T) := let text := " ".intercalate l; let a := atoms text; (names.filter a.contains) ++ namesIn vars text
      let g := l.getLastD ""; let hs := l.dropLast.eraseDups
      -- and first from what speaks of nothing but what the claim speaks of
      if goal != "False" && hs.length > 3 then
        let ns := atoms g
        let near := hs.filter fun h => (atoms h).all ns.contains
        if near.length + 2 < hs.length then
          if let .ok _ ← plain_ i (near ++ [g]) (of (near ++ [g])) "(intros; omega)" (min beats 20000) then return .ok ()
      -- then also with what says something of these, and what is known of the names in that
      if goal != "False" && hs.length > 12 then
        let ns := atoms g; let hs' := hs.map fun h => (h, atoms h)
        let about := (hs'.filter fun (_, a) => a.any ns.contains).flatMap (·.2)
        let near := (hs'.filter fun (_, a) => a.all about.contains).map (·.1)
        if near.length * 3 < hs.length * 2 then
          if let .ok _ ← plain_ i (near ++ [g]) (of (near ++ [g])) "(intros; omega)" (min beats 40000) then return .ok ()
      return ← plain_ i (hs ++ [g]) (of (hs ++ [g])) by_ beats
  let text := " ".intercalate all
  let qualified (t : T) := t.replace "(tdiv " "(LumeAsm.tdiv "
  let used := ((callsIn text).map fun (n, l) => (if n.startsWith "W_" then n else n.drop 2, l.length)).eraseDups
  LumeAsm.prove i used (namesIn vars text) (qualified (String.join (given.map (· ++ " → ")) ++ goal)) by_ beats

/-- A sum from its text; what is not one is a name. Where this reads wrongly, a claim that is made with it is not proven. -/
partial def readSum (t : T) : Sum :=
  let int? (t : T) : Option Int := if t.startsWith "(" && t.endsWith ")" then (((t.drop 1).dropRight 1).replace " : Int" "").toInt? else none
  match written? t with
  | some n => .ofInt n
  | none =>
    if !(t.startsWith "(" && t.endsWith ")") || ["(F_", "(W_", "(tdiv ", "(LumeAsm"].any (t.startsWith ·) then .name t else Id.run do
      let mut r : Sum := .ofInt 0; let mut d := 0; let mut a := ""; let mut terms := #[]
      for part in ((t.drop 1).dropRight 1).splitOn " + " do
        a := if a.isEmpty then part else a ++ " + " ++ part
        d := a.foldl (fun n c => if c == '(' then n + 1 else if c == ')' then n - 1 else n) 0
        if d == 0 then terms := terms.push a; a := ""
      if !a.isEmpty then return .name t
      for x in terms do
        match int? x with
        | some n => r := r.add (.ofInt n)
        | none => match x.splitOn ") * " with
          | k :: l@(_ :: _) => match int? (k ++ ")") with
            | some n => r := r.add ((readSum (") * ".intercalate l)).scale n)
            | none => if terms.size == 1 then return .name t else r := r.add (.name x)
          | _ => if terms.size == 1 then return .name t else r := r.add (readSum x)
      return r

/-- `given` implies `goal`, where the operators of values of every kind are, one after the other from the inside, seen to be the ones of numbers,
    and written so. Every step is a claim that Lean proves; the ones before it are given to it. -/
def return_ (x : CommandElabM (Except String Unit)) : CommandElabM Bool := return (← x) matches .ok _
def viaNumbers (i : Nat) (given : List T) (goal : T) (vars : List String) : CommandElabM Bool := do
  let mut m : List (T × Sum) := []; let mut eqs : List T := []
  -- the numbers of the claim come before what is given
  let by_ (k : Nat) (all : List T) : String := let l := (List.range k).map (s!"e{·}")
    if k == 0 then "(intros; omega)" else s!"(intro {" ".intercalate ((namesIn vars (" ".intercalate all)).map (fun _ => "_") ++ l)}; (try simp only [{", ".intercalate l}, implies_true]); first | done | (intros; omega))"
  -- the facts of the operators come one by one below
  let given := given.filter fun h => !h.startsWith "(¬ ((-9223372036854775808 : Int) ≤ "
  let ops := ((goal :: given).flatMap callsIn).eraseDups.filter fun (f, xs) => (opFact f xs).isSome && f != "F_forder"
  let signs := given.filter (·.startsWith "((F_forder ")
  if (ops.isEmpty && signs.isEmpty) || ops.length > 40 then return false
  -- the inner ones first
  for (f, xs) in (ops.toArray.qsort fun (f, xs) (g, ys) => (f :: xs).foldl (· + ·.length) 0 < (g :: ys).foldl (· + ·.length) 0).toList do
    let of (a : T) : Sum := match written? a with | some n => .ofInt n | none => (m.lookup a).getD (readSum (m.foldl (fun t (a, s) => t.replace a s.text) a))
    let some fact := opFact f xs | continue
    let v : Option Sum := match f, xs.map of with
      | "F_plus", [x, y] => some (x.add y) | "F_fminus", [x, y] => some (x.sub y) | "F_ftimes", [x, y] => some (x.mul y)
      | "F_fover", [x, y] => some (quotS x y) | "F_frest", [x, y] => some (x.sub (y.mul (quotS x y))) | "F_fneg", [x] => some (x.scale (-1)) | _, _ => none
    let some v := v | continue
    let t := s!"({f} {" ".intercalate xs})"
    -- what is inside is written as numbers already
    let e := s!"({m.foldl (fun t (a, s) => t.replace a s.text) t} = {v.text})"
    -- with what speaks of the same names, and is short
    let ns := namesIn vars e
    let near := given.filter fun h => h.length < 600 && (namesIn vars h).all ns.contains
    -- first of what is inside as it is written now
    if let some fact := opFact f (xs.map fun a => m.foldl (fun t (a, s) => t.replace a s.text) a) then
      if let .ok _ ← prove i (fact :: near ++ [e]) (fact :: near) e vars "(intros; omega)" 100000 then
        m := (t, v) :: m; eqs := eqs ++ [e]; continue
    if let .ok _ ← prove i (eqs ++ [fact] ++ near ++ [e]) (eqs ++ [fact] ++ near) e vars (by_ eqs.length (eqs ++ [fact] ++ near ++ [e])) 100000 then
      m := (t, v) :: m; eqs := eqs ++ [e]
  -- the sign of an order is the order of the two
  let mut given := given
  for h in signs do
    let some (f, xs) := (callsIn h).getLast? | continue
    let some fact := opFact f xs | continue
    let t := s!"({f} {" ".intercalate xs})"
    let op := (h.drop (t.length + 2)).takeWhile (· != ' ')
    if h != s!"({t} {op} 0)" then continue
    let of (a : T) : Sum := match written? a with | some n => .ofInt n | none => (m.lookup a).getD (readSum (m.foldl (fun t (a, s) => t.replace a s.text) a))
    let [x, y] := xs.map of | continue
    let e := s!"({x.text} {op} {y.text})"
    let ns := namesIn vars e
    let near := h :: given.filter fun h => h.length < 600 && !h.startsWith "((F_forder " && (namesIn vars h).all ns.contains
    if let .ok _ ← prove i (eqs ++ [fact] ++ near ++ [e]) (eqs ++ [fact] ++ near) e vars (by_ eqs.length (eqs ++ [fact] ++ near ++ [e])) 100000 then
      given := given.filter (· != h) ++ [e]
  if eqs.isEmpty && signs.isEmpty then return false
  -- the claim with all of that written in it, and then the claim itself, which is the same
  let goal' := m.reverse.foldl (fun t (a, s) => t.replace a s.text) (m.foldl (fun t (a, s) => t.replace a s.text) goal)
  if !eqs.isEmpty && goal' != goal then
    let same := match ((goal'.drop 1).dropRight 1).splitOn " = " with | [a, b] => a == b | _ => false
    let l := (List.range eqs.length).map (s!"e{·}")
    let ns := namesIn vars goal'
    let near := given.filter fun h => (namesIn vars h).all ns.contains
    let ok ← if same then pure true else return_ (prove i (near ++ [goal']) near goal' vars "(intros; omega)" 200000)
    if ok then
      let all := eqs ++ (if same then [] else [goal'])
      let xs := (namesIn vars (" ".intercalate (all ++ [goal]))).map (fun _ => "_") ++ l ++ (if same then [] else ["last"])
      if let .ok _ ← prove i (all ++ [goal]) all goal vars s!"(intro {" ".intercalate xs}; simp only [{", ".intercalate l}]{if same then "" else "; exact last"})" 200000 then return true
  return (← prove i (eqs ++ given ++ [goal]) (eqs ++ given) goal vars (by_ eqs.length (eqs ++ given ++ [goal])) 400000) matches .ok _

/-- Where two calls of the same function differ: the things given, two and two; and in these again. -/
partial def differ (a b : T) : List (T × T) :=

  if a == b then [] else
  let top (t : T) : Option (T × List T) := if t.startsWith "(F_" || t.startsWith "(W_" then match (callsIn t).getLast? with
      | some (f, xs) => if t == s!"({f} {" ".intercalate xs})" then some (f, xs) else none
      | none => none
    else none
  match top a, top b with
  | some (f, xs), some (g, ys) => if f == g && xs.length == ys.length then ((xs.zip ys).flatMap fun (x, y) => differ x y).eraseDups else [(a, b)]
  | _, _ => [(a, b)]

/-- The calls and the names that a text speaks of. -/
def things (vars : List String) (t : T) : List T := ((callsIn t).map fun (f, xs) => s!"({f} {" ".intercalate xs})") ++ namesIn vars t
/-- What is known on a way, each text with the things that it speaks of. -/
def around (p : Path) : Thunk (List (T × List T)) := .mk fun _ => ((known? p).eraseDups.filter fun k => k.length < 1500 && (k.splitOn "∨ ((9223372036854775808 ≤").length < 2).map fun k => (k, things p.vars k)
/-- Two sets of facts that cannot be together: shown from what speaks of the same things, and kept, for other ways of the code know the same of them. -/
def never (kept : IO.Ref (Std.HashMap String Bool)) (p : Path) (near_ : Thunk (List (T × List T))) (h : List T) : CommandElabM Bool := do
  let new := h.filter (!p.hyps.contains ·)
  if new.isEmpty then return false
  let mut about := (new.flatMap (things p.vars)).eraseDups; let mut near : List T := []
  let hyps := near_.get
  -- first with what speaks of the same things, then also with what speaks of the things in that
  for turn in [0:3] do
    let l := hyps.filter fun (_, ts) => ts.any about.contains
    if turn == 1 && l.length == near.length then continue
    near := (l.map (·.1)).toArray.qsort (· < ·) |>.toList
    about := (about ++ l.flatMap (·.2)).eraseDups
    -- at last with what is known of the operators
    let facts := if turn < 2 then [] else ((near ++ new).flatMap callsIn).eraseDups.filterMap fun (f, xs) => opFact f xs
    if turn == 2 && facts.isEmpty then break
    let key := s!"{turn / 2} {near} | {new}"
    if let some b := (← kept.get).get? key then if b then return true else continue
    let b := (← prove 0 (near ++ new ++ facts ++ ["False"]) (near ++ new ++ facts) "False" p.vars "(intros; omega)" 50000) matches .ok _
    kept.modify (·.insert key b)
    if b then return true
  return false

/-- The ways of the source that a way of the code may be on. -/
def alikeOf (kept : IO.Ref (Std.HashMap String Bool)) (i n : Nat) (p : Path) (v : Sum) (ways : List (List T × Sum × T)) (hyps : List T) (defs : Unit → List T) (far : Nat) :
    CommandElabM (Except String (List (List T × Sum × T))) := do
  let near_ := around p
  let alike ← if v.text == "no way" then pure ways else ways.filterM fun (h, _) => return !(← never kept p near_ h)
  if alike.isEmpty && v.text ≠ "no way" && v.text ≠ "no match" then
    -- no way of the source is like it. Where that is only because a number of the source does not fit there, the source has no value there; else this way of
    -- the code cannot be either, or the code gives an answer where the source gives none
    let mut only_ := false
    for (h, _) in ways do
      if h.any (·.startsWith "((-9223372036854775808 : Int) ≤ ") then
        if !(← never kept p near_ (h.filter fun k => !k.startsWith "((-9223372036854775808 : Int) ≤ ")) then only_ := true; break
    if !only_ then
      if let .error _ ← prove i (p.hyps ++ ["False"]) p.hyps "False" p.vars "(intros; omega)" 200000 then
        if let .error _ ← prove i (hyps ++ defs () ++ ["False"]) (hyps ++ defs ()) "False" p.vars (beats := far) then
          return .error s!"path {i} of {n} gives an answer where the source gives none: {p.hyps}"
  return .ok alike

/-- What the code says where it stops at a value that is no function of so many things; from 1.3 on it says of how many too. -/
def stopTexts : List T := (["lume: this value is not a function of that many arguments\\n"] ++ (List.range 12).map fun k => s!"lume: this value is not a function of that many arguments: the call gives {k}, and it takes ").map fun s => bytesCode (bytes s.toList)
def isStopText (t : Option T) : Bool := t.any stopTexts.contains

/-- A way of the source that no way of the code is on. -/
def notTaken (kept : IO.Ref (Std.HashMap String Bool)) (i : Nat) (asks : List (List T)) (ways : List (List T × T × T)) (paths : List (Path × Sum)) : CommandElabM (Option (List T)) := do
  let paths := (paths.filter fun (_, v) => v.text ≠ "no way" && v.text ≠ "no match").map fun (p, _) => (p, told p.hyps, around p)
  for (h, _) in ways do
    let mut taken := false; let says := told h
    for (p, knows, near_) in paths do
      if knows.against says then continue
      let all := distinct hash (p.hyps ++ h)
      if h.all p.hyps.contains then taken := true; break
      if ← never kept p near_ h then continue
      if let .ok _ ← prove i (all ++ ["False"]) all "False" p.vars "(intros; omega)" 50000 then continue
      taken := true; break
    if !taken then
      -- a way that is against what the function requires: `lumec` leaves out of the code what cannot be when it is called as it asks to be
      if !asks.isEmpty then
        let vars := (paths.flatMap fun (q : Path × Told × Thunk (List (T × List T))) => q.1.vars).eraseDups
        if ← asks.allM fun a => return (← prove i (a ++ h ++ ["False"]) (a ++ h) "False" vars "(intros; omega)" 50000) matches .ok _ then continue
      let vars := (paths.flatMap fun (q : Path × Told × Thunk (List (T × List T))) => q.1.vars).eraseDups
      if let .ok _ ← prove i (h ++ ["False"]) h "False" vars "(intros; omega)" 50000 then continue
      return some h
  return none

/-- A division by a written number as the code does it, by a product and a shift: `tdiv x c = m * x / 2^64 / 2^s`, or the same of `-x`. Shown for a number that is only a number, whatever
    it is made of: the proof, and the two ranges that it asks for. -/
def byProduct? (g : T) : Option (T × T) := do
  let mid := " / 18446744073709551616) / "
  let [l, k] := g.splitOn mid | none
  let k := (k.dropRight 2)
  let _ ← k.toNat?
  let [q, m] := l.splitOn " = (((" | none
  let q := q.drop 1; let m := "(" ++ m
  let m := if m.endsWith ")" then m.dropRight 1 else m
  let neg := q.startsWith "((-1) * (tdiv "
  let t := if neg then (q.drop 8).dropRight 1 else q
  if !t.startsWith "(tdiv " then none
  let some (_, [x, c]) := (quotsIn t).getLast? | none
  let c' := (c.dropWhile (· == '(')).takeWhile (·.isDigit)
  let _ ← c'.toNat?
  let u := (18446744073709551616 * (k.toNat?.getD 1) + (c'.toNat?.getD 1) - 1) / (c'.toNat?.getD 1)
  let _ := m
  let y := if neg then "(-X)" else "X"
  let z := if neg then s!"(-1) * LumeAsm.tdiv X {c}" else s!"LumeAsm.tdiv X {c}"
  let from_ := if neg then s!"((-9223372036854775808 : Int) < {x} ∧ {x} ≤ 0)" else s!"((0 : Int) ≤ {x} ∧ {x} < 9223372036854775808)"
  return (from_, s!"(intros; have key : ∀ X M : Int, M = {u} * {y} → 0 ≤ {y} → {y} < 9223372036854775808 → {z} = M / 18446744073709551616 / {k} := (by intro X M h0 h1 h2; have s := LumeAsm.tdiv_spec X {c} (by decide); omega); exact key _ _ (by omega) (by omega) (by omega))")

/-- A quotient by a written number, or the opposite of one: `(tdiv x c)`, `((-1) * (tdiv x c))`; the sign, `x` and `c`. -/
def quotOf? (t : T) : Option (Bool × T × T) := do
  let neg := t.startsWith "((-1) * (tdiv "
  let u := if neg then (t.drop 8).dropRight 1 else t
  if !u.startsWith "(tdiv " then none
  let some (_, [x, c]) := (quotsIn u).getLast? | none
  if u != s!"(tdiv {x} {c})" then none
  let k ← ((c.dropWhile (· == '(')).takeWhile (·.isDigit)).toNat?
  if k == 0 then none
  return (neg, x, c)
/-- Two quotients by the same number of two sums that are the same or opposite, and a quotient by a power of 2 that is a shift: the proof looks at the sums only, not at what they are made of. -/
def byQuotient? (g : T) : Option (T × T) := do
  let [l, r] := g.splitOn " = " | none
  let l := l.drop 1; let r := r.dropRight 1
  let one (neg : Bool) (x c : T) : T := if neg then s!"(-1) * LumeAsm.tdiv {x} {c}" else s!"LumeAsm.tdiv {x} {c}"
  match quotOf? l, quotOf? r with
  | some (m, _, c), some (n, _, d) =>
    if c != d then none
    let y := if m == n then "X" else "(-X)"
    return ("", s!"(intros; subst_vars; have key : ∀ X Y : Int, Y = {y} → {one m "X" c} = {one n "Y" c} := (by intro X Y h; have s := LumeAsm.tdiv_spec X {c} (by decide); have t := LumeAsm.tdiv_spec Y {c} (by decide); omega); exact key _ _ (by omega))")
  | some (m, x, c), none =>
    -- `= e / k`
    let k := (c.dropWhile (· == '(')).takeWhile (·.isDigit)
    if !r.endsWith s!" / {k}" then none
    let e := r.dropRight (k.length + 3)
    let y := if m then "(-X)" else "X"
    -- of a number that is negative, with `k - 1` put on
    if ((readSum e).sub ((readSum x).scale (if m then -1 else 1))).lit? == some ((k.toNat?.getD 1 : Nat) - 1 : Int) then
      return (if m then s!"(0 < {x})" else s!"({x} < 0)", s!"(intros; have key : ∀ X Y : Int, Y = {y} + ({k} - 1) → {if m then "0 < X" else "X < 0"} → {one m "X" c} = Y / {k} := (by intro X Y h h0; have s := LumeAsm.tdiv_spec X {c} (by decide); omega); exact key _ _ (by omega) (by assumption))")
    return (s!"(0 ≤ {e})", s!"(intros; have key : ∀ X Y : Int, Y = {y} → 0 ≤ Y → {one m "X" c} = Y / {k} := (by intro X Y h h0; have s := LumeAsm.tdiv_spec X {c} (by decide); omega); exact key _ _ (by omega) (by assumption))")
  | _, _ => none
/-- That a number made of one quotient by a written number fits: from this alone, that what is divided fits. -/
def byRange? (g : T) : Option (T × T) := do
  let a := "((-9223372036854775808 : Int) ≤ "
  if !g.startsWith a then none
  let [t, _] := (g.drop a.length).splitOn " ∧ " | none
  if g != fitsT t then none
  let some (_, [x, c]) := ((quotsIn t).toArray.qsort fun (_, a) (_, b) => (a.headD "").length > (b.headD "").length)[0]? | none
  let k ← ((c.dropWhile (· == '(')).takeWhile (·.isDigit)).toNat?
  if k < 2 then none
  let q := s!"(tdiv {x} {c})"
  let around := t.replace q "Q"
  if around == t || around.any fun ch => ch.isAlpha && !("QInt".toList.contains ch) then none
  return (fitsT x, s!"(intros; have key : ∀ X : Int, {fitsT "X"} → {fitsT (around.replace "Q" s!"(LumeAsm.tdiv X {c})")} := (by intro X h; have s := LumeAsm.tdiv_spec X {c} (by decide); omega); exact key _ (by assumption))")

/-- That one of a few things holds, `(a ∨ (b ∧ c) ∨ ..)`, from what holds of one of them, or of each of the few that are known: the proof goes through what is known and shows one of them. -/
def byOne? (given : List T) (g : T) : Option String :=
  if g.startsWith "(¬" || given.length > 40 then none else
  match partsBy '∨' g with
  | [_] => none
  | l =>
    let n := l.length
    let alts := (l.zip (List.range n)).map fun (x, i) =>
      let k := (partsBy '∧' x).length
      let one := "(by first | assumption | omega)"
      let e := if k == 1 then one else s!"⟨{", ".intercalate (List.replicate k one)}⟩"
      let e := if i + 1 == n then e else s!"(Or.inl {e})"
      s!"exact {String.join (List.replicate i "(Or.inr ")}{e}{String.join (List.replicate i ")")}"
    let hs := (List.range given.length).map (s!"h{·}")
    let cases := (given.zip hs).filterMap fun (h, x) => let k := if h.startsWith "(¬" then 1 else (partsBy '∨' h).length; if k > 1 then some s!"rcases {x} with {"|".intercalate (List.replicate k "_")}" else none
    some s!"(intros; rename_i {" ".intercalate hs}; {String.join (cases.map (· ++ " <;> "))}(first | {" | ".intercalate alts}))"

/-- What a value that is one of a few is, `(c = v)`: from the one fact that says so of the way that is known, and what that way asks. -/
def byWay (given : List T) (g : T) : List (List T) :=
  match ((g.drop 1).dropRight 1).splitOn " = " with
  | [a, b] =>
    let is := [s!" ∨ ({a} = {b}))", s!" ∨ ({b} = {a}))"]
    let is := is.filter fun _ => a.startsWith "(F_" || b.startsWith "(F_"
    if is.isEmpty then [] else
      let says := given.filter fun h => h.startsWith "(¬" && is.any h.endsWith
      let asksOf (h : T) : List T := (((h.drop 1).splitOn " ∨ ").dropLast).map fun t => one0 (t.drop 1)
      let one := says.filterMap fun h =>
        let asks := asksOf h
        let l := given.filter fun k => asks.contains (one0 k)
        if asks.all fun a => l.any (one0 · == a) then some (l ++ [h]) else none
      if !one.isEmpty || says.isEmpty then one else
        -- or of a few ways, of which one is known to be: with the facts that speak of what they ask
        let asks := (says.flatMap asksOf).eraseDups
        let l := given.filter fun k => asks.contains (one0 k) || (!k.startsWith "(¬" && (k.splitOn " ∨ ").length > 1 && asks.any fun a => (k.splitOn a).length > 1)
        if l.length > 12 then [] else [l ++ says]
  | _ => []

/-- What has to hold on a way through the code, `g`, from what was known there. -/
def claim_ (shown : IO.Ref (Std.HashMap T (List (List T)))) (i n : Nat) (p : Path) (given : List T) (g : T) (defsOf : List T → List T) (far seconds : Nat) : CommandElabM (Except String Unit) := do
  -- first with what speaks of the same names, and not of words that went round
  let ns := namesIn p.vars g
  let close := given.filter fun h => (h.splitOn "∨ ((9223372036854775808 ≤").length < 2 && (namesIn p.vars h).all ns.contains
  -- what is shown of less is shown of more: the same claim comes again on many ways
  if ((← shown.get).getD g []).any fun l => l.all close.contains then return .ok ()
  if let some by_ := byOne? given g then
    if let .ok _ ← prove i (given ++ [g]) given g p.vars by_ 200000 then return .ok ()
  for l in byWay given g do
    if let .ok _ ← prove i (l ++ [g]) l g p.vars "(intros; omega)" 100000 then return .ok ()
  if let some (range, by_) := byProduct? g then
    if (← prove i (close ++ [range]) close range p.vars "asm_auto" 100000) matches .ok _ then
      if let .ok _ ← prove i ([range, g]) [range] g p.vars by_ 100000 then
        shown.modify fun m => m.insert g (close :: m.getD g []); return .ok ()
  if let some (range, by_) := byRange? g then
    if close.contains range || (← prove i (close ++ [range]) close range p.vars "(intros; omega)" 20000) matches .ok _ then
      if let .ok _ ← prove i ([range, g]) [range] g p.vars by_ 100000 then
        shown.modify fun m => m.insert g (close :: m.getD g []); return .ok ()
  if let some (range, by_) := byQuotient? g then
    if range != "" then if close.contains range || (← prove i (close ++ [range]) close range p.vars "(intros; omega)" 40000) matches .ok _ then
      if let .ok _ ← prove i ([range, g]) [range] g p.vars by_ 100000 then
        shown.modify fun m => m.insert g (close :: m.getD g []); return .ok ()
  -- from the ranges alone, which are the same on other ways too
  let ranges := close.filter fun h => h.startsWith "((-9223372036854775808 : Int) ≤ " || h.startsWith "((-4611686018427387904 : Int) ≤ "
  if g.startsWith "((-" && ranges.length < close.length then if let .ok _ ← prove i (ranges ++ [g]) ranges g p.vars "asm_auto" 40000 then
    shown.modify fun m => m.insert g (ranges :: m.getD g []); return .ok ()
  if let .ok _ ← prove i (close ++ [g]) close g p.vars "asm_auto" 100000 then
    shown.modify fun m => m.insert g (close :: m.getD g []); return .ok ()
  let ds := defsOf (g :: close)
  if !ds.isEmpty then if let .ok _ ← prove i (close ++ ds ++ [g]) (close ++ ds) g p.vars "(intros; omega)" 200000 then return .ok ()
  if ← viaNumbers i close g p.vars then
    shown.modify fun m => m.insert g (close :: m.getD g []); return .ok ()
  let given := given ++ defsOf (g :: given)
  if let .ok _ ← prove i (given ++ [g]) given g p.vars (beats := far) then return .ok ()
  if let .error e ← prove i (close ++ [g]) close g p.vars "asm_auto" (min 4000000 (seconds * 20000)) then return .error s!"path {i} of {n}, a claim on the way not proven: {g} :: {e}{if (← IO.getEnv "LUME_GIVEN").isSome then " GIVEN " ++ "\n   ".intercalate given else ""}"
  return .ok ()

/-- What the source says that a call gives, where that is one thing whatever holds: `(F_g x) = ..`, and for one that changes the world `(W_g x w) = ..`. A function that calls
    itself is not opened. That the code of `g` gives it is what is proven of `g`. -/
def bodyOf (w : World) (n : T) (xs : List T) : Option T := do
  let isF := n.startsWith "F_"
  -- the field of a record that is written out, and the first things of a list that is
  let made (t : T) : Option (T × List T) := if t.startsWith "(F_" then (callsIn t).getLast?.filter fun (f, ys) => t == s!"({f} {" ".intercalate ys})" else none
  if n.startsWith "F_fld_" then if let [x] := xs then if let some (f, ys) := made x then
    let g := n.drop 6
    if f.startsWith "F_mk_" then
      let names := if ys.length == 1 then [f.drop 5] else (f.drop 5).splitOn "_"
      if names.length == ys.length then return ← (names.zip ys).lookup g
    if f == "F___lume_rec_update" then if let [y, z] := ys then if let some (h, [v]) := made z then return if h == "F_mk_" ++ g then v else s!"({n} {y})"
  if n == "F_lidx" then if let [x, k] := xs then if let some ("F_con_Cons", [a, _]) := made x then if (written? k) == some 0 then return a
  if n == "F_part_Cons_0" || n == "F_part_Cons_1" then if let [x] := xs then if let some ("F_con_Cons", [a, b]) := made x then return if n == "F_part_Cons_0" then a else b
  if n == "F_count" && xs == ["(F_con_Nil 0)"] then return "((0 : Int))"
  if !isF && !n.startsWith "W_" then none
  let g ← w.fns.find? (·.name == n.drop 2)
  if g.law || (callsOf g.body).contains g.name then none
  let cx := { w.cx with plain := [], merged := false }
  let k := g.params.length
  let (ys, state) ← if xs.length == k + 1 && (isF == false || !(k == 0 && xs == ["0"])) then some (xs.take k, some (xs.getLastD "")) else if isF && (xs.length == k || k == 0 && xs == ["0"]) then some (xs.take k, none) else none
  let env := (g.params.zip (g.types.zip ys)).map fun (p, t, x) => (p, valueOf cx t x)
  let env := match state with | some u => ("#w", V.code u (.mk "#" [])) :: env | none => env
  let .ok [(h, v)] := (eval cx 0 env g.body : Except String _) | none
  if h.any fun t => !t.startsWith "#" then none
  if isF then some (codeOf v) else (worldOf h).orElse fun _ => state
/-- Two values that are the same when the functions in them are opened: one that the code has opened in one place and calls in another. The claims, and how one becomes the other. -/
def openBoth (w : World) (l r : T) : List T × T × T := Id.run do
  let mut l := l; let mut r := r; let mut eqs : Array T := #[]
  for _ in [0:80] do
    if l == r || l.length + r.length > 60000 then break
    let cl := (callsIn l).eraseDups; let cr := (callsIn r).eraseDups
    let only := (cl.filter (!cr.contains ·)) ++ (cr.filter (!cl.contains ·))
    let mut found := false
    -- the outer ones first
    let outer (l : List (T × List T)) := (l.toArray.qsort fun (f, xs) (g, ys) => (f :: xs).foldl (· + ·.length) 0 > (g :: ys).foldl (· + ·.length) 0).toList
    for (f, xs) in outer only ++ outer (cl.filter (cr.contains ·)) do
      let some v := bodyOf w f xs | continue
      let t := s!"({f} {" ".intercalate xs})"
      if v == t then continue
      l := l.replace t v; r := r.replace t v; eqs := eqs.push s!"({t} = {v})"; found := true; break
    if !found then break
  return (eqs.toList, l, r)

/-- Two values held against each other through the names in them: a name is opened only where it stands against something else, and each two only once. What is left to be shown, and
    then, in this order, what follows: an equality, from what the names stand for and from the equalities before it that are used. -/
partial def throughNames (defOf : T → Option T) (l r : T) : List (T × T) × List (T × List T × List T) :=
  let (_, _, _, leaves, steps) := (go l r).run (0, {}, #[], #[])
  (leaves.toList, steps.toList)
where
  eq (l r : T) : T := s!"({l} = {r})"
  go (l r : T) : StateM (Nat × Std.HashSet (T × T) × Array (T × T) × Array (T × List T × List T)) Unit := do
    let (n, seen, ls, st) ← get
    if l == r || seen.contains (l, r) || n > 400 then return
    set (n + 1, seen.insert (l, r), ls, st)
    match defOf l, defOf r with
    | none, none =>
      let d := differ l r
      if d.isEmpty || d == [(l, r)] then modify fun (n, s, ls, st) => (n, s, ls.push (l, r), st)
      else
        for (a, b) in d do go a b
        modify fun (n, s, ls, st) => (n, s, ls, st.push (eq l r, [], d.map fun (a, b) => eq a b))
    | dl, dr =>
      let l' := dl.getD l; let r' := dr.getD r
      let d := differ l' r'
      let d := if d.isEmpty && l' != r' then [(l', r')] else d
      for (a, b) in d do go a b
      let defs := (dl.toList.map fun x => eq l x) ++ dr.toList.map fun x => eq r x
      modify fun (n, s, ls, st) => (n, s, ls, st.push (eq l r, defs, d.map fun (a, b) => eq a b))

/-- An operation on bits of written numbers, or of what such operations give: its value. -/
partial def bitsOf? (t : T) : Option Int :=
  match written? t with
  | some n => some n
  | none => if t.length > 400 then none else if t.startsWith "(F_bit_" then (match (callsIn t).getLast? with
      | some (f, [a, b]) => if t != s!"({f} {a} {b})" then none else do onBits (f.drop 2) (← bitsOf? a) (← bitsOf? b)
      | _ => none)
    else if !t.startsWith "(" || t.startsWith "(F_" then none else
      -- a sum, or a product
      match partsBy '+' t, partsBy '*' t with
      | a :: b :: l, _ => do (a :: b :: l).foldlM (fun n x => do return n + (← bitsOf? x)) 0
      | _, a :: b :: l => do (a :: b :: l).foldlM (fun n x => do return n * (← bitsOf? x)) 1
      | _, _ => literal? ((t.drop 1).dropRight 1)

/-- What such an operation is, written out, and the tag of what is made in plain sight. -/
def groundFact (w : World) (f : T) (xs : List T) : Option T :=
  if f.startsWith "F_bit_" then
    if xs.any (fun x => (x.splitOn "(F_bit_").length > 1) then
      let t := s!"({f} {" ".intercalate xs})"
      (bitsOf? t).map fun v => s!"({t} = {(Sum.ofInt v).text})"
    else none
  -- by what the two say in the library: what is an `Err` is bad
  else if f == "F___lume_iserr" then let x := " ".intercalate xs; some s!"((F___lume_iserr {x}) = 0 ∨ (F___lume_bad {x}) ≠ 0)"
  else if f == "F_tag" then
    let x := xs.headD ""
    if xs.length == 1 && x.startsWith "(F_con_" then
      match tagOf w ((x.drop 7).takeWhile (· != ' ')) with | .ok k => some s!"((F_tag {x}) = {(Sum.ofInt k).text})" | .error _ => none
    else none
  else none
/-- The operations on bits in some calls whose value is seen, and that value. -/
def workedOut (cs : List (T × List T)) : List (T × T) := cs.filterMap fun (f, xs) =>
  if f.startsWith "F_bit_" then (let t := s!"({f} {" ".intercalate xs})"; (bitsOf? t).map fun v => (t, (Sum.ofInt v).text)) else none

/-- That what the code gives on a way, or the state it leaves, is what the source says: `g`, on the way `h` through the source, whose value is `x`. -/
partial def same_ (w : World) (i n : Nat) (p : Path) (v : Sum) (h : List T) (g x : T) (hyps : List T) (sc mc : List (T × List T)) (defsOf : List T → List T) (opened : T → T) (far : Nat) (deep := true) : CommandElabM (Except String Unit) := do
  let h := h.filter (!hyps.contains ·)
  -- of two numbers, `F_plus` is the sum
  let cs := ((g :: h ++ hyps).flatMap callsIn).eraseDups
  let plus := (cs.filterMap fun (f, xs) => opFact f xs) ++ cs.filterMap fun (f, xs) => groundFact w f xs
  -- what a function that gives an `int` gives is a number of 64 bits
  let int (f : T) (xs : List T) : Option T := if f.startsWith "F_" && (w.fns.find? (·.name == f.drop 2)).any (·.ret == intT) then some (fitsT s!"({f} {" ".intercalate xs})") else none
  -- first with what is known of the values only; then with how they are written; then with all
  let quick := "(intros; omega)"
  let first := p.hyps ++ h ++ plus
  let hyps := hyps ++ plus
  let some_ := hyps.filter fun h => (h.splitOn "old_").length < 2 && (h.splitOn "∨ ((9223372036854775808 ≤").length < 2
  let all_ : CommandElabM Bool := do
    if let .ok _ ← prove i (first ++ [g]) first g p.vars quick 100000 then return true
    if let .ok _ ← prove i (some_ ++ h ++ [g]) (some_ ++ h) g p.vars quick 100000 then return true
    viaNumbers i (some_ ++ h) g p.vars
  -- two calls, or two names, are the same because what is given to them is: that is looked at first
  let calls := match (named [g]).1 with | [t] => (match ((t.drop 1).dropRight 1).splitOn " = " with | [a, b] => a != b && !a.contains ' ' && !b.contains ' ' | _ => false) | _ => false
  if !calls then if ← all_ then return .ok ()
  -- what the bits of written numbers give, written out: a product with it is of one number then
  let worked := workedOut cs
  if !calls && worked.any fun (t, _) => (g.splitOn t).length > 1 then
    let r (s : T) := worked.foldl (fun s (t, v) => s.replace t v) s
    if let .ok _ ← prove i ((some_ ++ h).map r ++ [r g]) ((some_ ++ h).map r) (r g) p.vars quick 200000 then return .ok ()
  let facts (e : T) : List T := (callsIn e).eraseDups.flatMap fun (f, xs) => (opFact f xs).toList ++ (int f xs).toList
  -- then thing by thing: the same function of the same things gives the same
  let halves := match g.splitOn " = " with
    | [l, r] => some ((l.drop 1), (r.dropRight 1))
    | _ => if g == s!"({x} = {v.text})" then some (x, v.text) else none
  if let some (l, r) := halves then
    let d := differ l r
    if !d.isEmpty && d != [(l, r)] then
      let eqs := d.map fun (a, b) => s!"({a} = {b})"
      let mut each_ := true
      for e in eqs do
        -- also what the names of long values in it stand for
        let ds := defsOf [e]
        let near := let ns := namesIn p.vars (" ".intercalate (e :: ds)); ((some_ ++ h).filter fun k => (namesIn p.vars k).all ns.contains) ++ facts (" ".intercalate (e :: ds)) ++ ds
        if let .ok _ ← prove i (near ++ [e]) near e p.vars quick 100000 then continue
        if ← viaNumbers i near e p.vars then continue
        if opened g != g then each_ := false; break
        if let .ok _ ← prove i (first ++ [e]) first e p.vars quick 200000 then continue
        if let .ok _ ← prove i (some_ ++ h ++ [e]) (some_ ++ h) e p.vars quick 400000 then continue
        each_ := false; break
      if each_ then if let .ok _ ← prove i (eqs ++ [g]) eqs g p.vars "(intros; congr)" 400000 then return .ok ()
  -- the same, name by name
  if let some (l, r) := halves then
    let defOf (x : T) : Option T := if x.contains ' ' then none else (defsOf [x]).head?.bind fun d => if d.startsWith s!"({x} = " then some ((d.drop (x.length + 4)).dropRight 1) else none
    let (leaves, steps) := throughNames defOf l r
    if !steps.isEmpty && steps.length < 200 then
      let mut each_ := true
      for (a, b) in leaves do
        let e := s!"({a} = {b})"
        let ds := defsOf [e]
        let near := let ns := namesIn p.vars (" ".intercalate (e :: ds)); ((some_ ++ h).filter fun k => (namesIn p.vars k).all ns.contains) ++ facts (" ".intercalate (e :: ds)) ++ ds
        if ← (byWay (hyps ++ h) e).anyM fun l => return (← prove i (l ++ [e]) l e p.vars quick 100000) matches .ok _ then continue
        if let some ("", by_) := byQuotient? e then if let .ok _ ← prove i (ds ++ [e]) ds e p.vars by_ 100000 then continue
        if let .ok _ ← prove i (near ++ [e]) near e p.vars quick 100000 then continue
        if ← viaNumbers i near e p.vars then continue
        if let .ok _ ← prove i (some_ ++ h ++ ds ++ [e]) (some_ ++ h ++ ds) e p.vars quick 400000 then continue
        each_ := false; break
      if each_ then
        let mut shown_ : Std.HashSet T := leaves.foldl (fun m (a, b) => m.insert s!"({a} = {b})") {}
        for (e, defs, before) in steps do
          -- only what was shown is used
          if !before.all shown_.contains then each_ := false; break
          let from_ := defs ++ before
          shown_ := shown_.insert e
          if let .ok _ ← prove i (from_ ++ [e]) from_ e p.vars "(intros; subst_vars; first | rfl | congr)" 400000 then continue
          if let .ok _ ← prove i (from_ ++ [e]) from_ e p.vars "(intros; simp only [*])" 400000 then continue
          each_ := false; break
      if each_ && (steps.getLast?.map (·.1)) == some g then return .ok ()
  -- the same with the names opened
  let g' := opened g
  if g' != g && g'.length < 20000 then
    if let [l, r] := g'.splitOn " = " then
      let d := differ (l.drop 1) (r.dropRight 1)
      if !d.isEmpty && d != [(l.drop 1, r.dropRight 1)] then
        let eqs := d.map fun (a, b) => s!"({a} = {b})"
        let known_ := (first ++ some_).map opened
        let mut each_ := true
        for e in eqs do
          let near := let ns := namesIn p.vars e; (known_.filter fun k => (namesIn p.vars k).all ns.contains) ++ facts e
          if let .ok _ ← prove i (near ++ [e]) near e p.vars quick 200000 then continue
          if ← viaNumbers i near e p.vars then continue
          if let .ok _ ← prove i (known_ ++ [e]) known_ e p.vars quick 400000 then continue
          each_ := false; break
        if each_ then if let .ok _ ← prove i (eqs ++ [g']) eqs g' p.vars "(intros; congr)" 400000 then
          let ds := defsOf [g]
          -- the names are only names: with them put in, it is what was just proven
          if let .ok _ ← prove i (ds ++ [g', g]) (ds ++ [g']) g p.vars "(intros; subst_vars; assumption)" 400000 then return .ok ()
  if let [l, r] := g'.splitOn " = " then
    let (eqs, l', r') := if deep then openBoth w (l.drop 1) (r.dropRight 1) else ([], "", "")
    -- what is still not the same after that has to be shown thing by thing
    let rest := s!"({l'} = {r'})"
    if !eqs.isEmpty && l'.length + r'.length < 60000 then
      if ← (if l' == r' then pure true else return (← same_ w i n p v h rest x hyps sc mc defsOf opened far false) matches .ok _) then
        let all := eqs ++ (if l' == r' then [] else [rest])
        let vs := (namesIn p.vars (" ".intercalate (all ++ [g']))).map (fun _ => "_")
        let es := (List.range eqs.length).map (s!"e{·}")
        let by_ := if l' == r' then s!"(intro {" ".intercalate (vs ++ es)}; rw [{", ".intercalate es}])" else s!"(intro {" ".intercalate (vs ++ es)} last; rw [{", ".intercalate es}]; exact last)"
        if let .ok _ ← prove i (all ++ [g']) all g' p.vars by_ 400000 then
          if g' == g then return .ok ()
          let ds := defsOf [g]
          if let .ok _ ← prove i (ds ++ [g', g]) (ds ++ [g']) g p.vars "(intros; subst_vars; assumption)" 400000 then return .ok ()
  let ds := defsOf (g :: first)
  if !ds.isEmpty then if let .ok _ ← prove i (first ++ ds ++ [g]) (first ++ ds) g p.vars quick 200000 then return .ok ()
  let hyps := hyps ++ defsOf (g :: h ++ hyps)
  if let .ok _ ← prove i (hyps ++ h ++ [g]) (hyps ++ h) g p.vars (beats := far) then return .ok ()
  -- the same function of the same things gives the same
  -- also a quotient by a number that is not written
  let over (l : List T) := (l.flatMap quotsIn).eraseDups.filter fun (_, xs) => (literal? (xs.getD 1 "")).isNone && (literal? (((xs.getD 1 "").drop 1).dropRight 1)).isNone
  let sc := sc ++ over (g :: h); let mc := mc ++ over (v.text :: hyps)
  let facts := sc.flatMap fun (f, xs) => mc.filterMap fun (g, ys) =>
    if f == g && xs ≠ ys && xs.length == ys.length then some s!"({" ∨ ".intercalate ((xs.zip ys).map fun (x, y) => s!"{x} ≠ {y}")} ∨ ({f} {" ".intercalate xs}) = ({g} {" ".intercalate ys}))" else none
  if let .error e ← prove i (hyps ++ h ++ facts ++ [g]) (hyps ++ h ++ facts) g p.vars (beats := far) then return .error s!"path {i} of {n} not proven: {g} :: {e}{if (← IO.getEnv "LUME_GIVEN").isSome then " PARTS " ++ "   \n   ".intercalate ((match halves with | some (l, r) => (throughNames (fun x => if x.contains ' ' then none else (defsOf [x]).head?.bind fun d => if d.startsWith s!"({x} = " then some ((d.drop (x.length + 4)).dropRight 1) else none) l r).1 | none => []).map fun (a, b) => a ++ "   <>   " ++ b) ++ " KNOWN " ++ toString p.hyps ++ " WAY " ++ toString h++ " DEFS " ++ toString (defsOf [g]) else ""}"
  return .ok ()

/-- The names that `let` gives somewhere in an expression. -/
partial def bound : E → List String
  | .let_ v a b => v :: bound a ++ bound b
  | .num _ | .var _ | .tru _ | .str _ => []
  | .bin _ a b => bound a ++ bound b
  | .not a | .field a _ => bound a
  | .ite a b c => bound a ++ bound b ++ bound c
  | .call _ l | .list l => l.flatMap bound
  | .rec_ l => l.flatMap fun (_, e) => bound e
  | .upd e l => bound e ++ l.flatMap fun (_, e) => bound e
  | .mtch e l => bound e ++ l.flatMap fun (_, _, e) => bound e

/-- Whether there is something asked in it. -/
partial def hasWays : E → Bool
  | .ite .. | .mtch .. => true
  | .let_ _ a b | .bin _ a b => hasWays a || hasWays b
  | .call _ l | .list l => l.any hasWays
  | .not a | .field a _ => hasWays a
  | .rec_ l => l.any fun (_, e) => hasWays e
  | _ => false
/-- The calls in some texts of functions that are read and have a few ways, with what each way says. `cx` reads all but these. -/
def briefOf (cx : Ctx) (few : List Fun) (texts : List T) : List (T × List T × List (List T × T)) := Id.run do
  let mut todo := texts; let mut out : List (T × List T × List (List T × T)) := []; let mut seen : Std.HashSet T := {}
  for _ in [0:200] do
    let t :: rest := todo | break
    todo := rest
    for (f, xs) in (callsIn t).eraseDups do
      let some g := few.find? (s!"F_{·.name}" == f) | continue
      let c := s!"({f} {" ".intercalate xs})"
      if seen.contains c || g.params.length ≠ xs.length || out.length > 60 then continue
      seen := seen.insert c
      let vs := (g.types.zip xs).map fun (t, x) => match literal? x with | some n => .num (.ofInt n) | none => valueOf cx t x
      let .ok ways := eval cx 0 (g.params.zip vs) g.body | continue
      if ways.length < 2 || ways.length > 9 || ways.any (fun (h, _) => h.any (·.startsWith "#")) then continue
      let says := ways.map fun (h, v) => let e := s!"({c} = {codeOf v})"; if h.isEmpty then e else s!"({" ∨ ".intercalate (h.map (s!"¬{·}") ++ [e])})"
      out := out ++ [(c, says, ways.map fun (h, v) => (h, codeOf v))]
      todo := todo ++ ways.flatMap fun (h, v) => codeOf v :: h
  return out

def toldOf (l : List (T × List T × List (List T × T))) : String :=
  "PICKS\n" ++ "\n".intercalate (l.map fun (c, _, vs) => s!"{c}: " ++ "; ".intercalate (vs.map fun ((h, v) : List T × T) => s!"{h.map (fun (x : T) => x.takeRight 90)} -> {v.take 80}"))
/-- `nth`: the first parameter is the function value whose number is this one. -/
def judge (shown : IO.Ref (Std.HashMap T (List (List T)))) (w : World) (f₀ : Fun) (c : Array Line) (seconds : Nat) (second := false) (nth : Option Nat := none) (brief := false) (aside := false) : CommandElabM (Except String Nat) := do
  -- the second version has the parts of a parameter in place of it
  let parts : List (String × String × List (String × Ty)) := if !second then [] else ((w.apart.lookup f₀.name).getD []).filterMap fun (k, l) => do
    let fs ← partsOf w l
    let t := f₀.types.getD k unknown
    return (f₀.params.getD k "?", l, (List.range fs.length).zip fs |>.map fun (i, g) => (g, if (listed? l).isSome then partTy w "Cons" 0 t else match con? l with | some (c, _) => partTy w c i t | none => fieldTy w g t))
  let number (q g : String) : Option Nat := if q == "__cl" && g == "__fn_id" then nth else none
  let f := if parts.isEmpty then f₀ else
      let l := (f₀.params.zip f₀.types).flatMap fun (q, t) => match parts.lookup q with | some (_, fs) => fs.map fun (g, u) => (s!"{q}__{g}", u) | none => [(q, t)]
      { f₀ with name := "__rsr_" ++ f₀.name, params := l.map (·.1), types := l.map (·.2) }
  let start ← IO.monoMsNow
  -- how far the two last tries go, that have all that is known: as far as the time that is given
  let far := min 400000 (seconds * 5000)
  let late : CommandElabM Bool := return (← IO.monoMsNow) - start > 1000 * seconds
  let regs := ["rdi", "rsi", "rdx", "rcx", "r8", "r9"]
  let kept := ["rbx", "r12", "r13", "r14", "r15"]
  let first : Path := { regs := kept.map fun r => (r, .name s!"old_{r}"), vars := "w0" :: kept.map (s!"old_{·}"),
                        rep := kept.map fun r => fitsT s!"old_{r}", bound := kept.map fun r => (s!"old_{r}", -half, half - 1) }
  let r := (do
    let ps := (f₀.params.zip f₀.types).map fun (p, t) => match parts.lookup p with
      | some (l, fs) =>
        let vs := fs.map fun (g, u) => (g, match number p g with | some n => .num (.ofInt n) | none => valueOf w.cx u s!"n_{p}__{g}")
        (p, if (listed? l).isSome then vs.foldr (fun (_, v) r => .con "Cons" [v, r] t) (.con "Nil" [] t) else match con? l with | some (c, _) => .con c (vs.map (·.2)) t | none => .recd vs t)
      | none => (p, match (if p == "__cl" then nth else none) with
        | some n => .recd [("__env", .code "n___cl____env" unknown), ("__fn_id", .num (.ofInt n))] unknown
        | none => valueOf w.cx t s!"n_{p}")
    -- a function that is read, that does not call itself and that this code never calls, had its body put in the place of the call
    let calls := c.toList.flatMap fun l => match l with | .ins "jmp" [g] => if g.startsWith "." then [] else [base g] | .ins "call" [g] => (if g == "#tlen" then "__lume_p_len" else base g) :: (if (base g).startsWith "__tr_" then [(((base g).drop 5).splitOn "_a").headD ""] else []) | _ => []
    let cx := { w.cx with onCon := false, short := true, aside, plain := w.fns.filter fun g => !calls.contains g.name && g.name ≠ f₀.name && !(callsOf g.body).contains g.name }
    -- the small functions with a few ways, that were done in place, stay calls
    let few := if !brief then [] else cx.plain.filter fun g => !(cx.effects.any (·.1 == g.name)) && hasWays g.body && (match eval { cx with plain := [], aside := false } 0 (g.params.zip ((g.params.zip g.types).map fun (p, t) => valueOf cx t s!"n_{p}")) g.body with | .ok l => l.length > 1 && l.length < 9 | _ => false)
    if brief && !aside && few.isEmpty then throw "no call in place to be short of"
    let cx := { cx with plain := cx.plain.filter fun g => !few.any (·.name == g.name) }
    let ways ← match eval cx 4 ps f.body with
      | .error "too many ways through the source" => eval { cx with merged := true } 4 ps f.body
      -- a function whose body names what has no name here stays a call
      | .error e => if e.startsWith "the name " || e.startsWith "a function that is made" then eval { cx with plain := [] } 4 ps f.body else .error e
      | r => r
    let picks := if aside then (ways.flatMap fun (h, _) => h.filterMap oneOf?).eraseDups else []
    let ways := if aside then ways.map fun (h, v) => (h.filter (!·.startsWith "#b"), v) else ways
    if aside && picks.isEmpty then throw "no value that is one of a few"
    if picks.length > 400 then throw "too many values that are one of a few"
    -- that a length is not negative always holds
    let always (x : T) : Bool := x.startsWith "((F_count " && x.endsWith ") ≥ 0)"
    let says (c : T) (l : List (List T × T)) : List T := l.map fun (h, v) => s!"({" ∨ ".intercalate ((h.filter (!always ·)).map (s!"¬{·}") ++ [s!"({c} = {v})"])})"
    let calls := (if brief then briefOf { cx with aside := false } few (ways.flatMap (fun (h, v) => codeOf v :: h) ++ picks.flatMap fun (_, l) => l.flatMap fun (h, v) => v :: h) else []) ++
      picks.map fun (c, l) => (c, says c l, l.flatMap fun (h, v) =>
        -- what always holds is not asked by the code
        let h := h.filter fun x => !x.startsWith "((-9223372036854775808 : Int) ≤ " && !always x
        -- where one of a few things is asked, each of them is a way
        let ws := h.foldl (fun out x => let ws := waysToHold x; if out.length * ws.length > 24 then out.map (· ++ [x]) else out.flatMap fun h => ws.map (h ++ ·)) [[]]
        ws.map fun h => (h, v))
    if w.picks then throw (toldOf calls)
    let w := { w with brief := calls, briefOf := byGiven calls }
    let first := { first with rep := first.rep ++ calls.flatMap (·.2.1) }
    let mut p := first
    for ((q, t), k) in ((f.params.zip f.types).zip (List.range f.params.length)).drop 6 do
      let (p', x) ← word w { p with vars := p.vars ++ [s!"n_{q}"] } (.name s!"n_{q}") t
      p := { p' with slots := (((16 + 8 * (k - 6) : Nat) : Int), x) :: p'.slots }
    for ((q, t), r) in (f.params.zip f.types).zip regs do
      if let some n := nth then
        if q == "__cl____fn_id" then p := setReg p r (.ofInt (2 * n + 1)); continue
        if q == "__cl" then
          let (p', x) ← word w { p with vars := p.vars ++ ["n___cl____env"] } (.name s!"(F_mk___env___fn_id n___cl____env {(Sum.ofInt (n : Int)).text})") unknown
          p := setReg p' r x; continue
      let (p', x) ← word w { p with vars := p.vars ++ [s!"n_{q}"] } (.name s!"n_{q}") t
      p := setReg p' r x
    framed c f.params.length halts
    let paths ← follow w f c p
    for (q, v) in paths do if q.wiped.any fun x => (namesOf w.fresh w.clean q.defs x).any fun x => holds w.fresh w.clean x v.text then throw "what was wiped is given back"
    return (ways.map fun (h, v) => (h, (codeOf v, (worldOf h).getD "w0")), paths) : R _).run' 0
  match r with
  | .error e => return .error s!"not read: {e}"
  | .ok (ways, paths) =>
    -- to find the ways has its own time
    let start ← IO.monoMsNow
    until_.set (start + 1000 * seconds)
    let late : CommandElabM Bool := return (← IO.monoMsNow) - start > 1000 * seconds
    -- a function that only stops, in the source and in the code: what is claimed on the way is still to be proven
    let onlyStops := !ways.isEmpty && paths.all fun (_, v) => v.text == "no way" || v.text == "no match"
    let mut stopsAsAsked := false
    if onlyStops then
      if paths.any fun (_, v) => v.text == "no match" then return .error "not read: no path gives an answer"
      -- a call of a value, where no function of the program is given that many things: such a value cannot be, and the code stops there
      if nth.isNone && c.any fun l => match l with | .ins o [g] => (o == "call" || o == "jmp") && w.stops.contains g | _ => false then stopsAsAsked := true
      let used := (callsWith f₀.body).filterMap fun (g, k) => if g == "@apply" then some (k - 1) else if f₀.params.contains g || (bound f₀.body).contains g then some k else none
      if nth.isNone && used.any w.none_.contains && c.any fun l => match l with | .ins "leaq" [l, "%rdi"] => isStopText (w.data.texts.lookup (l.dropRight 6)) | _ => false then stopsAsAsked := true
      if !second && nth.isNone && (w.apart.lookup f.name).isSome then stopsAsAsked := true
      if !stopsAsAsked then return .error "not read: no path gives an answer"
      if paths.isEmpty then return .ok 0
    -- the names of long values, from the source and from the code: one name, one value
    let isDef (h : T) : Bool := (h.startsWith "(d" || h.startsWith "(u") && match h.splitOn " = " with
      | d :: rest => d.drop 2 == s!"{hash ((" = ".intercalate rest).dropRight 1)}"
      | [] => false
    let fromSource := (ways.flatMap (·.1)).filter isDef |>.eraseDups.map fun h => (((h.drop 1).splitOn " = ").headD "", h)
    let mut byName : Std.HashMap T T := {}; let mut listed : Array (T × T) := #[]
    for (d, h) in fromSource ++ paths.flatMap fun (q : Path × Sum) => q.1.defs.map fun (x : T × T) => (x.1, s!"({x.1} = {x.2})") do
      match byName.get? d with
      | some g => if h != g then return .error "not read: two long values with one name"
      | none => byName := byName.insert d h; listed := listed.push (d, h)
    let names : List (T × T) := listed.toList
    let ways := ways.map fun (h, x) => (h.filter fun k => !isDef k && !k.startsWith "#w", x)
    -- the definitions of the names in some texts, and of the names in these
    let table := byName
    let wordsOf (t : T) : List T := (t.split fun c => !(c.isAlphanum || c == '_')).filter fun x => (x.startsWith "d" || x.startsWith "u") && table.contains x
    let defsOf (l : List T) : List T := Id.run do
      let mut have_ : Std.HashSet T := {}; let mut out := #[]; let mut todo := l
      for _ in [0:12] do
        let mut new := []
        for t in todo do
          for x in wordsOf t do
            if !have_.contains x then have_ := have_.insert x; new := new ++ [(table.get? x).getD ""]
        if new.isEmpty then break
        out := out ++ new.toArray; todo := new
      return out.toList
    -- a text with every name in it as what it stands for
    let opened (t : T) : T := Id.run do
      let mut t := t
      for _ in [0:12] do
        if (wordsOf t).isEmpty then break
        let put (w : String) : String := match table.get? w with | some h => (" = ".intercalate ((h.splitOn " = ").drop 1)).dropRight 1 | none => w
        let (out, w) := t.foldl (fun (out, w) c => if c.isAlphanum || c == '_' then (out, w.push c) else (out ++ put w |>.push c, "")) ("", "")
        let new := out ++ put w
        if new.length > 20000 then break
        t := new
      return t
    let kept ← liftIO (IO.mkRef ({} : Std.HashMap String Bool))
    let mut i := 0; let mut claimed : Std.HashSet (List T × T) := {}
    -- for who looks for a mistake in this file: what is known on each way, and what it gives
    if (← liftIO (IO.getEnv "LUME_WAYS")).isSome then
      for (h, x, u) in ways do logInfo m!"{f.name}, a way of the source: {h} gives {x} and {u}"
      for (p, v) in paths do logInfo m!"{f.name}, a way of the code: {p.hyps} gives {v.text} and {p.world}{if (← liftIO (IO.getEnv "LUME_WAYS")) == some "2" then s!" REP {"\n   ".intercalate p.rep} GHOST {"\n   ".intercalate (p.ghost.map fun (a, b) => a.text ++ " ~ " ++ b.text)} DEFS {"\n   ".intercalate (p.defs.map fun (a, b) => a ++ " = " ++ b)}" else ""}"
    let says := ways.map fun (h, _) => told h
    for (p, v) in paths do
      let knows := told p.hyps
      let p := { p with vars := (p.vars ++ names.map (·.1)).eraseDups }
      let all := ways
      let ways := if v.text == "no way" then [] else ((ways.zip says).filter fun (_, t) => !knows.against t).map fun (hx, _) => (hx.1, Sum.name hx.2.1, hx.2.2)
      if all.isEmpty && v.text ≠ "no way" && v.text ≠ "no match" then return .error s!"path {i} of {paths.length} gives an answer where the source gives none"
      -- what is known on the way may be against itself: then nobody comes there
      if ways.isEmpty && v.text ≠ "no way" && v.text ≠ "no match" then if let .ok _ ← prove i ((known? p) ++ ["False"]) (known? p) "False" p.vars "(intros; omega)" 100000 then i := i + 1; continue
      if ways.isEmpty && v.text ≠ "no way" && v.text ≠ "no match" then return .error s!"path {i} of {paths.length}: no way through the source is like it: {p.hyps} against {all.map (·.1)}"
      let sc := (ways.flatMap fun (h, x, u) => (x.text :: u :: h).flatMap callsIn).eraseDups
      let hyps := (known? p).eraseDups
      let mc := ((v.text :: p.world :: hyps).flatMap callsIn).eraseDups
      -- what has to hold on the way, and for each way through the source the same value
      for (given, g) in p.owed ++ p.need.map (hyps, ·) do
        if claimed.contains (given, g) then continue
        if ← late then return .error s!"not read: longer than {seconds} seconds"
        claimed := claimed.insert (given, g)
        if let .error e ← claim_ shown i paths.length p given g defsOf far seconds then return .error e
      -- the same value, and the world outside left in the same state
      let alike ← match ← alikeOf kept i paths.length p v ways hyps (fun _ => defsOf hyps) far with | .ok l => pure l | .error e => return .error e
      let ways := alike
      for (h, g, x) in ways.flatMap fun (h, x, u) => if v.text == "no match" then [(h, "False", "")] else (h, s!"({x.text} = {v.text})", x.text) :: if u == "w0" && p.world == "w0" then [] else [(h, s!"({u} = {p.world})", "")] do
        if g == s!"({v.text} = {v.text})" || g == s!"({p.world} = {p.world})" then
          -- the same value, written the same way
          if let .error e ← prove i (h ++ [g]) [] g p.vars then return .error s!"path {i} of {paths.length} not proven: {g} :: {e}"
          continue
        if ← late then return .error s!"not read: longer than {seconds} seconds"
        if let .error e ← same_ w i paths.length p v h g x hyps sc mc defsOf opened far then return .error e
      i := i + 1
    if onlyStops then return .ok 0
    -- a way of the source that no way of the code can be on: either the code stops there, or this file lost a way. It is not passed
    let gone := (!second && (w.apart.lookup f.name).isSome) || c.any fun l => match l with
      | .ins "leaq" [l, "%rdi"] => isStopText (w.data.texts.lookup (l.dropRight 6))
      | .ins o [g] => (o == "call" || o == "jmp") && w.stops.contains g | _ => false
    let asks : List (List T) := if f₀.req.isEmpty then [] else
      let cx := { w.cx with plain := [], short := true }
      let ps := (f₀.params.zip f₀.types).map fun (p, t) => (p, valueOf cx t s!"n_{p}")
      match f₀.req.foldlM (init := ([[]] : List (List T))) (fun pre q => do return (← eval cx 0 ps q).flatMap fun (h, x) => pre.map fun w => w ++ h ++ [s!"({codeOf x} ≠ 0)"] : _ → _ → Except String _) with
      | .ok l => l | .error _ => []
    if !gone then if let some h ← notTaken kept i asks ways paths then return .error s!"not read: a way of the source that no way of the code is on: {h}"
    return .ok (max (paths.filter (·.2.text ≠ "no way")).length 1)

/-- The numbers that stand in some code, in it or in the data it names. -/
partial def numbersOf (d : Data) (c : Array Line) : List Nat :=
  (c.toList.flatMap fun l => match l with
    | .ins _ a => a.flatMap fun x => if x.startsWith "$" then word_ (x.drop 1) else if x.endsWith "(%rip)" then inData 4 (x.dropRight 6) else []
    | _ => []).eraseDups
where
  word_ (s : String) : List Nat := match s.toNat? with | some n => if n % 2 = 1 then [n / 2] else [] | none => []
  inData (k : Nat) (l : String) : List Nat := match k with
    | 0 => []
    | k + 1 => ((d.quads.lookup l).getD []).flatMap fun q => if (q.toInt?).isSome then word_ q else if q.startsWith "__k_" then [] else inData k q

/-- What is read of `__env`. -/
partial def envOf : E → List String
  | .field a f => (match a with | .var x => if x == "__env" then [f] else [] | a => envOf a)
  | .num _ | .var _ | .tru _ | .str _ => []
  | .bin _ a b | .let_ _ a b => envOf a ++ envOf b
  | .not a => envOf a
  | .ite a b c => envOf a ++ envOf b ++ envOf c
  | .call _ l | .list l => l.flatMap envOf
  | .rec_ l => l.flatMap fun (_, e) => envOf e
  | .upd e l => envOf e ++ l.flatMap fun (_, e) => envOf e
  | .mtch e l => envOf e ++ l.flatMap fun (_, _, e) => envOf e

/-- The functions that are made in a function: which numbers they may have in the code. Which it is is proven after, of the code of each of them, of the one that makes them,
    and of the way from the number to the code. -/
def places (cs : List (String × Array Line)) (d : Data) (own : String → Option Nat) (f : Fun) : List Nat × Nat := Id.run do
  let (_, l) := (lift own 0 f.params f.body).run []
  if l.isEmpty then return ([], 0)
  let l := l.reverse
  let nums (n : String) : List Nat := match cs.lookup n with | some c => numbersOf d c | none => []
  let mine := (nums f.name ++ nums ("__rsr_" ++ f.name)).eraseDups
  let nameOf_ (n : Nat) (b : Bool) := if b then s!"__lambda_{n}" else s!"__fnval_{n}"
  let given (c : Array Line) : Nat := (["%rdi", "%rsi", "%rdx", "%rcx", "%r8", "%r9"].filter fun r => (c.toList.takeWhile fun x => match x with | .lab l => !l.startsWith ".Lloop" | _ => true).any fun x => match x with | .ins "movq" [s, d] => s == r && d.startsWith "-" && d.endsWith "(%rbp)" | _ => false).length
  let last := l.length - 1
  -- the one taken out last is made in the function itself
  let keys (g : Fun) (c : Array Line) : Bool := (envOf g.body).all fun x => c.toList.any fun l => match l with | .ins "leaq" [s, _] => s == s!"__k_{x}(%rip)" | _ => false
  let can := (mine.filter (· > last)).map (· - last) |>.filter fun b =>
    let have_ := (l.zip (List.range l.length)).map fun ((g, k), i) => (g, cs.lookup (nameOf_ (b + i) k))
    have_.all (fun (g, c) => match c with | some c => given c == min 6 g.params.length && (g.name.startsWith "__fnval_" || keys g c) | none => false) &&
      let all_ := mine ++ have_.flatMap fun (_, c) => match c with | some c => numbersOf d c | none => []
      (List.range l.length).all fun i => all_.contains (b + i)
  -- of a few that may be, the ones whose code calls what the source calls, and nothing else
  let ours (n : String) : Bool := (own n).isSome && n != "str" && !n.startsWith "__"
  let alike := can.filter fun b => (l.zip (List.range l.length)).all fun ((g, k), i) => match cs.lookup (nameOf_ (b + i) k) with
    | some c =>
      let inCode := (c.toList.flatMap fun l => match l with | .ins o [n] => if (o == "call" || o == "jmp") && ours n then [n] else [] | _ => []).eraseDups
      let inBody := (callsOf g.body).eraseDups.filter ours
      inCode.all inBody.contains && inBody.all inCode.contains
    | none => false
  let can := if alike.isEmpty then can else alike
  return (can.toArray.qsort (· < ·) |>.toList, l.length)

/-- The numbers go up through the program: of the ways to choose one for each function, one that gives a number to as many as can be. -/
def inOrder (l : List (String × List Nat × Nat)) : List (String × Nat) := Id.run do
  -- the best way on from each choice, the last function first: how many, the first number, and the choices
  let mut ways : List (Nat × Nat × List (String × Nat)) := []
  for (n, bs, k) in l.reverse do
    let new := bs.map fun b =>
      let on := (ways.filter fun (_, m, _) => m ≥ b + k).foldl (fun (x : Nat × List (String × Nat)) (c, _, r) => if c > x.1 then (c, r) else x) (0, [])
      -- where there is one choice only, it counts for more
      (on.1 + (if bs.length == 1 then 100 else 1), b, (n, b) :: on.2)
    ways := ways ++ new
  return (ways.foldl (fun (x : Nat × List (String × Nat)) (c, _, r) => if c ≥ x.1 then (c, r) else x) (0, [])).2

/-- The functions of the library that are asked for, and the ones that these call. -/
def library (lib : String) (asked only : List String) : Array (String × Except String Fun) := Id.run do
  if lib.isEmpty then return #[]
  let libLs := if lib.isEmpty then [] else tokens lib
  let libAll := if lib.isEmpty then #[] else LumeAsm.funs lib (ls := libLs)
  let libNames := (libAll.map (·.1)).toList
  let mut have_ := asked; let mut todo := asked
  for _ in [0:40] do
    let next := (libAll.toList.flatMap fun (n, r) => if todo.contains n then (match r with | .ok f => (callsOf f.body).filter fun g => libNames.contains g && !have_.contains g | _ => []) else []).eraseDups
    if next.isEmpty then break
    have_ := have_ ++ next; todo := next
  return libAll.filter fun (n, _) => have_.contains n || only.contains n

/-- The program with the functions that are made in others beside them. -/
def putAside (cs : List (String × Array Line)) (data : Data) (read : List Fun) (fs : Array (String × Except String Fun)) : Array (String × Except String Fun) × List (String × List Fun) := Id.run do
  let own (x : String) : Option Nat := if x == "str" then some 1 else (read.find? (·.name == x)).map (·.params.length)
  let mut beside : List (String × List Fun) := []; let mut fs := fs
  let can := fs.toList.filterMap fun (n, r) => match r with
    | .ok f => if (cs.lookup n).isNone then none else match places cs data own f with | (_, 0) => none | (bs, k) => some (n, bs, k)
    | .error _ => none
  -- the library is before the program
  let (lib, mine) := can.partition fun (n, _) => n.startsWith "__lume_"
  let which := inOrder (lib ++ mine)
  if !can.isEmpty then
    let mut out := #[]
    for (n, r) in fs do
      match r, can.find? (·.1 == n) with
      | .ok f, some _ => match which.lookup n with
        | none => out := out.push (n, .error "a function that is made here, and has no place in the code")
        | some b =>
          let (e, l) := (lift own b f.params f.body).run []
          out := out.push (n, .ok { f with body := e }); beside := (n, l.reverse.map (·.1)) :: beside
      | _, _ => out := out.push (n, r)
    fs := out
  return (fs, beside)

/-- The functions that never come back, for they call a value that no function of the program can be. -/
def stopping (cs : List (String × Array Line)) (data : Data) : List String := Id.run do
  let mut stops : List String := []
  for turn in [0:6] do
    let new := cs.filterMap fun (n, c) =>
      if c.size > 3000 || stops.contains n || n.startsWith "__closure_call_" || n.startsWith "__rsr___closure_call_" || !(c.any fun l => match l with
        | .ins "leaq" [l, "%rdi"] => turn == 0 && isStopText (data.texts.lookup (l.dropRight 6))
        | .ins "call" [g] | .ins "jmp" [g] => turn > 0 && stops.contains g | _ => false) then none
      else if neverEnds stops c then some n else none
    if new.isEmpty then break
    stops := new ++ stops
  return stops

set_option maxHeartbeats 4000000 in
/-- The same, and what was refused after the time was over is told so. -/
def judged (shown : IO.Ref (Std.HashMap T (List (List T)))) (w : World) (f : Fun) (c : Array Line) (seconds : Nat) (second := false) (nth : Option Nat := none) : CommandElabM (Except String Nat) := do
  until_.set 0
  let clock : CommandElabM Unit := do until_.set 0; LumeAsm.followUntil.set ((← IO.monoMsNow) + 1000 * seconds)
  clock
  let w := { w with picks := (← IO.getEnv "LUME_PICKS").isSome }
  let mut r ← judge shown w f c seconds second nth
  let has (e t : String) : Bool := (e.splitOn t).length > 1
  if let .error e := r then
    let u ← until_.get
    let slow := has e "longer than" || has e "the time is over" || (u > 0 && (← IO.monoMsNow) > u)
    let quick := (← IO.getEnv "LUME_QUICK").isSome
    if (slow && !quick) || has e "ways through the" || has e "more than 3000" then
      -- too many ways, or too much to show: the small calls that the code did in place are taken for what they are, calls, and every value that is one of a few, by an `if`, is one value
      clock
      match ← judge shown w f c seconds second nth (brief := true) (aside := true) with
      | .ok n => LumeAsm.followUntil.set 0; until_.set 0; return .ok n
      | .error e₁ =>
        -- only the calls; and then more ways are followed
        clock
        let r' ← judge shown w f c seconds second nth (brief := true)
        if let .ok n := r' then LumeAsm.followUntil.set 0; until_.set 0; return .ok n
        if (← IO.getEnv "LUME_BRIEF").isSome then return .error s!"{e} | {match r' with | .error e => e | _ => ""} | {e₁}"
        if !slow && has e "code" then
          clock
          if let .ok n ← judge shown { w with wide := 6 } f c seconds second nth then LumeAsm.followUntil.set 0; until_.set 0; return .ok n
        if slow then LumeAsm.followUntil.set 0; until_.set 0; return .error s!"not read: longer than {seconds} seconds"
        r := .error s!"{e} | {e₁.take 1500}"
  LumeAsm.followUntil.set 0
  let u ← until_.get; let now ← IO.monoMsNow
  until_.set 0
  match r with
  | .error _ => if u > 0 && now > u then return .error s!"not read: longer than {seconds} seconds" else return r
  | _ => return r

/-- Whether a name stands somewhere as a whole, and not only with a field of it. -/
partial def asWhole (p : String) : E → Bool
  | .var x => x == p
  | .field (.var _) _ => false
  | .field a _ | .not a => asWhole p a
  | .num _ | .tru _ | .str _ => false
  | .bin _ a b => asWhole p a || asWhole p b
  | .let_ v a b => asWhole p a || (v != p && asWhole p b)
  | .call f l => f == p || l.any (asWhole p)
  | .ite a b c => asWhole p a || asWhole p b || asWhole p c
  | .list l => l.any (asWhole p)
  | .rec_ l => l.any fun (_, e) => asWhole p e
  | .upd e l => asWhole p e || l.any fun (_, e) => asWhole p e
  | .mtch e l => asWhole p e || l.any fun (_, _, e) => asWhole p e

/-- What a file says to be of the system: `extern "c" fn f(a: t, ..) -> t`; its name here, and how many things it takes. -/
def externs (ls : List String) : List (String × Nat × Ty) := Id.run do
  let a := ls.toArray; let mut out := []
  for i in [0:a.size] do
    if a[i]! != "extern" || a[i + 2]? != some "fn" then continue
    let mut d := 0; let mut n := 0; let mut any_ := false
    for j in [i + 4:min a.size (i + 400)] do
      let t := a[j]!
      if ["(", "[", "{"].contains t then d := d + 1
      else if [")", "]", "}"].contains t then d := d - 1; if d == 0 then break
      else if d == 1 then if t == "," then n := n + 1 else any_ := true
    out := ("__lume_ffi_" ++ a[i + 3]!, (if any_ then n + 1 else 0), unknown) :: out
  return out
/-- The methods of the types of a file, `impl T .. fn m(self, a, b = d)`: `__impl_T_m`, and for each thing it is given what it is when it is not given. -/
def implsIn (ls : List String) : List (String × List String) := Id.run do
  let a := ls.toArray; let mut out := []; let mut of := ""
  for i in [0:a.size] do
    if a[i]! == "impl" then of := if a[i + 2]? == some "for" then a[i + 3]?.getD "" else a[i + 1]?.getD ""
    if a[i]! != "fn" || a[i + 2]? != some "(" || !(a[i + 3]? == some "self" || a[i + 3]? == some "own" && a[i + 4]? == some "self") then continue
    let mut d := 0; let mut ds := [""]
    for j in [i + 2:min a.size (i + 400)] do
      let t := a[j]!
      if ["(", "[", "{"].contains t then d := d + 1
      else if [")", "]", "}"].contains t then d := d - 1; if d == 0 then break
      else if d == 1 then if t == "," then ds := "" :: ds else if t == "=" then ds := (a[j + 1]?.getD "") :: ds.tail
    if of != "" then out := (s!"__impl_{of}_{a[i + 1]!}", ds.reverse) :: out
  return out
/-- A loop over what may be of any kind asks first for its list (`__tr_itx`), and a text with a value in it how that is shown (`__tr_showf`), where the code does. -/
partial def iterated (its shows : Bool) (e : E) : E := match e with
  | .call "__lume_iter" [a] => let a := iterated its shows a; .call "__lume_iter" [if its && !(match a with | .call f _ => f == "__tr_itx" || listGivers.contains f | _ => false) then .call "__tr_itx" [a] else a]
  | .call "__lume_text" [a] => let a := iterated its shows a; .call "__lume_text" [if shows && !(a matches .call "__tr_showf" _) then .call "__tr_showf" [a] else a]
  | .call f l => .call f (l.map (iterated its shows))
  | .bin o a b => .bin o (iterated its shows a) (iterated its shows b)
  | .let_ v a b => .let_ v (iterated its shows a) (iterated its shows b)
  | .not a => .not (iterated its shows a)
  | .field a f => .field (iterated its shows a) f
  | .ite a b c => .ite (iterated its shows a) (iterated its shows b) (iterated its shows c)
  | .list l => .list (l.map (iterated its shows))
  | .rec_ l => .rec_ (l.map fun (f, e) => (f, iterated its shows e))
  | .upd e l => .upd (iterated its shows e) (l.map fun (f, e) => (f, iterated its shows e))
  | .mtch e l => .mtch (iterated its shows e) (l.map fun (p, xs, e) => (p, xs, iterated its shows e))
  | e => e
/-- `x.join(sep)` of what may be other than texts: each thing is shown first, by the function `__tr_show`. For a text that is the text itself, so `lumec` does it only where it does
    not know that they are texts; the code says where. -/
partial def shownFirst (e : E) : E := match e with
  | .call f l => let l := l.map shownFirst; match f, l with
    | "__lume_p_join", [a, s] => (match a with | .call "__lume_p_map" _ => .call f [a, s] | a => .call f [.call "__lume_p_map" [a, .var "str"], s])
    | _, l => .call f l
  | .bin o a b => .bin o (shownFirst a) (shownFirst b)
  | .let_ v a b => .let_ v (shownFirst a) (shownFirst b)
  | .not a => .not (shownFirst a)
  | .field a f => .field (shownFirst a) f
  | .ite a b c => .ite (shownFirst a) (shownFirst b) (shownFirst c)
  | .list l => .list (l.map shownFirst)
  | .rec_ l => .rec_ (l.map fun (f, e) => (f, shownFirst e))
  | .upd e l => .upd (shownFirst e) (l.map fun (f, e) => (f, shownFirst e))
  | .mtch e l => .mtch (shownFirst e) (l.map fun (p, xs, e) => (p, xs, shownFirst e))
  | e => e
/-- `x.concat(y)` where the code calls the function of the library: that takes a list of what is put together. -/
partial def putTogether (e : E) : E := match e with
  | .call f l => let l := l.map putTogether; if (f == "concat" || f == ".concat") && l.length == 2 then .call "__lume_p_concat" [.list l] else .call f l
  | .bin o a b => .bin o (putTogether a) (putTogether b)
  | .let_ v a b => .let_ v (putTogether a) (putTogether b)
  | .not a => .not (putTogether a)
  | .field a f => .field (putTogether a) f
  | .ite a b c => .ite (putTogether a) (putTogether b) (putTogether c)
  | .list l => .list (l.map putTogether)
  | .rec_ l => .rec_ (l.map fun (f, e) => (f, putTogether e))
  | .upd e l => .upd (putTogether e) (l.map fun (f, e) => (f, putTogether e))
  | .mtch e l => .mtch (putTogether e) (l.map fun (p, xs, e) => (p, xs, putTogether e))
  | e => e
/-- Where the program has tasks, `lumec` puts for two calls of the system that wait, `poll` and `epoll_wait`, the function of the library that lets the others go on in the meantime. -/
partial def waiting (e : E) : E := match e with
  | .call "sys_call" [.num 232, a, b, n, t, _] => .call "__lume_p_oepoll" ([a, b, n, t].map waiting)
  | .call "sys_call" [.num 7, a, n, t, _, _] => .call "__lume_p_opoll" ([a, n, t].map waiting)
  | .call f l => .call f (l.map waiting)
  | .bin o a b => .bin o (waiting a) (waiting b)
  | .let_ x a b => .let_ x (waiting a) (waiting b)
  | .ite a b c => .ite (waiting a) (waiting b) (waiting c)
  | .mtch x l => .mtch (waiting x) (l.map fun (a, b, e) => (a, b, waiting e))
  | e => e
/-- A name that is a built-in one and a method of a trait too is the method where the code asks which one it is (`__tr_NAME_aK`). -/
partial def byMethod (ms : List (String × String)) (e : E) : E := match e with
  | .call f l => .call ((ms.lookup f).getD f) (l.map (byMethod ms))
  | .bin o a b => .bin o (byMethod ms a) (byMethod ms b)
  | .let_ v a b => .let_ v (byMethod ms a) (byMethod ms b)
  | .not a => .not (byMethod ms a)
  | .field a f => .field (byMethod ms a) f
  | .ite a b c => .ite (byMethod ms a) (byMethod ms b) (byMethod ms c)
  | .list l => .list (l.map (byMethod ms))
  | .rec_ l => .rec_ (l.map fun (f, e) => (f, byMethod ms e))
  | .upd e l => .upd (byMethod ms e) (l.map fun (f, e) => (f, byMethod ms e))
  | .mtch e l => .mtch (byMethod ms e) (l.map fun (p, xs, e) => (p, xs, byMethod ms e))
  | e => e
/-- Whether every `join` in some code has a `map` just before it. -/
def showsFirst (c : Array Line) : Bool := Id.run do
  let mut n := 0; let mut m := 0; let mut last := false; let mut far := 0
  for l in c do
    match l with
    | .ins "call" ["__lume_p_map"] => last := true; far := 0
    | .ins "call" ["__lume_p_join"] => n := n + 1; if last then m := m + 1
                                       last := false
    | _ => far := far + 1
  return n > 0 && n == m
/-- The calls in some code that give a value back. -/
def dropsOf (c : Array Line) : List String := (c.toList.filterMap fun l => match l with | .ins "call" [g] => if g.startsWith "__lume_p_drop_" then some g else none | _ => none).eraseDups
/-- What is given for good (`own`) is given back at the end, where its type says how. Which of them still have to be is what `lumec` says, and it is asked for in the
    code; but one that is only looked into stays here, and has to be given back here. -/
def givenBack (cs : List (String × Array Line)) (ls : List String) (fs : Array (String × Except String Fun)) : Array (String × Except String Fun) :=
  let ends_ : List String := (ls.zip (ls.drop 1 |>.zip (ls.drop 2 |>.zip (ls.drop 3)))).filterMap fun (a, b, c, d) => if a == "impl" && b == "Drop" && c == "for" then some d else none
  let name (t : Ty) : String := match t with | .mk t _ => t
  let back (f : Fun) (c : Array Line) : Fun :=
    let own : List (String × String) := ((f.params.zip f.types).filter fun (p, _) => f.own.contains p).map fun (p, t) => (p, name t)
    let l : List (String × String) := (dropsOf c).filterMap fun g => (own.find? fun (_, t) => "__lume_p_drop_" ++ t == g).map fun (p, _) => (p, g)
    let l := l ++ own.filterMap fun (p, t) => if !l.any (·.1 == p) && ends_.contains t && !asWhole p f.body then some (p, "__lume_p_drop_" ++ t) else none
    if l.isEmpty then f else { f with body := .let_ "given_" f.body (l.foldr (fun (p, g) b => .let_ "_" (.call g [.var p]) b) (.var "given_")) }
  let whole_ (f : Fun) (c : Array Line) : Fun :=
    let asks (n : String) : Bool := c.any fun l => match l with | .ins "call" [g] => g == n | _ => false
    let f := if asks "__tr_itx" || asks "__tr_showf" then { f with body := iterated (asks "__tr_itx") (asks "__tr_showf") f.body } else f
    if f.own.isEmpty then f else back f c
  fs.map fun (n, r) => (n, match r, cs.lookup n with | .ok f, some c => .ok (whole_ f c) | _, _ => r)

/-- The methods of types that are called: how many things each is given, and the names with what is not said (`LumeAsm.tier`). -/
def typesOwn (cs : List (String × Array Line)) (ls : List String) : List (String × Nat × Ty) × List String :=
  let called : List String := (cs.flatMap fun (_, c) => c.toList.filterMap fun l => match l with
    | .ins o [g] => if (o == "call" || o == "jmp") && (base g).startsWith "__impl_" then some (base g) else none | _ => none).eraseDups
  let impls := if called.isEmpty then [] else (implsIn ls).filter fun (g, _) => called.contains g
  (impls.map fun (g, ds) => (g, ds.length, unknown), called ++ impls.map fun (g, ds) => "=" ++ g ++ "/" ++ "/".intercalate ds)
/-- What `lumec` writes in one of two ways, as the code of the function has it. -/
def asCoded (cs : List (String × Array Line)) (n : String) (f : Fun) : Fun :=
  let theirs : Array Line := cs.foldl (init := #[]) fun a (m, c) => if m == n || m.startsWith s!"__fn_{n}_" || m.startsWith s!"__for_{n}_" then a ++ c else a
  let calls_ (g : String) : Bool := theirs.any fun l => match l with | .ins o [h] => (o == "call" || o == "jmp") && h == g | _ => false
  let ms := [("__lume_signal_set", "set", "__tr_set_a2"), ("__lume_p_map", "map", "__tr_map_a2"), ("__lume_p_filter", "filter", "__tr_filter_a2")].filterMap fun (b, n, t) => if calls_ t && (!calls_ b || (b == "__lume_p_map" && showsFirst theirs)) then some (b, n) else none
  let f := if calls_ "__lume_p_oepoll" || calls_ "__lume_p_opoll" then { f with body := waiting f.body } else f
  let f := if ms.isEmpty then f else { f with body := byMethod ms f.body }
  let f := if showsFirst theirs then { f with body := shownFirst f.body } else f
  if calls_ "__lume_p_concat" && !calls_ "concat" then { f with body := putTogether f.body } else f
/-- The same for the loops of a function. -/
def askedIn (cs : List (String × Array Line)) : String × List Fun → String × List Fun := fun (n, l) => (n, l.map fun g => match cs.lookup g.name with
  | some c => let asks (n : String) : Bool := c.any fun l => match l with | .ins "call" [g] => g == n | _ => false
              { g with body := iterated (asks "__tr_itx") (asks "__tr_showf") g.body }
  | none => g)
/-- What is made in a loop stands beside the function that the loop was taken out of. -/
def ofLoops (cs : List (String × Array Line)) (data : Data) (read : List Fun) (inner : List (String × List Fun)) : List (String × List Fun) :=
  let (fs, beside) := putAside cs data read (inner.reverse.flatMap fun (n, l) =>
    let at_ (g : Fun) : Nat := ((((g.name.splitOn s!"_{n}_").getD 1 "").splitOn "_").headD "").toNat?.getD 0
    (l.toArray.qsort (at_ · < at_ ·)).toList.map fun g => (g.name, Except.ok g)).toArray
  inner.map fun (n, l) => (n, l.flatMap fun g => match fs.find? (·.1 == g.name), beside.lookup g.name with | some (_, .ok g), some m => m ++ [g] | _, _ => [g])

/-- Which of its `n` things a loop is given a second time, in the form for reading: seen in its code, by what the calls for that form are given. -/
def givenTwice (c : Array Line) (n : Nat) : Option Nat :=
  let regs : List String := ["%rdi", "%rsi", "%rdx", "%rcx", "%r8", "%r9"]
  let start : List Line := c.toList.takeWhile fun x => match x with | .lab x => !x.startsWith ".Lloop" | _ => true
  let slots : List (String × Nat) := start.filterMap fun x => match x with
    | .ins "movq" [s, d] => (regs.findIdx? (· == s)).bind fun k => if d.startsWith "-" then some (d, k) else none
    | _ => none
  if n < 2 || (slots.map (·.2)).eraseDups.length != n + 1 then none else
  let line (k : Nat) : Option Line := c[k]?
  let copies : List (String × String) := (List.range c.size).filterMap fun k => match (line k, line (k + 1)) with
    | (some (.ins "movq" [s, "%rax"]), some (.ins "movq" ["%rax", d])) => if s.startsWith "-" && d.startsWith "-" then some (d, s) else none
    | _ => none
  let at_ : Option Nat := (List.range c.size).findSome? fun k => match line k with
    | some (.ins "call" [h]) => if !(["#tlen", "__lume_p_tlen", "__lume_p_aget"].contains h) then none else
      (List.range (min k 9)).findSome? fun b => match line (k - 1 - b) with
        | some (.ins "movq" [s, "%rdi"]) => (slots.lookup s).orElse fun _ => (copies.lookup s).bind slots.lookup
        | _ => none
    | _ => none
  some ((at_.getD n) - 1)

/-- What a loop takes from the function around it, and nothing there gives another value to, has the type that is written there. -/
def typedLike (f g : Fun) : Fun :=
  let other := bound f.body
  let old := if g.types.length == g.params.length then g.types else g.params.map fun _ => unknown
  { g with types := (g.params.zip old).map fun (x, t) => if other.contains x then t else ((f.params.zip f.types).lookup x).getD t }

/-- The same world, where a value with no type written is read as a number. How an order is asked for in the code (`turned`) is the same in both. -/
def asNumbers (w : World) (plain_ : List Fun) (effects : List (String × Nat × Ty)) (fns : List Fun) : World :=
  { w with cx := { turned := w.cx.turned, results := w.cx.results, types := w.cx.types, fns := plain_, plain := [], effects, made := w.cx.made }, fns }

set_option maxHeartbeats 4000000 in
elab "#lume_data" : command => do
  let some s ← liftIO (IO.getEnv "LUME_SRC") | logInfo "LUME_SRC and LUME_ASM name the source and the code"; return
  let some a ← liftIO (IO.getEnv "LUME_ASM") | logInfo "LUME_SRC and LUME_ASM name the source and the code"; return
  let only := ((← liftIO (IO.getEnv "LUME_ONLY")).getD "").splitOn "," |>.filter (· ≠ "")
  let seconds := ((← liftIO (IO.getEnv "LUME_SECONDS")).bind String.toNat?).getD 120
  let show_ ← liftIO (IO.getEnv "LUME_SHOW")
  let full := (← liftIO (IO.getEnv "LUME_FULL")).isSome
  let src ← liftIO (IO.FS.readFile s)
  -- a byte that is no part of a character is written by its number, as the assembler reads it
  let raw ← liftIO (IO.FS.readBinFile a)
  let asm := if String.validateUTF8 raw then String.fromUTF8! raw else raw.foldl (fun (s : String) b =>
    if b < 128 then s.push (Char.ofNat b.toNat) else let n := b.toNat; s ++ s!"\\{n / 64}{n / 8 % 8}{n % 8}") ""
  let cs := code asm
  -- the functions of the library that `lumec` puts into a program, with their source in a file of its own: the ones that this program has
  let asked := (cs.flatMap fun (_, c) => c.toList.filterMap fun l => match l with
    | .ins o [g] => if (o == "call" || o == "jmp") && (base g).startsWith "__lume_" then some (base g) else none | _ => none).eraseDups
  -- and the ones so small that `lumec` puts them in the place of every call
  let asked := asked ++ ["max", "min"].filterMap fun x =>
    let g := s!"__lume_p_{x}"
    if asked.contains g || (src.splitOn s!"{x}(").length < 2 || (cs.any fun (m, _) => m == x || m.startsWith s!"__tr_{x}_a") then none else some g
  let lib ← match ← liftIO (IO.getEnv "LUME_LIB") with | some p => liftIO (IO.FS.readFile p) | none => pure ""
  let libFs := library lib asked only
  let ls := tokens src
  let (impls, methods_) := typesOwn cs ls
  let fs := LumeAsm.funs src (ls := ls) (known := asked ++ methods_)
  let fs := fs ++ libFs.filter fun (n, _) => !fs.any (·.1 == n)
  -- the loops stand beside the function that they are taken out of
  let mut inner : List (String × List Fun) := []; let mut fs₁ := #[]
  for (n, r) in fs do
    match r with
    | .ok f =>
      let f := asCoded cs n f
      let called (k : Nat) : String := match cs.find? fun (m, _) => m.startsWith s!"__fn_{n}_{k}__" || m == s!"__for_{n}_{k}" with | some (m, _) => m | none => s!"__for_{n}_{k}"
      let (b, (_, l)) := (outOf called f.params f.body).run (1, [])
      -- a list or a text that a loop goes over is given to it a second time, in the form for reading (`tnode`), as the last thing: so it is read here too
      let twice := l.filterMap fun (g : Fun) => (cs.lookup g.name).bind fun c => (givenTwice c g.params.length).map (g.name, ·)
      let l := if twice.isEmpty then l else l.map (typedLike f)
      let (b, l) := if twice.isEmpty then (b, l) else (lastTwice twice b, l.map fun (g : Fun) => { g with
        body := lastTwice twice g.body
        params := match twice.lookup g.name with | some k => again k g.params | none => g.params
        types := match twice.lookup g.name with | some k => if g.types.length == g.params.length then again k g.types else g.types | none => g.types })
      if l.isEmpty then fs₁ := fs₁.push (n, .ok f) else
        fs₁ := fs₁.push (n, .ok { f with body := b }); inner := (n, l) :: inner
    | _ => fs₁ := fs₁.push (n, r)
  let fs := givenBack cs ls fs₁
  inner := inner.map (askedIn cs)
  let drops := (cs.flatMap fun (_, c) => dropsOf c).eraseDups.map (fun g => (g, 1, unknown)) ++ [("__tr_itx", 1, unknown), ("__tr_showf", 1, unknown)] ++ externs ls ++ impls
  -- a method whose function is found by the type that the value has when the program runs: `__tr_NAME_aK`
  let found := (cs.flatMap fun (_, c) => c.toList.filterMap fun l => match l with
    | .ins "call" [g] | .ins "jmp" [g] => if g.startsWith "__lume_sh_" then ([("__lume_sh_load", 2, intT), ("__lume_sh_store", 3, intT), ("__lume_sh_add", 3, intT), ("__lume_sh_swap", 3, intT), ("__lume_sh_cas", 4, intT), ("__lume_sh_read", 4, unknown), ("__lume_sh_write", 3, unknown), ("__lume_sh_len", 1, intT), ("__lume_sh_open", 1, unknown), ("__lume_sh_new", 2, unknown)].find? (·.1 == g)) else if g.startsWith "__tr_" then (match (g.drop 5).splitOn "_a" with | [n, k] => k.toNat?.map fun k => (n, k, unknown) | _ => none) else none | _ => none).eraseDups
  let drops := drops ++ found.filter fun (n, _) => !fs.any (·.1 == n) && !(builtins.any (·.1 == n)) && !(drops.any (·.1 == n))
  let types := decls src ls
  let data := dataOf asm fun l => l.startsWith ".Ls_" || l.startsWith "__r_" || l.startsWith "__cr_" || l.startsWith "__cl_"
  let read := fs.toList.filterMap fun (_, r) => match r with | .ok f => some f | .error _ => none
  let (fs, beside) := putAside cs data read fs
  let beside := beside.map (askedIn cs)
  inner := ofLoops cs data read inner
  let beside := inner.map (fun (n, l) => (n, (beside.lookup n).getD [] ++ l)) ++ beside.filter fun (n, _) => (inner.lookup n).isNone
  let read := (fs.toList.filterMap fun (_, r) => match r with | .ok f => some f | .error _ => none) ++ beside.flatMap (·.2)
  let types := types ++ loose types read fun n => (asm.splitOn s!"__c_{n}_0(").length > 1
  let read₀ := read
  let every := (← liftIO (IO.getEnv "LUME_NUMBERS")).isNone
  let made := constants src ls
  -- where the code asks for a place beyond them, the constants that are texts have a place too
  let far := cs.any fun (_, c) => (List.range c.size).any fun k => match c[k]?, c[k + 1]? with
    | some (.ins "movq" [n, "%rdi"]), some (.ins _ ["__lume_global_get"]) => (match lit? n with | some n => (n - 1) / 2 ≥ made.length | none => false) | _, _ => false
  let made := if far then constants src ls true else made
  let read := inferred { types, fns := read₀, plain := [], every } read₀
  let fns := pure_ types read
  -- those made in a function that are of the state too
  let made_ (r fs : List Fun) := (r.filter fun f => (f.name.startsWith "__lambda_" || f.name.startsWith "__fn_" || f.name.startsWith "__for_" || f.name.startsWith "__fnval_" || libFs.any (·.1 == f.name)) && !fs.any (·.name == f.name)).map fun f => (f.name, f.params.length, f.ret)
  let none_ := (List.range 6).filter fun k => match cs.lookup s!"__closure_call_{k}" with
    | none => true
    | some c => !c.any fun l => match l with | .ins _ [g] => g.startsWith "__lambda_" || g.startsWith "__fnval_" | _ => false
  let stops := stopping cs data
  let wipes := cs.any fun (_, c) => c.any fun l => match l with | .ins _ ["__lume_wipe_val"] => true | _ => false
  let fresh := if wipes then freshOnes read else []
  let clean := if wipes then cleanOf read else []
  let kept := if wipes then keptOf read else []
  let w : World := { fresh, clean, kept, none_, stops, cx := { turned := cs.any fun (n, c) => n == "cmpvg" || c.any fun l => match l with | .ins _ [g] => g == "cmpvg" | _ => false, results := resultsOf read ++ optionsOf read, types, fns, plain := [], effects := made_ read fns ++ effectsOf types src read fns ls ++ drops, every, made }, fns := read,
                     apart := apartOf cs read data (writtenFields ls)
                     data }
  -- the same world, where a value with no type written is read as a number in a sum and in a comparison of size: for what is not proven of every value
  let readN := inferred { types, fns := read₀, plain := [] } read₀
  let fnsN := pure_ types readN
  let wN : World := asNumbers w fnsN (made_ readN fnsN ++ effectsOf types src readN fnsN ls ++ drops) readN
  -- the claims shown so far, each with what it was shown from; each one speaks of all numbers and all functions, so it is of use for every function judged here
  let shown ← liftIO (IO.mkRef ({} : Std.HashMap T (List (List T))))
  let mut numbers := 0
  let mut ok := 0; let mut paths := 0; let mut left := #[]; let mut bad := #[]
  for (n, r) in fs do
    if !only.isEmpty && !only.contains n then continue
    match r with
    | .error e =>
      left := left.push s!"{n}: {e}"
      if let some h := show_ then liftIO <| (IO.FS.withFile h .append fun o => o.putStrLn s!"{n}: LEFT OUT {(e.replace "\n" " ").take 200}")
    | .ok f =>
      let f := (read.find? (·.name == n)).getD f
      match cs.lookup n with
      | none =>
        left := left.push s!"{n}: it has no code of its own"
        if let some h := show_ then liftIO <| (IO.FS.withFile h .append fun o => o.putStrLn s!"{n}: LEFT OUT it has no code of its own")
      | some c =>
        let t0 ← IO.monoMsNow
        let one (w : World) (n : String) (f : Fun) (c : Array Line) : CommandElabM (Except String Nat) := do
          let f := (w.fns.find? (·.name == n)).getD f
          let mut j ← judged shown w f c seconds
          -- a loop that gives a parameter a word of which less is known: proven for a parameter of every kind, which says more
          if let .error e := j then if (e.splitOn "a loop with another kind of word").length > 1 && (w.apart.lookup n).isNone then
            for k in List.range f.params.length do
              if let .error _ := j then if known (f.types.getD k unknown) then
                if let .ok m ← judged shown w { f with types := f.types.set k unknown } c seconds then j := .ok m
          let (.ok k, some d) := (j, if (w.apart.lookup n).isSome then cs.lookup ("__rsr_" ++ n) else none) | return j
          match ← judged shown w f d seconds (second := true) with
            | .ok m => return .ok (k + m)
            | .error e => return if e.startsWith "not read: " then .error s!"not read: the second version: {e.drop 10}" else .error s!"the second version: {e}"
        -- the function, those that are made in it, and that a call through their number comes to them
        let both (w : World) : CommandElabM (Except String Nat) := do
          let said (g e : String) : String := if e.startsWith "not read: " then s!"not read: {g}, made in it: {e.drop 10}" else s!"{g}, made in it: {e}"
          let j ← one w n f c
          let .ok k := j | return j
          let mut k := k
          for g in (beside.lookup n).getD [] do
            let some c := cs.lookup g.name | return .error s!"not read: {g.name} has no code"
            match ← one w g.name g c with
            | .ok m => k := k + m
            | .error e => return .error (said g.name e)
            if g.name.startsWith "__fn_" || g.name.startsWith "__for_" then continue
            let some at_ := ((g.name.splitOn "_").getLast?.bind String.toNat?) | return .error "not read: a number"
            let as := (List.range (g.params.length - 1)).map (s!"__a{·}")
            let call := s!"__closure_call_{as.length}"
            let way : Fun := { name := call, params := "__cl" :: as, types := g.types, ret := g.ret, body := .call g.name (.field (.var "__cl") "__env" :: as.map .var) }
            let some c := cs.lookup call | continue
            match ← judged shown { w with stops := w.stops.filter (· ≠ g.name) } way c seconds (nth := some at_) with
            | .ok m => k := k + m
            | .error e => return .error (said s!"the way to {g.name}" e)
            if (w.apart.lookup call).isSome then if let some c := cs.lookup ("__rsr_" ++ call) then
              match ← judged shown { w with stops := w.stops.filter (· ≠ g.name) } way c seconds (second := true) (nth := some at_) with
              | .ok m => k := k + m
              | .error e => return .error (said s!"the way to {g.name}, given in parts" e)
          return .ok k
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
