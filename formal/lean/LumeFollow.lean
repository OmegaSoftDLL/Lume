/-
  formal/lean/LumeFollow.lean: the first half of LumeData.lean (what is said there holds here): every way through the machine code, step by step, and what is
  known on it. LumeData.lean proves of each way that what it gives is what the source says.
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
  /-- numbers of things that no function of the program that is a value is given: a call of a value with so many stops -/
  none_ : List Nat := []
  /-- functions that never come back, for they always make such a call, or call one that does -/
  stops : List String := []
  /-- functions whose answer nobody else has and that has no part of what they are given: `freshOnes` -/
  fresh : List String := []
  /-- of a function, which of the things it is given have no part in its answer and are kept nowhere: `cleanOf` -/
  clean : List (String × List Nat) := []
  /-- and which of them may be kept elsewhere by it: `keptOf` -/
  kept : List (String × List Nat) := []
  /-- calls that the code did in place, by a function that is read and has a few ways: the call as it is written, what is known of it, and what it may give. Where the ways of
  the code come together again their value is the call, and that it is is a claim on each of them. -/
  brief : List (T × List T × List (List T × T)) := []
  /-- the same by what is given: the names that may stand for a value, each with what has to hold -/
  briefOf : Std.HashMap T (List (T × List T)) := {}
  /-- how many times as many ways as at first are followed -/
  wide : Nat := 1
  /-- for who looks for a mistake in this file: only the names of the ways are told -/
  picks : Bool := false

/-- A 0 is written in two ways. -/
def one0 (h : T) : T := if h.endsWith " ((0 : Int)))" then h.dropRight 13 ++ " 0)" else h
def byGiven (l : List (T × List T × List (List T × T))) : Std.HashMap T (List (T × List T)) :=
  l.foldl (fun m (c, _, vs) => ((([], c) :: vs).foldl (fun m (h, v) => m.insert v ((c, h.map one0) :: (m.getD v [])))) m) {}

/-! ## Values that nobody else has
  `lumec` makes the bytes of a secret zero at the end of the function that made it. That is right only when nobody else has the value, so it is asked here again, of the source. -/
/-- Built-in functions that always make what they give. The three of `gives` give back a buffer they were given. -/
def gives : List String := ["crypto_sha256_blocks", "crypto_chacha20_xor", "crypto_mont_mul"]
def makes (f : String) : Bool := ["buf_new", "buf_from_str", "buf_to_str", "buf_slice"].contains f || (f.startsWith "crypto_" && !gives.contains f)
/-- Built-in functions that keep nothing of what they are given and whose answer has no part of it. -/
def looksOnly (f : String) : Bool := makes f || ["count", "ord", "ord_at", "at", "chr", "toint", "buf_len"].contains f || f.startsWith "bit_" || f.startsWith "buf_get"
/-- What an expression does with the values of `vs`: 0 nothing of them is in its answer, 1 its answer may be one, 2 it may be kept elsewhere, or that is not known. -/
partial def does (fs : List Fun) (st : List (String × Nat)) (vs : List String) (e : E) : Nat := match e with
  | .num _ | .tru _ | .str _ => 0
  | .var x => if vs.contains x then 1 else 0
  | .not a => if does fs st vs a = 2 then 2 else 0
  | .bin o a b => let k := max (does fs st vs a) (does fs st vs b); if k = 1 && !["+", "and", "or"].contains o then 0 else k
  | .ite c a b => if does fs st vs c = 2 then 2 else max (does fs st vs a) (does fs st vs b)
  | .let_ v a b => let k := does fs st vs a; if k = 2 then 2 else does fs st (if k = 1 then v :: vs else vs.filter (· ≠ v)) b
  | .field a _ => does fs st vs a
  | .rec_ l => l.foldl (fun k (_, e) => max k (does fs st vs e)) 0
  | .list l => l.foldl (fun k e => max k (does fs st vs e)) 0
  | .mtch a arms =>
    let k := does fs st vs a
    if k = 2 then 2 else arms.foldl (fun n (p, xs, b) => let own := p :: xs.flatMap patVars; max n (does fs st (if k = 1 then own ++ vs else vs.filter (!own.contains ·)) b)) 0
  | .upd _ _ => 2
  | .call f l =>
    let ks := l.map (does fs st vs)
    let k := ks.foldl max 0
    if vs.contains f then 2 else if k ≠ 1 then k else
    if looksOnly f then 0 else if gives.contains f || f == "buf_copy" || f == "buf_wipe" || f == "slice" || f == "str" || f.startsWith "buf_set" then 1 else
    match fs.find? (·.name == f) with
    | some g =>
      if g.params.length ≠ l.length then 2 else
      let ps := (g.params.zip ks).filterMap fun (p, k) => if k = 1 then some p else none
      let key := " ".intercalate (f :: ps)
      match st.lookup key with
      | some k => k
      -- a function that calls itself: that call is first taken to give nothing of it, and when that does not come out, to give it
      | none => if st.length ≥ 24 then 2 else
        let k := does fs ((key, 0) :: st) ps g.body
        if k ≠ 1 then k else if does fs ((key, 1) :: st) ps g.body = 1 then 1 else 2
    | none => 2
/-- Whether what an expression gives was made in it and nobody else has it. `seen`: the functions being looked at; a call of one is taken for new, as every run ends on a way
without that call. -/
partial def isNew (fs : List Fun) (seen : List String) (e : E) : Bool := match e with
  | .str "\"\"" => true
  | .call f _ => makes f || seen.contains f || (seen.length < 6 && match fs.find? (·.name == f) with | some g => isNew fs (f :: seen) g.body | none => false)
  | .ite _ a b => isNew fs seen a && isNew fs seen b
  | .mtch _ arms => !arms.isEmpty && arms.all fun (_, _, b) => isNew fs seen b
  | .let_ v a b => isNew fs seen b || (isNew fs seen a && ends_ [v] b)
  | _ => false
where
  /-- `let b = new in let z = fill(b) in b`; the other names of it are looked after too -/
  ends_ (vs : List String) : E → Bool
    | .var x => vs.contains x
    | .let_ y a r => let k := does fs [] vs a; k ≠ 2 && ends_ (if k = 1 then y :: vs else vs.filter (· ≠ y)) r
    | .ite c a b => does fs [] vs c ≠ 2 && (ends_ vs a || isNew fs seen a) && (ends_ vs b || isNew fs seen b)
    | .call f l => (gives.contains f || f == "buf_copy" || f.startsWith "buf_set") && (match l with | a :: r => ends_ vs a && r.all fun e => does fs [] vs e = 0 | [] => false)
    | _ => false
def cleanOf (fs : List Fun) : List (String × List Nat) := fs.map fun f => (f.name, (List.range f.params.length).filter fun k => does fs [] [f.params.getD k "?"] f.body = 0)
def keptOf (fs : List Fun) : List (String × List Nat) := fs.map fun f => (f.name, (List.range f.params.length).filter fun k => does fs [] [f.params.getD k "?"] f.body = 2)
def freshOnes (fs : List Fun) : List String := (fs.filter fun f => isNew fs [f.name] f.body).map (·.name)

/-- What a comparison gives of two words that are not the same, and of which nothing else is known. -/
def differs : Sum × Sum := (.ofInt 7777777, .ofInt 0)

def halts : List String := ["__rt_shc", "ctfail", "__rt_no_match", "__rt_not_bool", "__rt_need_int", "__gcv_fail", "#fault"]

/-- Whether no way through some code comes to its end: each one stops in the runtime, or in one of these functions, or goes round for ever. -/
def neverEnds (stops : List String) (c : Array Line) : Bool := Id.run do
  let mut todo := [0]; let mut done_ : List Nat := []
  while !todo.isEmpty do
    let i :: rest := todo | break
    todo := rest
    if done_.contains i then continue
    done_ := i :: done_
    match c[i]? with
    | none => return false
    | some (.lab _) => todo := (i + 1) :: todo
    | some (.ins op a) =>
      let l := a.headD ""
      if op == "ret" then return false
      if op == "call" && (halts.contains l || stops.contains l) then continue
      if op.startsWith "j" then
        if !(halts.contains l || stops.contains l) then
          let some j := c.findIdx? (fun x => match x with | .lab m => m == l | _ => false) | return false
          todo := j :: todo
        if op == "jmp" then continue
      todo := (i + 1) :: todo
  return true

def con? (l : String) : Option (String × Nat) :=
  if l.startsWith "__c_" then
    let p := (l.drop 4).splitOn "_"
    match p.getLast? >>= String.toNat? with
    | some n => some ("_".intercalate p.dropLast, n)
    | none => none
  else none

/-- `__rsr_f` is `f`. -/
def base (f : String) : String := if f.startsWith "__rsr_" then f.drop 6 else f

/-- `@list3`: a list of just three things, given as these. -/
def listed? (l : String) : Option Nat := if l.startsWith "@list" then (l.drop 5).toNat? else none
/-- What is left of a list after its first `k` things. -/
def restOf (k : Nat) (x : T) : T := (List.range k).foldl (fun x _ => s!"(F_part_Cons_1 {x})") x
/-- The names of the parts of an object, in the order they lie in. -/
def partsOf (w : World) (l : String) : Option (List String) := if let some n := listed? l then some ((List.range n).map toString) else match con? l with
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
    let v := if (listed? l).isSome then part.foldr (fun a r => s!"(F_con_Cons {a} {r})") "(F_con_Nil 0)" else match con? l with
      | some (c, _) => s!"(F_con_{c} {" ".intercalate part})"
      | none => let l := ((fs.zip part).toArray.qsort (fun a b => a.1 < b.1)).toList; s!"(F_mk_{"_".intercalate (l.map (·.1))} {" ".intercalate (l.map (·.2))})"
    out := out ++ [v]
  return out ++ rest

/-- The calls in an expression, each with how long the lists are that are written out in it (0 for what is no such list). -/
partial def givenIn : E → List (String × List Nat)
  | .num _ | .var _ | .tru _ | .str _ => []
  | .bin _ a b | .let_ _ a b => givenIn a ++ givenIn b
  | .not a | .field a _ => givenIn a
  | .ite a b c => givenIn a ++ givenIn b ++ givenIn c
  | .call f l => (if l.any fun x => match x with | .list _ => true | _ => false then [(f, l.map fun x => match x with | .list xs => xs.length | _ => 0)] else []) ++ l.flatMap givenIn
  | .list l => l.flatMap givenIn
  | .rec_ l => l.flatMap fun (_, e) => givenIn e
  | .upd e l => givenIn e ++ l.flatMap fun (_, e) => givenIn e
  | .mtch e l => givenIn e ++ l.flatMap fun (_, _, e) => givenIn e

/-- What a function is given at each of its calls in an expression. -/
partial def givenTo (n : String) : E → List (List E)
  | .num _ | .var _ | .tru _ | .str _ => []
  | .bin _ a b | .let_ _ a b => givenTo n a ++ givenTo n b
  | .not a | .field a _ => givenTo n a
  | .ite a b c => givenTo n a ++ givenTo n b ++ givenTo n c
  | .call f l => (if f == n then [l] else []) ++ l.flatMap (givenTo n)
  | .list l => l.flatMap (givenTo n)
  | .rec_ l => l.flatMap fun (_, e) => givenTo n e
  | .upd e l => givenTo n e ++ l.flatMap fun (_, e) => givenTo n e
  | .mtch e l => givenTo n e ++ l.flatMap fun (_, _, e) => givenTo n e

/-- The names of the fields of every record that is written in a file, also outside of its functions, in their order: `{a: .., b: ..}`, `record a: t, b: t`. -/
def writtenFields (src : List String) : List (List String) := Id.run do
  let a := src.toArray; let mut out : Array (List String) := #[]
  for i in [0:a.size] do
    if !((a[i]! == "{" && a[i + 2]? == some ":") || (a[i]! == "record" && a[i + 2]? == some ":")) then continue
    let mut d := 0; let mut l := []; let mut first := true
    for j in [i + 1:min a.size (i + 4000)] do
      let t := a[j]!
      if d == 0 && (first || a[j - 1]! == ",") && a[j + 1]? == some ":" then l := l ++ [t]
      first := false
      if ["(", "[", "{"].contains t then d := d + 1
      if [")", "]", "}"].contains t then if d == 0 then break else d := d - 1
      if t == "\n" then break
    if !out.contains l then out := out.push l
  return out.toList

