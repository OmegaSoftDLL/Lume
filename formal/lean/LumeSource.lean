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
-/
import LumeCert
import LumeAsm
open Lean Elab Command LumeAsm

namespace LumeSource

/-- In a text of LumeAsm, the division of LumeCert, whose facts the prover knows. -/
def words (t : T) : T := (t.replace "(tdiv " "(LumeCert.vdiv ")

def prove (vars : List String) (fs : List (String × Nat)) (stmt : T) : CommandElabM (Except String Unit) := do
  let fb := " ".intercalate (fs.map fun (f, n) => s!"(F_{f} : {String.join (List.replicate n "Int → ")}Int)")
  let q := if vars.isEmpty then "" else s!"∀ {" ".intercalate (vars.map fun v => s!"({v} : Int)")}, "
  let text := s!"set_option maxHeartbeats 400000 in\ntheorem claim {fb} : {q}{words stmt} := by first | (intros; omega) | lume_auto"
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

/-- What is known of the calls left in some texts: where the `requires` of the function hold, so do its `ensures`. -/
def callFacts (fs : List Fun) (o : List Fun × Nat) (calls : List (T × List T)) : Except String (List T) := do
  let mut out := []
  for (n, xs) in calls.eraseDups do
    let some f := fs.find? (fun f => s!"F_{f.name}" == n) | throw s!"the call {n}"
    let env := f.params.zip (xs.map Sum.name)
    let r := Sum.name s!"({n} {" ".intercalate xs})"
    for e in f.ens do
      -- `requires` false, or `ensures` true, on the ways where they have a value
      let mut ways : List (List T) := [[]]
      for q in f.req do
        ways := (← value env o q).flatMap fun (h, x) => ways.map fun w => w ++ h ++ [s!"({x.text} ≠ 0)"]
      for w in ways do
        for (h, x) in ← value (("result", r) :: env) o e do
          let neg (h : T) := s!"(¬ {h})"
          out := out ++ [s!"({" ∨ ".intercalate ((w ++ h).map neg ++ [s!"({x.text} ≠ 0)"])})"]
  return out

inductive Verdict where | proven (n : Nat) | empty | bad (e : String) | left (e : String)

def judge (fs : List Fun) (f : Fun) : CommandElabM Verdict := do
  let ps := f.params.map fun p => (p, Sum.name s!"n_{p}")
  let vars := f.params.map (s!"n_{·}")
  let arity := fs.map fun f => (f.name, f.params.length)
  -- a function that does not call itself takes the place of its call
  let plain := fs.filter fun g => !g.law && g.name ≠ f.name && !(callsOf g.body).contains g.name
  let o := (plain, 3)
  let claims : Except String (List (List T × T) × List (List T)) := do
    let mut pre : List (List T) := [[]]
    for q in f.req do
      pre := (← value ps o q).flatMap fun (h, x) => pre.map fun w => w ++ h ++ [s!"({x.text} ≠ 0)"]
    let goals := if f.law then [f.body] else f.ens
    let mut out := []
    let ends ← if f.law then pure [([], Sum.ofInt 0)] else value ps o f.body
    for w in pre do
      for (h, r) in ends do
        for e in goals do
          for (g, x) in ← value (("result", r) :: ps) o e do
            out := out ++ [(w ++ h ++ g, s!"({x.text} ≠ 0)")]
    if out.length > 200 then throw "more than 200 claims"
    return (out, pre)
  match claims with
  | .error e => return .left e
  | .ok (l, pre) =>
    for (h, g) in l do
      -- the facts of the calls, and of the calls that are in these facts
      let mut calls := (g :: h).flatMap callsIn
      let mut facts := []
      for _ in [0:2] do
        match callFacts fs o calls with
        | .error e => return .left e
        | .ok l => facts := l; calls := (calls ++ l.flatMap callsIn).eraseDups
      let used := arity.filter fun (n, _) => calls.any (·.1 == s!"F_{n}")
      -- one statement with no arrow, so that the prover sees all of it at once
      let body (g : T) := s!"({" ∨ ".intercalate ((facts ++ h).map (fun h => s!"(¬ {h})") ++ [g])})"
      if let .error e ← prove vars used (body g) then return .bad e
    -- `requires` that no number meets
    if !f.req.isEmpty then
      let mut none_ := true
      for w in pre do
        if w.any (fun t => !(callsIn t).isEmpty) then none_ := false
        else if let .error _ ← prove vars [] (s!"({" ∨ ".intercalate (w.map (fun h => s!"(¬ {h})") ++ ["False"])})") then none_ := false
      if none_ then return .empty
    return .proven l.length
where
  callsOf : E → List String
    | .num _ | .var _ | .tru _ => []
    | .bin _ a b | .let_ _ a b => callsOf a ++ callsOf b
    | .not a => callsOf a
    | .ite a b c => callsOf a ++ callsOf b ++ callsOf c
    | .call f l => f :: l.attach.flatMap fun ⟨x, _⟩ => callsOf x

elab "#lume_source" : command => do
  let some s ← liftIO (IO.getEnv "LUME_SRC") | logInfo "LUME_SRC names the source"; return
  let only := ((← liftIO (IO.getEnv "LUME_ONLY")).getD "").splitOn "," |>.filter (· ≠ "")
  let all := funs (← liftIO (IO.FS.readFile s)) true
  let fs := all.toList.filterMap fun (_, r) => match r with | .ok f => some f | .error _ => none
  let mut ok := 0; let mut n := 0; let mut plain := 0; let mut bad := 0; let mut empty := 0; let mut left := 0
  for (name, r) in all do
    if !only.isEmpty && !only.contains name then continue
    match r with
    | .error e => left := left + 1; logInfo m!"left out {name}: {e}"
    | .ok f =>
      if !f.law && f.ens.isEmpty then plain := plain + 1; continue
      match ← judge fs f with
      | .proven k => ok := ok + 1; n := n + k; logInfo m!"proven {name}, {k} claims"
      | .empty => empty := empty + 1; logError m!"EMPTY {name}: its requires can never hold"
      | .bad e => bad := bad + 1; logError m!"NOT PROVEN {name}: {e}"
      | .left e => left := left + 1; logInfo m!"left out {name}: {e}"
  logInfo m!"{s}: {ok} contracts and laws proven from the source on {n} claims, {bad} not proven, {empty} empty, {left} left out, {plain} functions say nothing"

end LumeSource

open LumeSource in
#lume_source