/-- The second versions, from the code: `f` looks whether the value has the shape, reads its parts, and goes to `__rsr_f`. That it gives these parts is seen in `step`. -/
partial def apartOf (cs : List (String × Array Line)) (fns : List Fun) (d : Data) (orders : List (List String)) : List (String × List (Nat × String)) :=
  let lists : Std.HashMap String (List (List Nat)) := fns.foldl (fun m f => (givenIn f.body).foldl (fun m (n, l) => m.insert n (l :: m.getD n [])) m) {}
  (cs.filterMap fun (n, c) => if !cs.any (·.1 == "__rsr_" ++ n) then none else (seen n c).orElse fun _ => guess lists n) ++
    (cs.map (·.1)).filterMap fun r => let n := r.drop 6; if r.startsWith "__rsr___tr_" && !cs.any (·.1 == n) then guess lists n else none
where
  /-- With no such look in the code, which value it is is guessed: a parameter whose fields the source reads, and a shape that has them and as many as are given.
      A wrong guess proves nothing: the second version is judged as given that shape, and whoever calls it is read as giving it that. -/
  guess (lists : Std.HashMap String (List (List Nat))) (n : String) : Option (String × List (Nat × String)) := do
    if n.startsWith "__closure_call_" then
      -- where no function of the program is given so many things the second version is the first one again
      let c ← cs.lookup ("__rsr_" ++ n)
      let put := (c.toList.filterMap fun l => match l with | .ins "movq" [s, d] => if ["%rdi", "%rsi", "%rdx", "%rcx", "%r8", "%r9"].contains s && d.startsWith "-" then some s else none | _ => none).eraseDups.length
      let k := ((n.drop 15).toNat?).getD 0
      let up := (c.toList.flatMap fun l => match l with | .ins _ a => a.filter fun s => s.endsWith "(%rbp)" && !s.startsWith "-" && s ≠ "(%rbp)" | _ => []).eraseDups.length
      let put := put + up
      -- a list that is written out where the function is called, the last thing given
      if put > k && fns.any fun f => (givenTo "@apply" f.body).any fun l => l.length == k + 1 && (match l.getLast? with | some (.list l) => l.length == put - k | _ => false) then return (n, [(k, s!"@list{put - k}")])
      if put < 6 && put == k + 1 then return (n, [])
      let (l, _) ← d.quads.find? fun (l, qs) => l.startsWith "__r_" && qs.length == 4 && qs.contains "__k___fn_id" && qs.contains "__k___env"
      return (n, [(0, l)])
    -- a method chosen when it runs, `x.with(fn(z) => ..)`: the function it is given last comes as what it is and what it has with it
    if n.startsWith "__tr_" then
      let c ← cs.lookup ("__rsr_" ++ n)
      let k ← ((n.splitOn "_a").getLast?).bind (·.toNat?)
      let put := (c.toList.filterMap fun l => match l with | .ins "movq" [s, d] => if ["%rdi", "%rsi", "%rdx", "%rcx", "%r8", "%r9"].contains s && d.startsWith "-" then some s else none | _ => none).eraseDups.length
      if put != k + 1 || k < 1 then none
      let (l, _) ← d.quads.find? fun (l, qs) => l.startsWith "__r_" && qs.length == 4 && qs.contains "__k___fn_id" && qs.contains "__k___env"
      return (n, [(k - 1, l)])
    let f ← fns.find? (·.name == n)
    let c ← cs.lookup ("__rsr_" ++ n)
    let put := (c.toList.filterMap fun l => match l with | .ins "movq" [s, d] => if ["%rdi", "%rsi", "%rdx", "%rcx", "%r8", "%r9"].contains s && d.startsWith "-" then some s else none | _ => none).eraseDups.length
    let up := (c.toList.flatMap fun l => match l with | .ins _ a => a.filter fun s => s.endsWith "(%rbp)" && !s.startsWith "-" && s ≠ "(%rbp)" | _ => []).eraseDups.length
    -- how many things more are given than there are parameters
    let more := (if up > 0 then 6 + up else put) - f.params.length
    -- a second version that is the first one again: the same lines, but for the numbers of the labels. It is given what the first one is given
    let bare_ (c : Array Line) : List String := c.toList.map fun l => match l with
      | .lab l => l.takeWhile (fun c => !c.isDigit)
      | .ins o a => o ++ " " ++ ",".intercalate (a.map fun x => if x.startsWith ".L" && !x.startsWith ".Ls_" then ((x.replace "__rsr_" "").takeWhile fun c => !c.isDigit) else if x.startsWith "__ic" then (x.drop 4).dropWhile (·.isDigit) else x)
    if more == 0 && ((bare_ c).filter (!·.startsWith ".L")) == ((bare_ ((cs.lookup n).getD #[])).filter (!·.startsWith ".L")) then return (n, [])
    -- a list that is written out where the function is called, given as its things
    let lens := (List.range f.params.length).filter fun k => more > 0 && (lists.getD n []).any fun l => l.getD k 0 == more + 1
    if let k :: _ := lens then return (n, [(k, s!"@list{more + 1}")])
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
      let atCalls : List (List String) := fns.flatMap fun (g : Fun) => (givenTo n g.body).filterMap fun (l : List E) => match l[k]? with | some (E.rec_ fs) => some (fs.map (·.1)) | _ => none
      -- the shapes in the code that have these fields and no other: their order is the order of the parts
      let shapes : List (List String) := d.quads.filterMap fun (l, qs) => if l.startsWith "__r_" then some ((qs.drop 2).map (·.drop 4)) else none
      let order := ((atCalls ++ shapes ++ fns.flatMap (recsOf ·.body) ++ orders).find? fun l => l.length == used.length && l.all used.contains).getD used
      some (k, "#" ++ ",".intercalate order, more)
    let can := can ++ bare
    -- a part that is itself read as a record is less likely a part
    let c₂ := (cs.lookup ("__rsr_" ++ n)).getD #[]
    let score (k m : Nat) : Nat := ((List.range (m + 1)).filter fun j => (List.range c₂.size).any fun i =>
      match c₂[i]?, c₂[i + 1]? with | some (.ins "movq" [s, "%rdi"]), some (.ins "testq" ["$7", "%rdi"]) => s == s!"-{8 * (k + j + 1)}(%rbp)" | _, _ => false).length
    -- what lies on the stack and is not read does not show: there may be some more
    let can := if can.any (fun (_, _, m) => m == more) then can else can.filterMap fun (k, l, m) =>
      -- a field that nobody reads is not given
      let used := (fieldsOf (f.params.getD k "") f.body).eraseDups
      let fs := ((d.quads.lookup l).getD []).filterMap fun q => if q.startsWith "__k_" && used.contains (q.drop 4) then some (q.drop 4) else none
      if m > more && fs.length == more + 1 then some (k, "#" ++ ",".intercalate fs, more) else none
    -- the parts are read in the second version in the order in which the first one reads the fields: a guess that fits this, and the records that the source gives, goes first
    let fieldsAt (l : String) : List String := if l.startsWith "#" then (l.drop 1).splitOn "," else ((d.quads.lookup l).getD []).drop 2 |>.map (·.drop 4)
    let given (k : Nat) : List (List String) := (fns.flatMap fun (g : Fun) => (givenTo n g.body).filterMap fun (l : List E) => match l[k]? with | some (E.rec_ fs) => some (fs.map (·.1)) | _ => none).eraseDups
    let recs := (can.map (·.1)).eraseDups
    let reads : List (Nat × String) := (List.range ls.size).filterMap fun i => recs.findSome? fun k =>
      if at_ i == ("movq", [s!"-{8 * (k + 1)}(%rbp)", "%rdi"]) && at_ (i + 1) == ("testq", ["$7", "%rdi"]) then
        (List.range 14).findSome? fun j => match at_ (i + j) with | ("leaq", [l, "%rsi"]) => if l.startsWith "__k_" then some (k, (l.drop 4).dropRight 6) else none | _ => none
      else none
    let uses : List Nat := (c₂.toList.filterMap fun l => match l with
      | .ins _ (s :: _) => if s.startsWith "-" && s.endsWith "(%rbp)" then ((s.drop 1).dropRight 6).toNat?.map (· / 8 - 1) else none | _ => none).eraseDups
    let fits (g : List (Nat × String × Nat)) : Bool :=
      let base (k : Nat) : Nat := g.foldl (fun b (k', _, m) => if k' < k then b + m else b) k
      let want := (reads.filterMap fun (k, x) => (g.find? (·.1 == k)).bind fun (_, l, _) => ((fieldsAt l).findIdx? (· == x)).map (base k + ·)).eraseDups
      let are := uses.filter fun u => g.any fun (k, _, m) => base k ≤ u && u ≤ base k + m
      !want.isEmpty && want == are
    let as_ := recs.map fun k => (k, given k)
    -- a record that is only ever given in parts has no shape in the code
    let can := can ++ ((f.params.zip (List.range f.params.length)).flatMap fun (x, k) => let used := (fieldsOf x f.body).eraseDups
      (given k).filterMap fun fs => if (fs.length ≥ 2 || (fs.length == 1 && more == 0)) && used.all fs.contains && !can.any (fun (k', l, _) => k' == k && fieldsAt l == fs) then some (k, "#" ++ ",".intercalate fs, fs.length - 1) else none)
    let (can₁, can₂) := can.partition fun (k, l, _) => ((as_.lookup k).getD []).contains (fieldsAt l)
    let known := can₁.map (·.1)
    let can₃ := can₁ ++ can₂
    if let some (k, l, _) := can₃.find? fun g => g.2.2 == more && fits [g] then return (n, [(k, l)])
    -- of a parameter that the source gives a record, only that record
    let can₄ := can₁ ++ can₂.filter fun (k, _, _) => !known.contains k
    if let some r := can₄.findSome? fun g => (can₄.find? fun g' => g.1 < g'.1 && g.2.2 + g'.2.2 == more && fits [g, g']).map fun g' => (n, [(g.1, g.2.1), (g'.1, g'.2.1)]) then return r
    -- nothing of it is read here: it only goes on to others, and the source says which record is given
    if reads.isEmpty then if let some (k, l, _) := can₁.find? (·.2.2 == more) then return (n, [(k, l)])
    match ((can.filter fun (_, _, m) => m == more).toArray.qsort fun (k, _, m) (k', _, m') => score k m < score k' m').toList.head? with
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
    | .upd e l => (if e matches .var _ then if let .var y := e then if x == y then l.map (·.1) else [] else [] else []) ++ fieldsOf x e ++ l.flatMap fun (_, e) => fieldsOf x e
    | .mtch e l => fieldsOf x e ++ l.flatMap fun (_, _, e) => fieldsOf x e
  seen (n : String) (c : Array Line) : Option (String × List (Nat × String)) := Id.run do
    let mut l := []
    -- a list of one thing, given as that thing
    for i in [0:c.size] do
      if let some (.ins "movq" [s, "%rax"]) := c[i]? then
        let mut m := 0; let mut j := i
        while (match c[j+5]?, c[j+6]?, c[j+8]? with
            | some (.ins "leaq" ["__c_Cons_2(%rip)", "%rcx"]), some (.ins "cmpq" ["%rcx", "(%rax)"]), some (.ins "movq" ["16(%rax)", "%rax"]) => true | _, _, _ => false) do m := m + 1; j := j + 8
        if m > 0 then if let (some (.ins "leaq" ["__c_Nil_0(%rip)", "%rcx"]), some (.ins "cmpq" ["%rcx", "%rax"])) := (c[j+1]?, c[j+2]?) then
          if let some k := (s.dropRight 6).toInt? then if k < 0 then l := l ++ [(((-k) / 8 - 1).toNat, s!"@list{m}")]
      if (match c[i]? with | some (.ins "call" [t]) => t != "__rt_cond" | _ => false) then break
    for i in [0:c.size] do
      if let (some (.ins "movq" [s, "%rax"]), some (.ins "leaq" [t, "%rcx"]), some (.ins "cmpq" ["%rcx", "(%rax)"])) := (c[i]?, c[i+5]?, c[i+6]?) then
        if s.endsWith "(%rbp)" && t.endsWith "(%rip)" then if let some k := (s.dropRight 6).toInt? then
          if k < 0 && !l.any (fun (j, x) => j == ((-k) / 8 - 1).toNat && (listed? x).isSome) then l := l ++ [(((-k) / 8 - 1).toNat, t.dropRight 6)]
      let on := match c[i]? with | some (.ins "jmp" [t]) => t == "__rsr_" ++ n | some (.ins "call" [t]) => t == "__rsr_" ++ n | _ => false
      if on || (match c[i]? with | some (.ins "call" [t]) => t != "__rt_cond" | _ => false) then break
    return if l.isEmpty then none else some (n, (l.eraseDups.toArray.qsort fun a b => a.1 < b.1).toList)

/-- The constructors of the type that has this one, and which it is. -/
def tagOf (w : World) (c : String) : Except String Nat :=
  if c == "Nil" then .ok 0 else if c == "Cons" then .ok 1 else
  match consOf w.cx c with
  | some (_, d) => match d.cons.findIdx? (·.1 == c) with | some i => .ok i | none => .error c
  | none => .error s!"the constructor {c}"

/-- How many things a list has that is written out to its end. -/
partial def sizeOf (t : T) : Option Int :=
  if t == "(F_con_Nil 0)" then some 0 else if !t.startsWith "(F_con_Cons " then none else
  match (callsIn t).find? fun (f, xs) => t == s!"({f} {" ".intercalate xs})" with
  | some (_, [_, b]) => (sizeOf b).map (· + 1)
  | _ => none

/-- Whether a name is that of a product, `(a * b)`: what lies in the machine as a product is a number. -/
def isProduct (a : T) : Bool := a.startsWith "(" && a.endsWith ")" && Id.run do
  let mut deep := 0; let mut before := ' '; let mut last := ' '
  for c in a.toList do
    if deep == 1 && last == ' ' && c == '*' && before != ' ' then return true
    if c == '(' then deep := deep + 1 else if c == ')' then deep := deep - 1
    before := last; last := c
  return false

/-- The type of a value, by the number that stands for it. -/
def tyOf (p : Path) (x : Sum) : Ty :=
  match x.ts, x.k with
  | [(a, 1)], 0 => (p.tys.lookup a).getD (if ((literal? a).getD 0) ≥ half * 2 then .mk "str" [] else if isProduct a then intT else unknown)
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
      c := s!"(F_mk_{"_".intercalate (xs.map (·.1))} {" ".intercalate (if xs.isEmpty then ["0"] else xs.map (·.2))})"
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

/-- On the way where a word is odd it is `2n+1`. -/
def opened (p : Path) (a : T) (v : Sum) : Path :=
  let e : Sum := (v.scale 2).add (.ofInt 1)
  let q := { p with rep := p.rep ++ [smallT v.text], par := (a, true) :: p.par }
  let q := match nameOf v with | some n => { q with bound := (n, -(half / 2), half / 2 - 1) :: q.bound } | none => { q with sums := (v, -(half / 2), half / 2 - 1) :: q.sums }
  settle { q with objs := q.objs.map fun (o, t, fs) => (o, t, fs.map fun (k, x) => (k, x.subst a e)) } e a

/-- A new word for a value. -/
def word (w : World) (p : Path) (v : Sum) (t : Ty) : R (Path × Sum) := do
  let (p, v) := shorter p v
  let t := plainTy w t
  let (p, r) ← fresh p "r"
  -- what the word is, is said when its lowest bit is asked for (`split`)
  let h := if t == intT then [fits v] else if t == .mk "bool" [] then [s!"({v.text} = 0 ∨ {v.text} = 1)"] else []
  -- a written number is a small one or not, and so is its word
  let far := match v.lit? with | some n => t == intT && !(-4611686018427387904 ≤ n && n < 4611686018427387904) | none => false
  if let some n := v.lit? then if t == intT && !far then return (p, .ofInt (2 * n + 1))
  let h := if far then h ++ [s!"({r} % 2 = 0)", s!"(¬ {smallT v.text})"] else h
  let par := if known t && !isInt t || far then (r, false) :: p.par else p.par
  let tys := match nameOf v with | some a => (a, t) :: p.tys | none => p.tys
  let q := { p with rep := p.rep ++ h ++ [fitsT r], ghost := (.name r, v) :: p.ghost, bound := (r, -half, half - 1) :: p.bound, par, tys }
  -- 0 and 1 are small numbers, so their words are odd
  if t == .mk "bool" [] && v.lit?.isNone then return ({ opened q r v with cmp := p.cmp, exact_ := p.exact_ }, (v.scale 2).add (.ofInt 1))
  return (q, .name r)

/-- A word whose lowest bit is asked for and not known yet: the two ways. -/
def split (p : Path) (x : Sum) : Option (Path × Path) := do
  let a ← nameOf x
  if (p.par.lookup a).isSome then none else
  let v ← p.ghost.lookup x
  let big := if tyOf p v == intT then [s!"(¬ {smallT v.text})"] else []
  return (opened p a v, { p with par := (a, false) :: p.par, rep := p.rep ++ [s!"({a} % 2 = 0)"] ++ big })

/-- Whether a value may be, or have in it, the buffer or text `x`. A copy of what is in it is not it, and two texts put together are a new one. -/
partial def holds (fresh : List String) (clean : List (String × List Nat)) (x t : T) : Bool :=
  if t == x then true else if (t.splitOn x).length < 2 then false else
  match (callsIn t).getLast? with
  | some (f, xs) => if t == s!"({f} {" ".intercalate xs})" && (f.startsWith "F_mk_" || f.startsWith "F_con_" || f.startsWith "F_fld_" || f.startsWith "F_part_") then xs.any (holds fresh clean x) else
    if t == s!"({f} {" ".intercalate xs})" && (looksOnly (f.drop 2) || ["F_cat", "F_plus", "F_fminus", "F_ftimes"].contains f || fresh.contains (f.drop 2)) then false else
    -- a buffer that is written in is given back; what is written are its bytes
    if t == s!"({f} {" ".intercalate xs})" && (gives.contains (f.drop 2) || f == "F_buf_copy" || f.startsWith "F_buf_set") then (match xs with | a :: _ => holds fresh clean x a | _ => true) else
    -- what a function gives has a part of what it is given only where its body says so
    match (if t == s!"({f} {" ".intercalate xs})" && f.startsWith "F_" then clean.lookup (f.drop 2) else none) with
    | some ks => ((List.range xs.length).zip xs).any fun (k, a) => !ks.contains k && !a.startsWith "(W_" && a != "w0" && holds fresh clean x a
    | none => true
  | none => true
/-- `x` and the names of the long values that hold it. -/
def namesOf (fresh : List String) (clean : List (String × List Nat)) (defs : List (T × T)) (x : T) : List T :=
  defs.reverse.foldl (fun l (d, e) => if e.startsWith "(W_" || l.contains d then l else if l.any fun x => holds fresh clean x e then d :: l else l) [x]
/-- Whether something that was done before may have kept `x`, or what it is a part of, where others see it. -/
def mayBeKept (fresh : List String) (clean kept : List (String × List Nat)) (defs : List (T × T)) (x world : T) : Bool :=
  let l := namesOf fresh clean defs x
  (world :: defs.map (·.2)).any fun t => (t.splitOn "(W_").length > 1 && (callsIn t).eraseDups.any fun (f, xs) => f.startsWith "W_" &&
    let g := f.drop 2
    !(looksOnly g || gives.contains g || g == "buf_copy" || g == "buf_wipe" || g.startsWith "buf_set") &&
    ((List.range xs.length).zip xs).any fun (k, a) => !a.startsWith "(W_" && (match kept.lookup g with | some ks => ks.contains k | none => true) && l.any fun x => holds fresh clean x a

/-- With the long values in place of their names. -/
def opened_ (p : Path) (t : T) : T := if p.defs.any fun (d, _) => (t.splitOn d).length > 1 then p.defs.foldl (fun t (d, e) => t.replace d e) (p.defs.foldl (fun t (d, e) => t.replace d e) t) else t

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

/-- The fields of a record that is written `(F_mk_a_b x y)`: which names these are is known from the shapes in the code. -/
def fieldsIn (w : World) (t : T) : Option (List (String × T)) := do
  if !t.startsWith "(F_mk_" then none
  let (f, xs) ← (callsIn t).find? fun (f, xs) => t == s!"({f} {" ".intercalate xs})"
  let can := (w.data.quads.filterMap fun (l, qs) => if !l.startsWith "__r_" || qs.length != xs.length + 2 then none else
    let fs := ((qs.drop 2).map (·.drop 4)).toArray.qsort (· < ·) |>.toList
    if "F_mk_" ++ "_".intercalate fs == f then some fs else none).eraseDups
  match can with | [fs] => some (fs.zip xs) | _ => none
def updated (w : World) (a b : T) : Option T := do
  let old ← fieldsIn w a; let new ← fieldsIn w b
  if !new.all fun (f, _) => old.any (·.1 == f) then none
  let l := old.map fun (f, x) => (f, (new.lookup f).getD x)
  some s!"(F_mk_{"_".intercalate (l.map (·.1))} {" ".intercalate (l.map (·.2))})"

/-- The field of the record in a word. -/
def field (w : World) (p : Path) (r : Sum) (f : String) : R (Path × Sum) := do
  if let some (tag, fs) := (nameOf r).bind p.objs.lookup then
    let some qs := w.data.quads.lookup tag | throw s!"the shape {tag}"
    let some i := (qs.drop 2).findIdx? (· == s!"__k_{f}") | throw s!"the field {f}"
    let some x := fs.lookup ((8 * (i + 1) : Nat) : Int) | throw "an object with a place not written"
    return (p, x)
  let (p, v) ← den w p r
  let t := tyOf p v
  if (f == "__env" || f == "__fn_id") && v.text.startsWith "(F_mk___env___fn_id " then
    let x := (madeText v.text).getD (if f == "__env" then 0 else 1) "?"
    if let some n := literal? ((x.drop 1).dropRight 1) then return (p, .ofInt (2 * n + 1))
    return ← word w p (.name x) unknown
  if let some x := (fieldsIn w v.text).bind (·.lookup f) then
    if let some n := literal? ((x.drop 1).dropRight 1) then return (p, .ofInt (2 * n + 1))
    return ← word w p (.name x) (fieldTy w f t)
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


/-- What a call of the runtime gives where that is seen from what it is given: a number with a point made into one, the first thing of a list that is in plain sight,
    and a record whose fields are put in another one. -/
def simpler (w : World) (p : Path) (f : String) (xs : List T) : Option (T × Ty) :=
  match f, xs with
  | "__lume_ok", [x] => if isResultOf w.cx.results (opened_ p x) then some (x, unknown) else none
  | "__lume_some", [x] => if isOptionOf w.cx.results (opened_ p x) then some (x, unknown) else none
  | "f64", [x] => if tyOf p (Sum.name x) == Ty.mk "f64" [] then some (x, .mk "f64" []) else none
  | "lidx", [l, i] => if literal? ((i.drop 1).dropRight 1) == some 0 && l.startsWith "(F_con_Cons " then
      match (callsIn l).find? fun (f, ys) => l == s!"({f} {" ".intercalate ys})" with | some (_, [h, _]) => some (h, unknown) | _ => none
    else none
  | "__lume_rec_update", [a, b] => (updated w a b).map (·, unknown)
  | _, _ => none

/-- One step of a function that may not show what it is given: `%rax` and `%rcx` (and `%rdx`) hold small numbers, and so does `%rax` after it. What the lines of the
    code are is in `buffers`; here is what they do to the numbers. -/
def hidden (p : Path) (op : String) (more : List String) : R Next := do
  let num (r : String) : R Sum := do
    let x ← read p r
    if odd? p x != some true then throw s!"a hidden step with a word that may be no small number"
    let some v := (x.sub (.ofInt 1)).shift? 2 | throw "a hidden step"
    return v
  let x ← num "%rax"
  let give (p : Path) (v : Sum) (need : Bool) : R Next := do
    let (p, v) := shorter p v
    let p := if need then { p with need := p.need ++ [smallT v.text] } else p
    let q := { p with rep := p.rep ++ [smallT v.text], bound := match nameOf v with | some a => if (p.bound.lookup a).isSome then p.bound else (a, -(half / 2), half / 2 - 1) :: p.bound | none => p.bound }
    return .go (setReg (quiet q) "rax" ((v.scale 2).add (.ofInt 1)))
  let named (p : Path) (t : T) (l h : Int) (facts : List T) : R Next := do
    let c : Sum := .name t
    let (p, v) := shorter p c
    let q := { p with bound := (v.text, l, h) :: p.bound, rep := p.rep ++ [s!"(({l} : Int) ≤ {v.text} ∧ {v.text} ≤ {h})"] ++ facts.map (·.replace "@" v.text) }
    return .go (setReg (quiet q) "rax" ((v.scale 2).add (.ofInt 1)))
  let (xl, xh) := range p x
  let top := half / 2 - 1
  -- the first number with all bits set that is not less
  let bits (h : Int) : Int := if h ≤ 0 then 0 else 2 ^ (Nat.log2 h.toNat + 1) - 1
  match op, more with
  | "bit_shr", [n] =>
    let some k := lit? n | throw "a hidden shift"
    if k < 1 || k > 62 then throw "a hidden shift"
    let u : Int := 2 ^ k.toNat
    named p s!"(F_bit_shr {whole p x} {(Sum.ofInt k).text})" (xl.fdiv u) (xh.fdiv u) []
  | "bit_shl", [n] =>
    let some k := lit? n | throw "a hidden shift"
    if k < 1 || k > 62 then throw "a hidden shift"
    let v := x.scale (2 ^ k.toNat)
    -- of a written number it is worked out
    if let some m := x.lit? then if m ≥ 0 && m * 2 ^ k.toNat < 4611686018427387904 then return ← give p v false
    named { p with need := p.need ++ [smallT v.text] } s!"(F_bit_shl {whole p x} {(Sum.ofInt k).text})" (-top - 1) top [s!"(@ = {v.text})"]
  | _, _ =>
    let y ← num "%rcx"
    let (yl, yh) := range p y
    match op with
    | "add" => give p (x.add y) true
    | "sub" => give p (x.sub y) true
    | "mul" => give p (x.mul y) true
    | "bit_and" =>
      let l := if xl ≥ 0 || yl ≥ 0 then 0 else -top - 1
      let h := if xl ≥ 0 && yl ≥ 0 then min xh yh else if xl ≥ 0 then xh else if yl ≥ 0 then yh else top
      named p s!"(F_bit_and {whole p x} {whole p y})" l h []
    | "bit_or" | "bit_xor" =>
      let ok := xl ≥ 0 && yl ≥ 0
      named p s!"(F_{op} {whole p x} {whole p y})" (if ok then 0 else -top - 1) (if ok then min top (bits (max xh yh)) else top) []
    | "ct_eq" => named p s!"(F_ct_eq {x.text} {y.text})" 0 1 []
    | "ct_select" =>
      let z ← num "%rdx"
      named p s!"(F_ct_select {z.text} {y.text} {x.text})" (-top - 1) top []
    | _ => throw s!"the hidden step {op}"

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
  -- what `buffers` asks for
  if op.startsWith "#" then
    let val (r : String) : R (Path × Sum) := do let (p, x) ← value p (← read p r); den w p x
    match op, a with
    | "#cteq", _ =>
      let x ← read p "%rax"; let y ← read p "%rcx"
      if (p.ghost.lookup x).isSome || (p.ghost.lookup y).isSome then throw "whether two words are the same, asked without a jump"
      let (p, r) ← fresh p "b"; let (p, g) ← fresh p "b"
      let q := setReg (setReg p "rax" (.name r)) "rcx" (.name g)
      return .go (quiet { q with defs := (r, s!"(F_ct_eq {x.text} {y.text})") :: p.defs, bound := (r, 0, 1) :: p.bound, rep := p.rep ++ [s!"(0 ≤ {r} ∧ {r} ≤ 1)", s!"({r} = (F_ct_eq {x.text} {y.text}))"] })
    | "#isbuf", [l] =>
      let (p, v) ← val "%rax"
      -- of the way where it is none, nothing is said
      return .fork l { p with cmp := none, bit := none, exact_ := none, zero := none, cmpTag := none } { p with hyps := p.hyps ++ [s!"((F_isbuf {v.text}) = 1)"] }
    | "#buf", [r] =>
      let (q, v) ← val r
      unless p.hyps.contains s!"((F_isbuf {v.text}) = 1)" do throw "a buffer that was not seen to be one"
      return .go q
    | "#secret", op :: more => return ← hidden p op more
    | "#gone", [r] => return .go (quiet { p with regs := p.regs.filter (·.1 != r.drop 1) })
    | "#odd", [r] => let x ← read p r; return .go (if odd? p x == some true then p else { p with need := p.need ++ [s!"({x.text} % 2 = 1)"] })
    | "#lit", [n, r] =>
      let some k := (n.drop 1).toInt? | throw "a byte that is not written"
      unless (← read p r).lit? == some (2 * k + 1) do throw "a byte that is another one"
      return .go p
    | _, _ => throw s!"the question {op}"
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
      -- the same part read again is another word for the same value
      let known? := (nameOf x).bind fun n => (p.tags.lookup n).orElse fun _ =>
        (plain p x).bind fun v => (p.tags.find? fun (m, _) => plain p (.name m) == some v).map (·.2)
      let some c := known? | throw s!"the memory {s}"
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
          if let some (tag, _) := (nameOf b).bind p.objs.lookup then return yes p (.ofInt (if tag == l then 0 else differs.1.k)) (.ofInt 0)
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
    if p.hyps.contains no then return .go { yes with cmp := some differs }
    if p.hyps.contains s!"((F_tag {v.text}) ≠ -1)" then return .go yes
    match nameOf x with
    | none => throw "a match on a number"
    | some a => return .cases { yes with rep := yes.rep ++ [s!"({a} % 2 = 0)"], hyps := yes.hyps ++ [s!"((F_tag {v.text}) ≠ -1)"], par := if (p.par.lookup a).isSome then p.par else (a, false) :: p.par }
                              { yes with hyps := yes.hyps ++ [no], cmp := some differs }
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
    -- two written numbers: the answer can be worked out
    if let some r := x.lit?.bind fun m => y.lit?.bind fun n => onBits "bit_and" m n then return .go (quiet (← write p d (.ofInt r)))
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
    let f := ([("__tr_index", "lidx"), ("__tr_radd", "addv"), ("__tr_rsub", "__rt_sub"), ("__tr_rmul", "__rt_mul"), ("__tr_rdiv", "__rt_div"), ("__tr_rrem", "__rt_mod"), ("__tr_add", "addv"), ("__tr_sub", "__rt_sub"), ("__tr_mul", "__rt_mul"), ("__tr_div", "__rt_div"), ("__tr_rem", "__rt_mod"), ("__tr_show", "str")].lookup f).getD f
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
    let real (p : Path) (v : Sum) : Bool := (own (tyOf p v) && !["cmpv", "cmpvg", "eqv"].contains f) || tyOf p v == .mk "f64" [] || tyOf p v == .mk "dec" [] || ((nameOf v).map (·.startsWith "(F_mk_coefficient_precision_scale ")).getD false
    -- of two that are known to be decimal numbers `lumec` calls the function of the library by its name
    if let some n := [("decimal_add", "plus"), ("decimal_sub", "fminus"), ("decimal_mul", "ftimes"), ("decimal_div", "fover")].lookup f then if !(w.cx.fns.any (·.name == f)) then
      let (q, x, y) ← two
      if real q x && real q y then return ← answer q (.name s!"(F_{n} {x.text} {y.text})") (.mk "f64" [])
      throw s!"the call {f}"
    if let some n := [("addv", "plus"), ("__rt_sub", "fminus"), ("__rt_mul", "ftimes"), ("__rt_div", "fover"), ("__rt_mod", "frest"), ("cmpv", "forder"), ("cmpvg", "forder"), ("eqv", "fsame")].lookup f then
      let (q, x, y) ← two
      let some_ (v : Sum) : Bool := w.cx.every && !known (tyOf q v)
      let str (v : Sum) : Bool := tyOf q v == .mk "str" []
      if real q x || real q y || (f != "eqv" && (some_ x || some_ y) && !str x && !str y) then
        let v := s!"(F_{n} {x.text} {y.text})"
        if f == "cmpvg" then
          -- more than 0 where the second comes before the first
          let (q, c) ← fresh (callSaved q) "c"
          return .go (setReg { q with signs := (c, .ofInt 0, .name s!"(F_forder {y.text} {x.text})") :: q.signs } "rax" (.name c))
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
        if s != .mk "str" [] && t != .mk "str" [] then throw "a sum of two values that are no texts"
        answer p (.name (catT x.text y.text)) (.mk "str" [])
      else if isInt s || isInt t then answer (← nums p [x, y]) (x.add y) intT
      else answer p (.name s!"(F_plus {x.text} {y.text})") unknown
    | "__rt_sub" => let (p, x, y) ← two; answer (← nums p [x, y]) (x.sub y) intT
    | "__rt_mul" => let (p, x, y) ← two; answer (← nums p [x, y]) (x.mul y) intT
    | "__rt_div" => let (p, x, y) ← two; let p ← nums p [x, y]; answer { p with rep := p.rep ++ [s!"({y.text} ≠ 0)"] } (quot x y) intT
    | "__rt_mod" => let (p, x, y) ← two; let p ← nums p [x, y]; answer { p with rep := p.rep ++ [s!"({y.text} ≠ 0)"] } (x.sub (y.mul (quot x y))) intT
    -- it wipes the stack below and gives back what it is given
    -- a buffer with a secret is made zero: only one that was made here; it is not used after, or this is not proven
    | "__lume_wipe_val" =>
      let (p, x) ← arg p "%rdi"
      let x := x.text
      let y := (p.defs.lookup x).getD x
      let f := ((y.drop 1).takeWhile (· != ' ')).drop 2
      if !(y.startsWith "(F_" && (makes f || w.fresh.contains f)) then throw s!"a wipe of what was not made here, {f}"
      if mayBeKept w.fresh w.clean w.kept p.defs x p.world then throw "a wipe of what may be kept elsewhere"
      let (p, r) ← word w (callSaved p) (.ofInt 0) intT
      return .go (setReg { p with wiped := x :: p.wiped } "rax" r)
    | "__rt_wipe_keep" | "__lume_p_cu_try" => let x ← read p "%rdi"; return .go (setReg (callSaved p) "rax" x)
    | "mkint" =>
      let x ← read p "%rdi"
      -- what the bits of two numbers gave is written as in the source
      let x := match (nameOf x).bind fun a => p.defs.lookup a with | some t => if t.startsWith "(F_bit_" then .name t else x | none => x
      answer p x intT
    | "cmpv" | "cmpvg" =>
      let (p, x, y) ← two
      if f == "cmpvg" && (tyOf p x == .mk "str" [] || tyOf p y == .mk "str" []) then
        let (q, c) ← fresh (callSaved p) "c"
        return .go (setReg { q with signs := (c, .ofInt 0, .name s!"(F_torder {y.text} {x.text})") :: q.signs } "rax" (.name c))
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
      if (← read p "%rsi").lit? != some 1 || !p.hyps.contains s!"((F_tag {x.text}) = {(Sum.ofInt 1).text})" then
        let (p, x, y) ← two
        if let some k := y.lit? then if k ≥ 0 then if let some a := thingAt x.text k.toNat then return ← answer p (.name a) (match tyOf p x with | .mk "list" [t] => t | _ => unknown)
        return ← answer p (.name s!"(F_lidx {x.text} {y.text})") (match tyOf p x with | .mk "list" [t] => t | _ => unknown)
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
      if let some k := (if g.startsWith "__closure_call_" then (g.drop 15).toNat? else none) then
        -- the second version is given the parts
        let k' := if g == f || w.apart.lookup g == some [] then k + 1 else match w.apart.lookup g with
          | some [(_, l)] => (match listed? l with | some n => k + n | none => k + 2) | _ => k + 2
        let mut p := p; let mut xs := []
        for r in ["%rdi", "%rsi", "%rdx", "%rcx", "%r8", "%r9"].take k' do
          let (q, x) ← arg p r
          p := q; xs := xs ++ [x.text]
        for i in [6:k'] do
          let some y := p.stack[i - 6]? | throw s!"the call {f} without its things on the stack"
          let (q, y) ← value p y
          let (q, x) ← den w q y
          p := q; xs := xs ++ [x.text]
        if g != f && (w.apart.lookup g).isNone then throw s!"the call {f}"
        xs := together w f xs
        xs := madeText (xs.headD "0") ++ xs.drop 1
        let l := " ".intercalate (xs ++ [p.world])
        return ← answer (inState p s!"(W_apply{k} {l})") (.name s!"(F_apply{k} {l})") unknown
      if f == "__lume_global_get" then
        let some n := (← read p "%rdi").lit? | throw "a constant with a place that is not written"
        let some c := w.cx.made[((n - 1) / 2).toNat]? | throw "a constant that is not known"
        return ← answer p (.name s!"(F_the_{c} 0)") unknown
      if f == "__lume_try_begin" then throw "the start of a `try` in another form"
      if g ≠ f && !f.startsWith "__tr_" && !(f.startsWith "__rsr___tr_" && (w.apart.lookup (f.drop 6)).isSome) && (w.apart.lookup g).isNone then throw s!"the call {f}"
      let given := f
      -- how long a text or a list is: `count` in the source. Of any other thing it is what the library answers
      let f := if g != "#tlen" then g else match ((readReg p "rdi").toOption.bind (plain p)).map (tyOf p) with
        | some (.mk t _) => if t == "str" || t == "list" then "count" else "__lume_p_len"
        | _ => "__lume_p_len"
      let some (n, t) := (match w.cx.effects.lookup f with | some (n, t) => some (n, t) | none => match w.cx.fns.find? (·.name == f) with
        | some g => some (g.params.length, g.ret)
        | none => match f with
          | "f64_pow" | "f64_atan2" | "f64_str" => (builtins.lookup f).map (2, ·)
          | "count" | "str" | "__lume_text" | "chr" | "ord" | "toint" | "f64" | "f64_sqrt" | "f64_log" | "f64_log10" | "f64_exp" | "f64_abs" | "f64_sin" | "f64_cos" | "f64_floor" | "f64_ceil"
          | "f64_round" | "f64_from_bits" | "f64_int" | "f64_bits" | "f64_is_nan" | "__lume_kind" => (builtins.lookup f).map (1, ·)
          | "__lume_rec_update" => some (2, unknown)
          | "at" => some (2, match ((readReg p "rdi").toOption.bind (plain p)).map (tyOf p) with | some (.mk "str" []) => .mk "str" [] | _ => unknown)
          | "contains" | "starts_with" | "ends_with" | "__lume_isty" => (builtins.lookup f).map (2, ·)
          | "lidx" => some (2, match ((readReg p "rdi").toOption.bind (plain p)).map (tyOf p) with | some (.mk "list" [t]) => t | _ => unknown)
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
      if p.wiped.any fun x => (namesOf w.fresh w.clean p.defs x).any fun x => xs.any fun t => holds w.fresh w.clean x t then throw "what was wiped is used"
      -- a list is its own list
      if let ("__lume_p_list", x :: _) := (f, xs) then if x.startsWith "(F_con_Nil " || x.startsWith "(F_con_Cons " || (match tyOf p (Sum.name x) with | .mk "list" _ => true | _ => false) then return ← answer p (.name x) (.mk "list" [unknown])
      -- how long a list is that is written out to its end
      if let ("count", x :: _) := (f, xs) then if let some k := sizeOf x then return ← answer p (.ofInt k) intT
      let state := (w.cx.effects.lookup f).isSome
      let l := " ".intercalate (if state then xs ++ [p.world] else if xs.isEmpty then ["0"] else xs)
      let c := s!"(F_{f} {l})"
      if state then p := inState p s!"(W_{f} {l})"
      -- a long one by the name that it has in the source
      let c := (longCall c).getD c
      if c.startsWith "u" && !p.defs.any (·.1 == c) then p := { p with vars := p.vars ++ [c], defs := (c, s!"(F_{f} {l})") :: p.defs }
      if f == "count" then p := { p with rep := p.rep ++ [s!"({c} ≥ 0)"] }
      -- a byte
      if f == "buf_get" && state then p := { p with rep := p.rep ++ [s!"(0 ≤ {c} ∧ {c} < 256)"] }
      -- what `buf_set` gives is the buffer that it was given
      if f == "buf_set" && p.hyps.contains s!"((F_isbuf {xs.headD ""}) = 1)" then p := { p with hyps := p.hyps ++ [s!"((F_isbuf {c}) = 1)"] }
      if let some (x, t) := simpler w p f xs then return ← answer p (.name x) t
      match ← answer p (.name c) t with
      | .go q =>
        -- a byte is a small number, so its word is odd
        if f == "buf_get" && state then if let some a := (readReg q "rax").toOption.bind nameOf then if (q.par.lookup a).isNone then return .go (opened q a (.name c))
        return .go q
      | n => return n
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
    -- where only sameness was asked, nothing is known of which one is the larger
    let same_ := ["je", "jz", "jne", "jnz", "sete", "setne", "cmove", "cmovne"].contains op
    if let some (x, _) := p.cmp then if !same_ && (op.startsWith "j" || op.startsWith "set" || op.startsWith "cmov") && op != "jmp" && op != "jo" && op != "jno" then
      if x == differs.1 || p.cmpTag.isSome || x.text.startsWith "(F_tag " || x.text.startsWith "(F_shape " then throw s!"{op} where only sameness was asked"
    -- a word that is odd is not one that is even
    let p := if same_ && p.bit.isNone && p.exact_.isNone then (match p.cmp with
      | some (x, y) => (match odd? p x, odd? p y with | some a, some b => if a ≠ b then { p with cmp := some differs } else p | _, _ => p)
      | none => p) else p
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
  if (List.range should.length).map show_ == should then return some (i + should.length)
  -- where no secret was used on the way there is nothing to wipe
  if (List.range 29).map show_ == should.take 29 then return some (i + 29) else return none

/-- How many registers a call reads. In doubt, all. -/
def reads (w : World) (f : String) : Nat :=
  if let some k := (if f.startsWith "__closure_call_" then (f.drop 15).toNat? else none) then min 6 (k + 1) else
  match w.fns.find? (·.name == f) with
  | some g => g.params.length
  | none => if f.startsWith "__rsr_" then (
      -- as many as the first version has, with the parts in place of one thing
      let g := base f
      match w.apart.lookup g, (if g.startsWith "__closure_call_" then (g.drop 15).toNat?.map (· + 1) else (w.fns.find? (·.name == g)).map (·.params.length)) with
      | some put, some n => match put.mapM fun (_, l) => (partsOf w l).map (·.length) with | some l => min 6 (n + l.foldl (· + ·) 0 - l.length) | none => 6
      | _, _ => 6) else if let some (n, _) := w.cx.effects.lookup f then n else
      -- `__tr_NAME_aK`: the function of a type with K things
      if let some n := (if f.startsWith "__tr_" then (f.splitOn "_a").getLast?.bind (·.toNat?) else none) then n else ([("__tr_show", 1), ("__lume_isty", 2), ("__tr_add", 2), ("__tr_sub", 2), ("__tr_mul", 2), ("__tr_div", 2), ("__tr_rem", 2), ("__tr_radd", 2), ("__tr_rsub", 2), ("__tr_rmul", 2), ("__tr_rdiv", 2), ("__tr_rrem", 2), ("__tr_eq", 2), ("__tr_cmp", 2), ("__tr_neg", 1), ("__lume_global_get", 1), ("__rt_wadd", 2), ("__rt_wmul", 2), ("__rt_wsub", 2), ("slicen", 4), ("toint", 1), ("addv", 2), ("__rt_sub", 2), ("__rt_mul", 2), ("__rt_div", 2), ("__rt_mod", 2), ("cmpv", 2), ("cmpvg", 2), ("eqv", 2), ("mkint", 1), ("alloc", 1), ("__lume_alloc_a", 1),
      ("count", 1), ("#tlen", 1), ("str", 1), ("__lume_text", 1), ("__lume_rec_update", 2), ("chr", 1), ("ord", 1), ("at", 2), ("lidx", 2), ("__tr_index", 2), ("ord_at", 2), ("slice", 3), ("contains", 2), ("starts_with", 2), ("ends_with", 2), ("__lume_bool", 1),
      ("__rt_cond", 0), ("__rt_recget_ic", 3), ("ctfail", 1), ("__rt_un2", 0), ("__rt_wipe_keep", 1), ("__lume_p_cu_try", 1), ("f64", 1), ("f64_sqrt", 1), ("f64_log", 1), ("f64_log10", 1), ("f64_exp", 1), ("f64_abs", 1), ("f64_sin", 1), ("f64_cos", 1), ("f64_floor", 1), ("f64_ceil", 1), ("f64_round", 1), ("f64_from_bits", 1), ("f64_int", 1), ("f64_bits", 1), ("f64_is_nan", 1), ("f64_str", 2), ("__lume_kind", 1), ("buf_new", 1), ("buf_len", 1), ("buf_addr", 1), ("os_sleep_ms", 1), ("f64_pow", 2), ("f64_atan2", 2), ("bit_and", 2), ("bit_or", 2), ("bit_xor", 2), ("bit_shl", 2), ("bit_shr", 2), ("buf_get", 2), ("buf_get_u64le", 2), ("buf_set", 3), ("buf_set_u64le", 3)].lookup f).getD 6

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
          match c.findIdx? (isLab l) with
          | some j => todo := j :: todo
          -- on to another function: what it is given
          | none =>
            if kept || l.startsWith "." then return true
            if let some k := ["rdi", "rsi", "rdx", "rcx", "r8", "r9"].findIdx? (· == r) then if k < reads w l then return true
        if op ≠ "jmp" then todo := (i + 1) :: todo
        continue
      -- after a call what was in it is gone: it is not looked at any more
      if op == "#gone" then
        if a != ["%" ++ r] then todo := (i + 1) :: todo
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
          match c.findIdx? (isLab l) with
          | some j => todo := j :: todo
          | none => if op ≠ "jmp" || l.startsWith "." then return true
        if op ≠ "jmp" then todo := (i + 1) :: todo
        continue
      if op == "movq" && a.length == 2 && a.getLast? == some here && a.head? != some here then continue
      if a.contains here then return true
      todo := (i + 1) :: todo
  return false

/-- A jump back to a line that was come to before, there with the parameters `n_..` in some places: it is a new call of the function, with what is in these
    places now. For that, every place that is read from there on has to hold now what it held then, with the new values for the old ones, and to be as well known. -/
def back (w : World) (f : Fun) (c : Array Line) (j : Nat) (e p : Path) : Except String (Path × Sum) := do
  -- what may be known at the start is that a parameter is a buffer: then the new value has to be known as one too
  let bufs := f.params.filter fun x => e.hyps.contains s!"((F_isbuf n_{x}) = 1)"
  if e.world != "w0" || e.hyps.any (fun h => !bufs.any fun x => h == s!"((F_isbuf n_{x}) = 1)") || !e.objs.isEmpty || !e.tags.isEmpty then throw "a loop that begins with something known"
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
        let same := match odd? e x with | none => true | some o => odd? p y == some o || (o && p.need.contains s!"({y.text} % 2 = 1)")
        if must && !same then throw s!"a loop with another kind of word in {l}"
        match vals.lookup n with
        | none => if same then vals := (n, v) :: vals
        | some u => if u != v && must then throw s!"a loop with two values for {n}"
  let mut xs := []
  for n in f.params do
    let some v := vals.lookup n | throw s!"a loop that loses {n}"
    if bufs.contains n && !p.hyps.contains s!"((F_isbuf {v.text}) = 1)" then throw s!"a loop with a value for {n} that is not known to be a buffer"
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
      -- a small number worked out in the word itself is given as a number: that the word is one is to be proven
      let param (o : Option Sum) : Bool := match (o.bind (plain e)).bind nameOf with | some a => f.params.any (s!"n_{·}" == a) | none => false
      for x in ((p.regs.filter fun (l, _) => live w c j l && param (e.regs.lookup l)).map (·.2) ++ (p.slots.filter fun (l, _) => param (e.slots.lookup l)).map (·.2)).eraseDups do
        if x.lit?.isNone && (nameOf x).isNone && (plain p x).isNone then
          if let .ok (q, v) := den w p x then p := { q with ghost := (x, v) :: q.ghost }
      return ([], [← back w f c j e p])
    return ([(j, p)], [])
  if let some j := tryAt c i then
    -- a place of the frame that has something in it now, and is written to after: what it has when a stop comes back here is not known
    let mut changed : List _ := []
    for k in [j:c.size] do
      if let some (.ins o a) := c[k]? then
        if !["cmpq", "testq", "pushq", "jmp", "call"].contains o then if let some d := a.getLast? then if let some n := slot? d then if (p.slots.lookup n).isSome && !changed.contains n then changed := n :: changed
    if p.stack.length > 0 then throw "a `try` with things on the stack"
    let l := s!"{p.world}"
    let q := inState (callSaved p) s!"(W___lume_try_begin {l})"
    let (q, r) ← word w q (.name s!"(F___lume_try_begin {l})") unknown
    let q := setReg q "rax" r
    if changed.isEmpty then return ([(j, q)], [])
    let t := s!"(F___lume_try_begin {l})"
    return ([(j, { q with hyps := q.hyps ++ [s!"({t} = 0)"] }), (j, { q with hyps := q.hyps ++ [s!"({t} ≠ 0)"], slots := q.slots.filter fun (n, _) => !changed.contains n })], [])
  if let some (g, r, j) := fastField c i then
    let (p, x) ← field w p (← read p r) g
    return ([(j, setReg (callSaved p) "rax" x)], [])
  -- what the second version is given, and what has to be known for it to be this function
  let given (l : List (Nat × String)) : Option (List (List T)) := do
    let out ← (f.params.zip (List.range f.params.length)).mapM fun (y, k) => match l.lookup k with
      | none => some [[s!"n_{y}"]]
      | some s => match listed? s with
        -- the thing at a place of a list that is long enough, asked for in the one way or in the other
        | some n => some ((List.range n).map fun i => [s!"(F_part_Cons_0 {restOf i s!"n_{y}"})", s!"(F_lidx n_{y} {(Sum.ofInt i).text})"])
        | none => (partsOf w s).map (·.map fun g => [match con? s with | some (c, _) => s!"(F_part_{c}_{g} n_{y})" | none => s!"(F_fld_{g} n_{y})"])
    return out.flatten
  let isShape (p : Path) (l : List (Nat × String)) : Bool := !l.isEmpty && l.all fun (k, s) =>
    let x := s!"n_{f.params.getD k "?"}"
    if let some n := listed? s then (List.range (n + 1)).all fun i => p.hyps.contains s!"((F_tag {restOf i x}) = {(Sum.ofInt (if i < n then 1 else 0)).text})" else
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
      let sameness := match c[i + 1]? with | some (.ins j _) => ["je", "jz", "jne", "jnz", "sete", "setne"].contains j | _ => false
      if op != "cmpq" || asks || !sameness then return q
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
    if w.stops.contains l then return ([], [])
    if !l.startsWith "." && l != f.name && (w.fns.any (·.name == l)) && !c.any (isLab l) then
      -- the last call, with the frame given back before it: what it gives is what this function gives
      let .go p ← instr w "call" [l] p | throw s!"the jump {l}"
      let .ret p ← instr w "ret" [] p | throw "ret"
      let (p, r) ← whole p (← read p "%rax"); let (p, v) ← den w p r
      return ([], [(p, v)])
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
      if !y.contains v.text then throw s!"the jump {l} is given {v.text} for {y}"
    let .ret _ ← instr w "ret" [] p | throw "ret"
    return ([], [])
  | .ins "call" [l] =>
    if w.stops.contains l then return ([], [])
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
          if !(should.getD i []).contains v.text then throw ""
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
def cut (t : T) : Option (T × Bool × Int) := do
  let (a, c, b) ← relation? t
  if c != '=' && c != '≠' then none
  let k ← numberIn b
  some (a, c == '=', k)
def clash (h g : T × Bool × Int) : Bool := h.1 == g.1 && ((h.2.1 && g.2.1 && h.2.2 ≠ g.2.2) || (h.2.1 != g.2.1 && h.2.2 = g.2.2))
def never0 : List T := ["(((0 : Int)) ≠ 0)", "(((0 : Int)) ≠ ((0 : Int)))", "(((1 : Int)) = 0)", "(((1 : Int)) = ((0 : Int)))", "(((0 : Int)) = ((1 : Int)))"]
/-- What a list of texts says, laid out so that it is read once and not again for each other list it is held against. -/
structure Told where
  never : Bool := false                                   -- `0 ≠ 0`, `1 = 0`
  cuts : List (T × Bool × Int) := []
  at_ : Std.HashMap T (List (T × Bool × Int)) := {}
  turned : List T := []
  plain : Std.HashSet T := {}
  ranges : Std.HashMap T (Option Int × Option Int) := {}
def told (l : List T) : Told :=
  let cs := l.filterMap cut
  { never := l.any never0.contains, cuts := cs, at_ := cs.foldl (fun m c => m.insert c.1 (c :: (m.get? c.1).getD [])) {}
    ranges := (l.filterMap bounds?).foldl (fun m (a, r) => m.insert a (tighter r ((m.get? a).getD (none, none)))) {}
    turned := l.filterMap opposite?, plain := (l.filterMap plainly).foldl (·.insert ·) {} }
def Told.against (a b : Told) : Bool :=
  a.never || b.never || a.cuts.any (fun h => ((b.at_.get? h.1).getD []).any (clash h)) || b.turned.any a.plain.contains || a.turned.any b.plain.contains ||
  a.ranges.fold (fun no x r => no || match b.ranges.get? x with | some q => noneBetween (tighter r q) | none => false) false
/-- The same, for a few new texts and many that are known. -/
def against (hs gs : List T) : Bool :=
  hs.any never0.contains || gs.any never0.contains ||
  (let cs := (hs.filterMap cut).map fun c => ("(" ++ c.1 ++ " ", c); !cs.isEmpty && gs.any fun g => cs.any fun (b, c) => g.startsWith b && (cut g).any (clash c)) ||
  (let l := hs.filterMap relation?; !l.isEmpty && (let o := l.map (fun (a, c, b) => related a (opposite c) b)
    -- only what speaks of the same things is read
    let begins := l.map fun (a, _) => "(" ++ a ++ " "
    let gs := gs.filter fun g => begins.any (g.startsWith ·)
    (gs.filterMap plainly).any o.contains || outOfRange gs hs))

def known? (p : Path) : List T := p.hyps ++ p.rep

/-- Each thing of a list once, in its order: only those with the same key are held against each other. -/
def distinct {α : Type} [BEq α] (key : α → UInt64) (l : List α) : List α := Id.run do
  let mut m : Std.HashMap UInt64 (List α) := {}; let mut out : Array α := #[]
  for x in l do
    let k := key x; let b := (m.get? k).getD []
    if !b.contains x then m := m.insert k (x :: b); out := out.push x
  return out.toList

/-- What is in both lists, in the order of the first. -/
def inBoth {α : Type} [BEq α] (key : α → UInt64) (l m : List α) : List α :=
  if l == m then l else
    let t : Std.HashMap UInt64 (List α) := m.foldl (fun t x => let k := key x; t.insert k (x :: (t.get? k).getD [])) {}
    l.filter fun x => ((t.get? (key x)).getD []).contains x
/-- What two runs know of how large things are: of what both have a word on, what holds in both. The first word on a thing is the one that is looked at. -/
def hull {α : Type} [BEq α] (key : α → UInt64) (l m : List (α × Int × Int)) : List (α × Int × Int) :=
  if l == m then l else
    let t : Std.HashMap UInt64 (List (α × Int × Int)) := m.reverse.foldl (fun t x => let k := key x.1; t.insert k (x :: (t.get? k).getD [])) {}
    (distinct (key ·.1) l).filterMap fun (a, lo, hi) => ((t.get? (key a)).getD []).lookup a |>.map fun (lo', hi') => (a, min lo lo', max hi hi')
/-- What is in one of the two. -/
def inOne {α : Type} [BEq α] (key : α → UInt64) (l m : List α) : List α := if l == m then l else distinct key (l ++ m)

/-- Whether the last comparison is looked at from a line on, before another one is made. -/
def flagsRead (c : Array Line) (i : Nat) : Bool := Id.run do
  let mut i := i
  for _ in [0:60] do
    match c[i]? with
    | some (.lab _) => i := i + 1
    | some (.ins op a) =>
      if op == "jmp" then match c.findIdx? (isLab (a.headD "")) with | some j => i := j | none => return true
      else if op.startsWith "j" || op.startsWith "set" || op.startsWith "cmov" then return true
      else if ["movq", "leaq", "movabsq", "pushq", "popq", "movzbq", "movb"].contains op then i := i + 1
      else return !(["cmpq", "testq", "testb", "call", "ret", "xorq", "addq", "subq", "imulq", "incq", "decq", "andq", "orq"].contains op)
    | none => return true
  return true

/-- Two runs at the same line, that know the same of the values and hold the same values, are one: what each knows of how they are written is forgotten.
    A claim that one of them has still to prove is kept, with what that one knew. -/
def join (w : World) (c : Array Line) (i : Nat) (alive : Int → Bool) (later : T → Bool) (p q : Path) : R (Option Path) := do
  -- a 0 is written in two ways
  let plain0 (l : List T) : List T := l.map one0
  let same (l m : List T) := l.all m.contains && m.all l.contains || (l.length == m.length && let l := plain0 l; let m := plain0 m; l.all m.contains && m.all l.contains)
  -- the state of the world after an `if`, where it has a name that stands for both
  let setOf (a : Path) : Thunk (Std.HashSet T) := .mk fun _ => (known? a).foldl (fun m h => m.insert (one0 h)) {}
  let kp := setOf p; let kq := setOf q
  let differ_ := !w.brief.isEmpty && !same p.hyps q.hyps
  -- the names that a value has on a way: by one of the things that are known, or by each of those of which one holds
  let namesOn (a : Path) (k : Thunk (Std.HashSet T)) (u : T) : List T :=
    let l := w.briefOf.getD u []
    if l.isEmpty then [] else
      let l := l.map fun (c, h) => (c, h.filter (!k.get.contains ·))
      let cs := (l.map (·.1)).eraseDups
      cs.filter fun c => l.any (fun (d, h) => d == c && h.isEmpty) || a.either.any fun e => e.all fun x => l.any fun (d, h) => d == c && h.all x.contains
  -- the name that stands for one value on the one and for another on the other
  let pick (u v : T) : Option T := if w.brief.isEmpty then none else
    let l := namesOn q kq v
    if l.isEmpty then none else (namesOn p kp u).reverse.find? fun c => l.contains c && !(differ_ && later c)
  -- what each of the two knows and the other does not, as one of two things of which one holds
  let extra (a b : Path) (k : Thunk (Std.HashSet T)) : List (List T) :=
    let own := ((a.hyps.map one0).eraseDups).filter (!k.get.contains ·)
    (a.either.filter (!b.either.contains ·)).foldl (fun l e => if l.length * e.length > 12 then l else l.flatMap fun x => e.map (x ++ ·)) [own]
  let both : List (List T) := if !differ_ && p.either == q.either then [] else (extra p q kq ++ extra q p kp).eraseDups
  let kept_ := !both.isEmpty && both.length ≤ 12 && both.all (!·.isEmpty)
  -- of the same value on both: the name, where it is by what will be forgotten that it stands for it
  let lost (u : T) : Option T := if !differ_ || kept_ then none else
    let l := (w.briefOf.getD u []).filter (·.1 != u)
    if l.isEmpty then none else
      let on := l.filter fun (_, h) => h.all kp.get.contains; let on' := l.filter fun (_, h) => h.all kq.get.contains
      on.reverse.findSome? fun (c, _) => if on'.any (·.1 == c) && !on.any (fun (d, h) => d == c && h.all kq.get.contains) then some c else none
  let state := match if p.world == q.world then lost p.world else pick p.world q.world with
    | some c => some (c, [(p, p.world), (q, q.world)].filterMap fun (a, x) => if x == c then none else some (known? a ++ a.need, s!"({c} = {x})"))
    | none => if p.world == q.world then some (p.world, []) else none
  let some (state, stateOwed) := state | throw "!1"
  if p.wiped != q.wiped || (w.brief.isEmpty && !same p.hyps q.hyps) || p.stack.length ≠ q.stack.length || (w.brief.isEmpty && p.objs.length ≠ q.objs.length) || p.cmpTag != q.cmpTag || (p.exact_.isSome && q.exact_.isSome && p.exact_ != q.exact_) then throw "!2"
  let mut out : Path := { p with
    vars := inOne hash p.vars q.vars, ghost := inOne (hash ·.1.text) p.ghost q.ghost, tys := inOne (hash ·.1) p.tys q.tys, signs := inOne (hash ·.1) p.signs q.signs, defs := inOne (hash ·.1) p.defs q.defs
    tags := inBoth (hash ·.1) p.tags q.tags, par := inBoth (hash ·.1) p.par q.par, bound := hull hash p.bound q.bound, sums := hull (hash ·.text) p.sums q.sums, rep := inBoth hash p.rep q.rep
    shut := inOne hash p.shut q.shut, need := []
    world := state, owed := stateOwed ++ p.owed ++ q.owed ++ (let k := known? p; p.need.map (k, ·)) ++ (let k := known? q; q.need.map (k, ·)) }
  -- the flags
  let (zp, zq) := (zeroOf p, zeroOf q)
  if p.cmp == q.cmp && p.bit == q.bit && p.exact_ == q.exact_ then out := { out with zero := if zp == zq then zp else none }
  else if zp == zq && zp.isSome then out := { out with cmp := some (if zp == some true then (.ofInt 0, .ofInt 0) else differs), bit := none, exact_ := none, zero := zp }
  else out := { out with cmp := none, bit := none, exact_ := none, zero := none }
  if (p.cmp.isSome && p.exact_.isNone && q.cmp.isSome && q.exact_.isNone) && out.cmp.isNone && flagsRead c i then throw "!3"
  let mut made : List ((Sum × Sum) × Sum) := []
  let one (out : Path) (made : List ((Sum × Sum) × Sum)) (x' y' : Sum) : R (Option (Path × List ((Sum × Sum) × Sum) × Sum)) := do
    let x := x'; let y := y'
    if x == y && !(differ_ && ((plain p x).bind fun u => lost u.text).isSome) then
      -- the same word, but each knows in its own words that the number fits: what both know is kept
      let some v := if x.k % 2 ≠ 0 && x.ts.length > 0 then x.shift? 2 else none | return some (out, made, x)
      let knows (a : Path) : Bool := [fits x, fits v, smallT v.text].any (known? a).contains
      if out.rep.contains (fits v) || out.rep.contains (fits x) || out.rep.contains (smallT v.text) || !(knows p && knows q) then return some (out, made, x)
      return some ({ out with rep := out.rep ++ [fits v], owed := out.owed ++ [(known? p ++ p.need, fits v), (known? q ++ q.need, fits v)].filter fun (h, g) => !h.contains g }, made, x)
    if let some z := made.lookup (x, y) then return some (out, made, z)
    -- an object made on one of the ways of an `if` is the value that it stands for from here on
    let sealed (a : Path) (x : Sum) : Option (Path × Sum) := match plain a x with
      | some u => some (a, u)
      | none => if w.brief.isEmpty || !((nameOf x).any fun n => (a.objs.lookup n).isSome) then none else (den w a x).toOption
    let some (p₁, u) := sealed p x | return none
    let some (q₁, v) := sealed q y | return none
    let out := { out with owed := out.owed ++ (p₁.need.drop p.need.length).map (known? p ++ p.need, ·) ++ (q₁.need.drop q.need.length).map (known? q ++ q.need, ·)
                          tys := if (nameOf u).any fun n => (out.tys.lookup n).isNone && (p₁.tys.lookup n).isSome then (u.text, tyOf p₁ u) :: out.tys else out.tys }
    -- the ways of a call that was done in place end here
    if u != v || differ_ then
      -- the value of one of its ways, where what that way asks is known
      if let some c := if u == v then lost u.text else pick u.text v.text then
        let t := if tyOf p₁ u == tyOf q₁ v then tyOf p₁ u else unknown
        if known t && !isInt t then
          if ((nameOf x).bind p.par.lookup) != some false || ((nameOf y).bind q.par.lookup) != some false then return none
        let s := Sum.name c
        let eq (x : Sum) : List (T × T) := if x.text == c then [] else [(c, s!"({c} = {x.text})")]
        let kp := known? p ++ p.need; let kq := known? q ++ q.need
        let mut o := { out with owed := out.owed ++ (eq u).map (fun (_, g) => (kp, g)) ++ (eq v).map (fun (_, g) => (kq, g)) }
        if t == intT && !o.rep.contains (fits s) then
          o := { o with rep := o.rep ++ [fits s], owed := o.owed ++ [(kp ++ (eq u).map (·.2), fits s), (kq ++ (eq v).map (·.2), fits s)] }
        let (o', z) ← word w o s t
        return some (o', ((x', y'), z) :: made, z)
    -- one of the two may have the name of a long value, where the other has it written out
    let (out, u, v) := if u == v then (out, u, v) else
      let (p', u') := shorter p u; let (q', v') := shorter q v
      if u' == v' then ({ out with defs := distinct (hash ·.1) (out.defs ++ p'.defs ++ q'.defs) }, u', v') else (out, u, v)
    if u != v then
      -- on one of the two the sum was made as of numbers: that is what `F_plus` is, of two numbers
      let plus? (v : Sum) : Option T := (nameOf v).bind fun t => if ofOp.any fun (_, n) => t.startsWith s!"(F_{n} " then (callsIn t).getLast?.bind fun (f, xs) => opFact f xs else none
      for (a, s, v) in [(p, u, v), (q, v, u)] do
        -- a written number is what a comparison leaves behind, not a sum that was made
        if s.lit?.isSome then continue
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
  let mut regs : List (String × Sum) := []
  for (r, x) in p.regs do
    if let some y := q.regs.lookup r then
      match ← one out made x y with
      | some (o, m, z) => out := o; made := m; regs := regs ++ [(r, z)]
      -- a register with two values that are not the same is as good as empty when no one reads it from here on
      | none => if live w c i r then throw s!"!4 {r}"
  let mut slots := []
  for (r, x) in p.slots do
    if let some y := q.slots.lookup r then
      match ← one out made x y with
      | some (o, m, z) => out := o; made := m; slots := slots ++ [(r, z)]
      | none => if (plain p x).isSome || (plain q y).isSome || alive r then throw s!"!5 {r}"
  let mut stack := []
  for (x, y) in p.stack.zip q.stack do
    let some (o, m, z) ← one out made x y | throw "!6"
    out := o; made := m; stack := stack ++ [z]
  let mut objs := []
  let mut gone : List T := if w.brief.isEmpty then [] else (q.objs.map (·.1)).filter fun n => (p.objs.lookup n).isNone
  for (n, t, fs) in p.objs do
    let some (t', gs) := q.objs.lookup n | if w.brief.isEmpty then throw "!7" else gone := n :: gone; continue
    if t ≠ t' || fs.length ≠ gs.length then throw "!8"
    let mut hs := []
    for (k, x) in fs do
      let some y := gs.lookup k | throw "!9"
      let some (o, m, z) ← one out made x y | throw "!10"
      out := o; made := m; hs := hs ++ [(k, z)]
    objs := objs ++ [(n, t, hs)]
  -- an object of one of the two only is forgotten where nothing names it any more
  if gone.any fun n => (regs.map (·.2) ++ slots.map (·.2) ++ stack ++ objs.flatMap fun (_, _, l) => l.map (·.2)).any fun x => x.ts.any (·.1 == n) then throw "!11"
  -- what only one of the two was asked is forgotten, and that is right only where a call in place ends
  if !w.brief.isEmpty && (differ_ || p.either != q.either) then
    if !kept_ && p.world == q.world && !made.any fun ((x, y), z) => ((plain p x).map (·.text) != (plain q y).map (·.text)) && (plain out z).any fun u => w.brief.any (·.1 == u.text) then throw "!12"
    let common := p.either.filter q.either.contains
    let last := if !kept_ then { out with either := common } else
      let text (l : List (List T)) : T := s!"({" ∨ ".intercalate (l.map fun l => if l.length == 1 then l.headD "" else s!"({" ∧ ".intercalate l})")})"
      let says := text both
      let from_ (a b : Path) : List T := (a.hyps.eraseDups.filter fun h => both.any (·.contains (one0 h))) ++ (a.either.filter (!b.either.contains ·)).map text
      { out with either := both :: common, rep := out.rep ++ [says], owed := out.owed ++ [(from_ p q, says), (from_ q p, says)] }
    return some { last with regs, slots, stack, objs, hyps := p.hyps.filter q.hyps.contains }
  return some { out with regs, slots, stack, objs }

/-! ### Which two runs may be one: asked of `join` only when nothing plain is against it -/
/-- For every line the places of the frame that are read from there on before they are written, as the bits of a number, and the places in the order of the bits. -/
def slotsLive (c : Array Line) : List String × Array Nat := Id.run do
  let mut at_ : Std.HashMap String Nat := {}; let mut names : Array String := #[]; let mut labs : Std.HashMap String Nat := {}
  for i in [0:c.size] do
    match c[i]! with
    | .ins _ a => for x in a do if x.endsWith "(%rbp)" && !at_.contains x then at_ := at_.insert x names.size; names := names.push x
    | _ => pure ()
  for l in (c.toList.filterMap fun l => match l with | .ins op a => if op.startsWith "j" then a.head? else none | _ => none).eraseDups do
    if let some j := c.findIdx? (isLab l) then labs := labs.insert l j
  let all := 2 ^ names.size - 1
  let mut m : Array Nat := mkArray (c.size + 1) 0
  m := m.set! c.size all
  for _ in [0:40] do
    let old := m
    for k in [0:c.size] do
      let i := c.size - 1 - k
      let next := m[i + 1]!
      let v := match c[i]! with
        | .ins op a =>
          if op == "ret" then 0 else if op.startsWith "j" then
            let l := a.headD ""
            let to := if halts.contains l then 0 else match labs.get? l with | some j => m[j]! | none => if op ≠ "jmp" || l.startsWith "." then all else 0
            if op == "jmp" then to else to ||| next
          else
            let used := a.foldl (fun n x => match at_.get? x with | some b => n ||| 2 ^ b | none => n) 0
            if op == "movq" && a.length == 2 && a.head? != a.getLast? then
              let into := match at_.get? (a.getLastD "") with | some b => 2 ^ b | none => 0
              let read_ := match at_.get? (a.headD "") with | some b => 2 ^ b | none => 0
              (next - (next &&& into)) ||| read_
            else next ||| used
        | _ => next
      m := m.set! i v
    if m == old then break
  return (names.toList, m)
/-- What a run knows and holds, short: a number for all that has to be the same, one for what was asked, and for each place that is still read what is in it. -/
structure Mark where
  all : UInt64
  asked : UInt64
  held : Array (UInt64 × UInt64 × Bool)
def markOf (w : World) (brief : Std.HashSet T) (regs : List String) (places : List Int) (p : Path) : Mark := Id.run do
  let one (x : Sum) : UInt64 × UInt64 × Bool := match plain p x with
    | none => if !brief.isEmpty && (nameOf x).any fun n => (p.objs.lookup n).isSome then (hash x.text, 1, true) else (hash x.text, 0, false)
    | some u => (hash x.text, hash u.text ||| 1, u.text.utf8ByteSize > 100 || brief.contains u.text || ofOp.any fun (_, n) => u.text.startsWith s!"(F_{n} ")
  let clean (h : T) := if h.endsWith " ((0 : Int)))" then h.dropRight 13 ++ " 0)" else h
  let _ := w
  let one' (t : T) : UInt64 × UInt64 × Bool := (hash t, hash t ||| 1, brief.contains t)
  return { all := mixHash (hash p.wiped) (mixHash (hash p.wiped) (mixHash (hash p.stack.length) (mixHash (hash p.cmpTag) ((if brief.isEmpty then p.objs else []).foldl (fun n (a, t, fs) => n + mixHash (hash a) (mixHash (hash t) (hash fs.length))) 0))))
           asked := p.hyps.eraseDups.foldl (fun n h => n + hash (clean h)) 0
           held := (one' p.world :: (places.map fun k => match p.slots.lookup k with | some x => one x | none => (0, 1, true)) ++ (regs.map fun k => match p.regs.lookup k with | some x => one x | none => (0, 1, true)) ++ p.stack.map one ++
             (if p.objs.isEmpty || !brief.isEmpty then [] else ((p.objs.toArray.qsort fun a b => a.1 < b.1).toList.flatMap fun (o : T × String × List (Int × Sum)) => (o.2.2.toArray.qsort fun a b => a.1 < b.1).toList.map fun (f : Int × Sum) => one f.2))).toArray }
/-- Whether two runs are plainly not one. -/
def apart (brief : Bool) (a b : Mark) : Bool :=
  a.all != b.all || (!brief && a.asked != b.asked) || (Id.run do
    for i in [0:min a.held.size b.held.size] do
      let (x, u, s) := a.held[i]!; let (y, v, t) := b.held[i]!
      if x != y && !(x == 0 || y == 0) && (u == 0 || v == 0 || (u != v && !s && !t)) then return true
    return false)

/-- Of the last two of many ways that are at one line: where they are not alike. For who looks for a mistake in this file. -/
def unlike (p₀ : Path) (regs : List String) (places : List Int) (l : List Path) : String :=
  match l.reverse with
  | p :: q :: _ =>
    let show_ (a : Path) (x : Option Sum) : String := match x with | some x => s!"{x.text.take 40} ~ {(((plain a x).map (·.text)).getD "-").take 90}#{hash (((plain a x).map (·.text)).getD "-") % 1000}" | none => "nothing"
    let one (n : String) (x y : Option Sum) : List String := if x == y then [] else [s!"{n}: {show_ p x} | {show_ q y}"]
    let _ := p₀
    s!" WORLDS {p.world == q.world} {(p.world.take 100)} | {q.world.take 100} ASKED {(p.hyps.filter (!q.hyps.contains ·)).map fun h => s!"{h.take 60}..{h.takeRight 30}"} | {(q.hyps.filter (!p.hyps.contains ·)).map fun h => s!"{h.take 60}..{h.takeRight 30}"} HELD {(places.flatMap fun k => one s!"{k}" (p.slots.lookup k) (q.slots.lookup k)) ++ regs.flatMap (fun k => one k (p.regs.lookup k) (q.regs.lookup k)) ++ (p.stack.zip q.stack).flatMap fun (x, y) => one "stack" (some x) (some y)}"
  | _ => ""

/-- Every path through the function; runs that come to the same line with the same values go on as one. -/
def follow (w : World) (f : Fun) (c : Array Line) (p : Path) : R (List (Path × Sum)) := do
  -- the lines that are jumped back to
  -- the lines that can be come to: what stood for a call written in place is still there, behind the function
  let comes : Std.HashSet Nat := Id.run do
    let mut on : Std.HashSet Nat := {}; let mut todo := [0]
    while !todo.isEmpty do
      let i := todo.headD 0; todo := todo.tail
      if on.contains i || i ≥ c.size then continue
      on := on.insert i
      match c[i]? with
      | some (Line.ins op a) =>
        if op.startsWith "j" || op == "#isbuf" then if let some j := c.findIdx? (isLab (a.headD "")) then todo := j :: todo
        if op != "jmp" && op != "ret" then todo := (i + 1) :: todo
      | _ => todo := (i + 1) :: todo
    return on
  let heads : List Nat := ((List.range c.size).filter comes.contains).filterMap fun i => match c[i]? with
    | some (Line.ins op a) => if op.startsWith "j" then (c.findIdx? (isLab (a.headD ""))).bind fun j => if j ≤ i then some j else none else none
    | _ => none
  let (places, liveAt) := slotsLive c
  let places := places.map fun s => ((s.dropRight 6).toInt?).getD 0
  let briefs : Std.HashSet T := w.brief.foldl (fun m (c, _, vs) => vs.foldl (fun m (_, v) => m.insert v) (m.insert c)) {}
  let waysOf : Std.HashMap T (List (List T)) := w.brief.foldl (fun m (c, _, vs) => m.insert c (vs.map fun (h, _) => h.map one0)) {}
  let mut stuck : Array String := #[]; let mut whys : Std.HashMap String Nat := {}; let mut tried := 0; let mut put_ := 0
  let mut aside : Std.HashSet (List T × T) := {}; let mut log : List (Path × Sum) := []
  let mut seen : List (Nat × Path) := []
  let mut todo : List (Nat × Path) := [(0, p)]; let mut out := []; let mut n := 0
  while !todo.isEmpty do
    -- the one that is behind goes first
    let i := todo.foldl (fun m (i, _) => min m i) c.size
    let (here, rest) := todo.partition (·.1 == i)
    -- the general way: which look at a buffer or a number went wrong before it is forgotten, so that all the ways to it are one
    let here := match c[i]? with
      | some (.lab l) => if l.startsWith ".Lgen_" then here.map fun ((j, q) : Nat × Path) => (j, { q with hyps := q.hyps.filter fun h => (h.splitOn "(F_isbuf ").length < 2 }) else here
      | _ => here
    let mut ps : List Path := []
    if !(match c[i]? with | some (.lab _) => true | _ => false) then ps := here.map (·.2)
    else if (here : List (Nat × Path)).length < 2 then ps := here.map (·.2)
    else
      let now := liveAt[i]!
      let read_ := (places.zip (List.range places.length)).filterMap fun (k, b) => if now &&& 2 ^ b != 0 then some k else none
      -- a value of which one of the ways is still on its way to a line further on has not come together here
      let pending : List (Thunk (Std.HashSet T)) := if w.brief.isEmpty then [] else rest.map fun (_, q) => (Thunk.mk fun _ => (known? q).foldl (fun (m : Std.HashSet T) h => m.insert (one0 h)) {})
      let later (c : T) : Bool := (waysOf.getD c []).any fun h => pending.any fun k => h.all k.get.contains
      let regs := ["rax", "rbx", "rcx", "rdx", "rsi", "rdi", "r8", "r9", "r10", "r11", "r12", "r13", "r14", "r15"].filter (live w c i)
      let alive (k : Int) : Bool := read_.contains k
      let mut qs : Array (Path × Mark) := #[]; let mut nots : List String := []
      for (_, q) in here do
        let mut m := markOf w briefs regs read_ q; let mut q := q
        let mut found := false
        -- two that became one by an `if` are held against the others again, from the first on
        for _ in [0:qs.size + 1] do
         found := false
         for k in [0:qs.size] do
           let some (p, a) := qs[k]? | break
           if apart (!w.brief.isEmpty) a m then continue
           tried := tried + 1
           if LumeAsm.isOver tried then throw s!"more ways through the code than are followed ({qs.size} at line {i} of {c.size}; {whys.toList}; STUCK {stuck.toList} held together {tried} times, one {put_} times)"
           let r : String ⊕ Path ← fun n => match join w c i alive later p q n with
             | .error e => if e.startsWith "!" then .ok (_root_.Sum.inl e, n) else .error e
             | .ok (r, m) => .ok ((match r with | some r => _root_.Sum.inr r | none => _root_.Sum.inl "!"), m)
           if let .inl e := r then nots := e :: nots; whys := whys.insert e ((whys.getD e 0) + 1)
           if let .inr r := r then
             put_ := put_ + 1
             -- what was claimed so far is put aside, once, and is not carried on
             let new := r.owed.filter fun x => !aside.contains x
             let r' := { r with owed := [] }
             if !new.isEmpty then
               aside := new.foldl (·.insert ·) aside
               log := ({ r with owed := new }, .name "no way") :: log
             found := true
             if w.brief.isEmpty then qs := qs.setD k (r', markOf w briefs regs read_ r') else
               qs := (qs.toList.take k ++ qs.toList.drop (k + 1)).toArray; q := r'; m := markOf w briefs regs read_ r'
             break
         if !found || w.brief.isEmpty then break
        if !w.brief.isEmpty then found := false
        if !found then qs := qs.push (q, m)
        if qs.size > 400 * w.wide || qs.size % 32 == 0 && LumeAsm.isOver qs.size then throw s!"more ways through the code than are followed ({qs.size} at line {i}; {whys.toList};{unlike p regs read_ (qs.toList.map (·.1))} held together {tried} times, one {put_} times)"
      if qs.size > 1 && w.brief.any (fun (c, _, _) => c.startsWith "(F_if") then stuck := (if stuck.size < 30 then stuck else (stuck.toList.eraseIdx 26).toArray).push s!"\n@{i}:{here.length}>{qs.size} {(nots.eraseDups).take 6} {(unlike p regs read_ (qs.toList.map (·.1))).take 1500}"
      ps := qs.toList.map (·.1)
    todo := rest
    if ps.length > 400 * w.wide then throw s!"more ways through the code than are followed ({ps.length} at line {i} of {c.size}; held together {tried} times, one {put_} times)"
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
      if n > (40 * c.size + 80000) * w.wide || LumeAsm.isOver n then throw s!"more ways through the code than are followed ({n} steps, {ps.length} at line {i} of {c.size}; held together {tried} times, one {put_} times)"
      let (more, done_) ← fun k => match step w f c seen i p k with
        | .error e => .error s!"{e} ({match c[i]? with | some (.ins o a) => s!"{o} {", ".intercalate a}" | _ => ""}, line {i})"
        | r => r
      -- a way whose own facts are against each other is no way
      let no (q : Path) : Bool := (q.hyps.length ≠ p.hyps.length || q.rep.length ≠ p.rep.length) && against (q.hyps.drop p.hyps.length ++ (q.rep.filter fun h => !p.rep.contains h)) (known? q)
      let (none_, more) := more.partition fun (_, q) => no q
      -- what was claimed on the way to it has to be proven all the same, from what was known before
      if !none_.isEmpty && !(p.need.isEmpty && p.owed.isEmpty) then out := (p, .name "no way") :: out
      -- and on the way to where the code stops
      if more.isEmpty && none_.isEmpty && done_.isEmpty && !(p.need.isEmpty && p.owed.isEmpty) then out := (p, .name "no way") :: out
      out := done_ ++ out
      if more.any fun (_, q) => q.rep.length > p.rep.length && (q.rep.getLast?.getD "").length > 60000 then throw "a value too long to write"
      todo := more ++ todo
    if out.length > 3000 * w.wide || todo.length > 3000 * w.wide then throw s!"more than 3000 paths ({out.length} and {todo.length}, line {i} of {c.size}; held together {tried} times, one {put_} times)"
  return out.reverse ++ log.reverse

end LumeData
