/-
  formal/lean/LumeLang.lean: the core of the language with functions that call themselves, records, enums, `match` and lists.

  `lean formal/lean/LumeLang.lean`: silence but for the axioms at the end means that every proof was accepted.

  LumeCore.lean has numbers, texts, `let`, `if`, move, verify and effects, and no function. This file is the next piece, on its
  own calculus. A record is made of pairs and an enum of two-way choices, so one parameter stands for many and two cases for any
  number. A program may run for ever, so it runs with fuel: `more` says that the fuel ended, and more of it never changes an answer.

  It is a model written by hand. It is not made from the compiler, and no proof here ties it to the code of lumec.
  Not in it: text, floats, closures, effects, overflow (numbers are integers without limit), memory, tasks.
-/
namespace LumeLang

inductive Ty where
  | int | bool
  | list (t : Ty)
  | pair (a b : Ty)
  | either (a b : Ty)
  deriving DecidableEq, Repr

inductive Exp where
  | num (n : Int)
  | tru (b : Bool)
  | var (i : Nat)
  | add (a b : Exp) | sub (a b : Exp) | mul (a b : Exp)
  | div (a b : Exp)
  | eq (a b : Exp) | lt (a b : Exp)
  | ite (c a b : Exp)
  | let_ (e b : Exp)
  | nil | cons (h t : Exp)
  /-- `match l { Nil => n, Cons(h, t) => c }`: in `c` the name 0 is the head and 1 the tail -/
  | matchL (l n c : Exp)
  | pair (a b : Exp) | fst (e : Exp) | snd (e : Exp)
  | left (e : Exp) | right (e : Exp)
  /-- `match e { Left(x) => a, Right(x) => b }` -/
  | matchE (e a b : Exp)
  | call (f : Nat) (e : Exp)
  deriving Repr

inductive Val where
  | num (n : Int)
  | tru (b : Bool)
  | nil | cons (h t : Val)
  | pair (a b : Val)
  | left (v : Val) | right (v : Val)
  deriving Repr, DecidableEq

/-- What a run ends in. -/
inductive Res where
  | val (v : Val)
  /-- the fuel ended -/
  | more
  /-- a trap the language defines: division by zero -/
  | trap
  /-- a `requires` that does not hold: the caller is wrong -/
  | refused
  /-- an `ensures` that does not hold: the function is wrong -/
  | broken
  /-- a state that has no meaning, as a head taken of a number -/
  | wrong
  deriving Repr, DecidableEq

def Res.bind (r : Res) (k : Val → Res) : Res :=
  match r with
  | .val v => k v
  | r => r

/-- A function: its parameter is the name 0 in the body and in `requires`; in `ensures` 0 is the result and 1 the parameter. -/
structure Fn where
  param : Ty
  ret : Ty
  body : Exp
  req : Exp
  ens : Exp

def num2 (k : Int → Int → Res) : Val → Val → Res
  | .num a, .num b => k a b
  | _, _ => .wrong
def cond (yes no : Res) : Val → Res
  | .tru true => yes
  | .tru false => no
  | _ => .wrong

/-- `chk` says whether the contracts are checked while the program runs. -/
def eval (chk : Bool) (P : List Fn) : Nat → List Val → Exp → Res
  | 0, _, _ => .more
  | n + 1, env, e =>
    let ev := eval chk P n
    match e with
    | .num k => .val (.num k)
    | .tru b => .val (.tru b)
    | .var i => match env[i]? with | some v => .val v | none => .wrong
    | .add a b => (ev env a).bind fun x => (ev env b).bind fun y => num2 (fun p q => .val (.num (p + q))) x y
    | .sub a b => (ev env a).bind fun x => (ev env b).bind fun y => num2 (fun p q => .val (.num (p - q))) x y
    | .mul a b => (ev env a).bind fun x => (ev env b).bind fun y => num2 (fun p q => .val (.num (p * q))) x y
    | .div a b => (ev env a).bind fun x => (ev env b).bind fun y =>
        num2 (fun p q => if q = 0 then .trap else .val (.num (Int.tdiv p q))) x y
    | .eq a b => (ev env a).bind fun x => (ev env b).bind fun y => num2 (fun p q => .val (.tru (decide (p = q)))) x y
    | .lt a b => (ev env a).bind fun x => (ev env b).bind fun y => num2 (fun p q => .val (.tru (decide (p < q)))) x y
    | .ite c a b => (ev env c).bind (cond (ev env a) (ev env b))
    | .let_ a b => (ev env a).bind fun v => ev (v :: env) b
    | .nil => .val .nil
    | .cons h t => (ev env h).bind fun x => (ev env t).bind fun y => .val (.cons x y)
    | .matchL l a c => (ev env l).bind fun
        | .nil => ev env a
        | .cons h t => ev (h :: t :: env) c
        | _ => .wrong
    | .pair a b => (ev env a).bind fun x => (ev env b).bind fun y => .val (.pair x y)
    | .fst a => (ev env a).bind fun | .pair x _ => .val x | _ => .wrong
    | .snd a => (ev env a).bind fun | .pair _ y => .val y | _ => .wrong
    | .left a => (ev env a).bind fun x => .val (.left x)
    | .right a => (ev env a).bind fun x => .val (.right x)
    | .matchE a l r => (ev env a).bind fun
        | .left x => ev (x :: env) l
        | .right x => ev (x :: env) r
        | _ => .wrong
    | .call f a => (ev env a).bind fun x =>
        match P[f]? with
        | none => .wrong
        | some fn =>
          if chk then
            (ev [x] fn.req).bind (cond
              ((ev [x] fn.body).bind fun r => (ev [r, x] fn.ens).bind (cond (.val r) .broken))
              .refused)
          else ev [x] fn.body

/-! ## Types -/
inductive Has (P : List Fn) : List Ty → Exp → Ty → Prop where
  | num : Has P G (.num n) .int
  | tru : Has P G (.tru b) .bool
  | var : G[i]? = some t → Has P G (.var i) t
  | add : Has P G a .int → Has P G b .int → Has P G (.add a b) .int
  | sub : Has P G a .int → Has P G b .int → Has P G (.sub a b) .int
  | mul : Has P G a .int → Has P G b .int → Has P G (.mul a b) .int
  | div : Has P G a .int → Has P G b .int → Has P G (.div a b) .int
  | eq : Has P G a .int → Has P G b .int → Has P G (.eq a b) .bool
  | lt : Has P G a .int → Has P G b .int → Has P G (.lt a b) .bool
  | ite : Has P G c .bool → Has P G a t → Has P G b t → Has P G (.ite c a b) t
  | let_ : Has P G a s → Has P (s :: G) b t → Has P G (.let_ a b) t
  | nil : Has P G .nil (.list t)
  | cons : Has P G h t → Has P G l (.list t) → Has P G (.cons h l) (.list t)
  | matchL : Has P G l (.list s) → Has P G a t → Has P (s :: .list s :: G) c t → Has P G (.matchL l a c) t
  | pair : Has P G a s → Has P G b t → Has P G (.pair a b) (.pair s t)
  | fst : Has P G a (.pair s t) → Has P G (.fst a) s
  | snd : Has P G a (.pair s t) → Has P G (.snd a) t
  | left : Has P G a s → Has P G (.left a) (.either s t)
  | right : Has P G a t → Has P G (.right a) (.either s t)
  | matchE : Has P G a (.either s u) → Has P (s :: G) l t → Has P (u :: G) r t → Has P G (.matchE a l r) t
  | call : P[f]? = some fn → Has P G a fn.param → Has P G (.call f a) fn.ret

/-- Every function of the program has the type it states, whatever it calls, itself among them. -/
def Good (P : List Fn) : Prop := ∀ (f : Nat) (fn : Fn), P[f]? = some fn →
  Has P [fn.param] fn.body fn.ret ∧ Has P [fn.param] fn.req .bool ∧ Has P [fn.ret, fn.param] fn.ens .bool

inductive Is : Val → Ty → Prop where
  | num : Is (.num n) .int
  | tru : Is (.tru b) .bool
  | nil : Is .nil (.list t)
  | cons : Is h t → Is l (.list t) → Is (.cons h l) (.list t)
  | pair : Is a s → Is b t → Is (.pair a b) (.pair s t)
  | left : Is a s → Is (.left a) (.either s t)
  | right : Is a t → Is (.right a) (.either s t)

def IsEnv (env : List Val) (G : List Ty) : Prop := ∀ (i : Nat) (t : Ty), G[i]? = some t → ∃ v, env[i]? = some v ∧ Is v t

theorem IsEnv.cons (hv : Is v t) (h : IsEnv env G) : IsEnv (v :: env) (t :: G) := by
  intro i s hi
  cases i with
  | zero => simp at hi; subst hi; exact ⟨v, by simp, hv⟩
  | succ i => simp at hi; simpa using h i s hi

/-- An answer of the type, or an end the language defines. -/
def Fine (r : Res) (t : Ty) : Prop := r ≠ .wrong ∧ ∀ v, r = .val v → Is v t

theorem Fine.val (h : Is v t) : Fine (.val v) t := ⟨by simp, fun _ e => by cases e; exact h⟩
theorem Fine.bind {r : Res} (h : Fine r s) (hk : ∀ v, Is v s → Fine (k v) t) : Fine (r.bind k) t := by
  cases r with
  | val v => exact hk v (h.2 v rfl)
  | wrong => exact absurd rfl h.1
  | _ => exact ⟨by simp [Res.bind], fun _ e => by simp [Res.bind] at e⟩

/-- **A program that the types accept never reaches a state without meaning**, with contracts checked or not, however long it runs. -/
theorem types_are_sound (good : Good P) (chk : Bool) :
    ∀ (n : Nat) (env : List Val) (G : List Ty) (e : Exp) (t : Ty), Has P G e t → IsEnv env G → Fine (eval chk P n env e) t := by
  intro n
  induction n with
  | zero => intro env G e t _ _; exact ⟨by simp [eval], fun _ h => by simp [eval] at h⟩
  | succ n ih =>
    intro env G e t h hE
    have one : ∀ {v s}, Is v s → IsEnv [v] [s] := fun hv => IsEnv.cons hv (fun i t h => by simp at h)
    cases h with
    | num => exact .val .num
    | tru => exact .val .tru
    | var hi => obtain ⟨v, e, hv⟩ := hE _ _ hi; simp only [eval, e]; exact .val hv
    | add ha hb | sub ha hb | mul ha hb =>
      refine (ih _ _ _ _ ha hE).bind fun x hx => (ih _ _ _ _ hb hE).bind fun y hy => ?_
      cases hx; cases hy; exact .val .num
    | div ha hb =>
      refine (ih _ _ _ _ ha hE).bind fun x hx => (ih _ _ _ _ hb hE).bind fun y hy => ?_
      cases hx; cases hy; simp only [num2]
      split
      · exact ⟨by simp, fun _ h => by simp at h⟩
      · exact .val .num
    | eq ha hb | lt ha hb =>
      refine (ih _ _ _ _ ha hE).bind fun x hx => (ih _ _ _ _ hb hE).bind fun y hy => ?_
      cases hx; cases hy; exact .val .tru
    | ite hc ha hb =>
      refine (ih _ _ _ _ hc hE).bind fun x hx => ?_
      cases hx with | @tru b => cases b; exact ih _ _ _ _ hb hE; exact ih _ _ _ _ ha hE
    | let_ ha hb => exact (ih _ _ _ _ ha hE).bind fun x hx => ih _ _ _ _ hb (hE.cons hx)
    | nil => exact .val .nil
    | cons hh ht => exact (ih _ _ _ _ hh hE).bind fun x hx => (ih _ _ _ _ ht hE).bind fun y hy => .val (.cons hx hy)
    | matchL hl ha hc =>
      refine (ih _ _ _ _ hl hE).bind fun x hx => ?_
      cases hx with
      | nil => exact ih _ _ _ _ ha hE
      | cons h1 h2 => exact ih _ _ _ _ hc ((hE.cons h2).cons h1)
    | pair ha hb => exact (ih _ _ _ _ ha hE).bind fun x hx => (ih _ _ _ _ hb hE).bind fun y hy => .val (.pair hx hy)
    | fst ha => refine (ih _ _ _ _ ha hE).bind fun x hx => ?_; cases hx with | pair h1 h2 => exact .val h1
    | snd ha => refine (ih _ _ _ _ ha hE).bind fun x hx => ?_; cases hx with | pair h1 h2 => exact .val h2
    | left ha => exact (ih _ _ _ _ ha hE).bind fun x hx => .val (.left hx)
    | right ha => exact (ih _ _ _ _ ha hE).bind fun x hx => .val (.right hx)
    | matchE ha hl hr =>
      refine (ih _ _ _ _ ha hE).bind fun x hx => ?_
      cases hx with
      | left h => exact ih _ _ _ _ hl (hE.cons h)
      | right h => exact ih _ _ _ _ hr (hE.cons h)
    | @call f fn _ a hf ha =>
      refine (ih _ _ _ _ ha hE).bind fun x hx => ?_
      obtain ⟨hb, hq, hs⟩ := good f fn hf
      simp only [hf]
      cases chk with
      | false => exact ih _ _ _ _ hb (one hx)
      | true =>
        refine (ih _ _ _ _ hq (one hx)).bind fun q hq => ?_
        cases hq with
        | @tru b =>
          cases b with
          | false => exact ⟨by simp [cond], fun _ h => by simp [cond] at h⟩
          | true =>
            refine (ih _ _ _ _ hb (one hx)).bind fun r hr => (ih _ _ _ _ hs ((one hx).cons hr)).bind fun c hc => ?_
            cases hc with
            | @tru b => cases b; exact ⟨by simp [cond], fun _ h => by simp [cond] at h⟩; exact .val hr

/-! ## Fuel -/
theorem bind_keeps {r r' : Res} {k k' : Val → Res} (hr : r ≠ .more → r' = r) (hk : ∀ v, k v ≠ .more → k' v = k v) :
    r.bind k ≠ .more → r'.bind k' = r.bind k := by
  intro h
  have : r ≠ .more := fun e => h (by rw [e]; rfl)
  rw [hr this]
  cases r with
  | val v => exact hk v h
  | _ => rfl

theorem cond_keeps {a a' b b' : Res} (ha : a ≠ .more → a' = a) (hb : b ≠ .more → b' = b) (v : Val) :
    cond a b v ≠ .more → cond a' b' v = cond a b v := by
  intro h
  match v with
  | .tru true => exact ha h
  | .tru false => exact hb h
  | .num _ | .nil | .cons _ _ | .pair _ _ | .left _ | .right _ => rfl

/-- **More fuel never changes an answer**: a program has one answer at most. -/
theorem fuel_step (chk : Bool) (P : List Fn) :
    ∀ (n : Nat) (env : List Val) (e : Exp), eval chk P n env e ≠ .more → eval chk P (n + 1) env e = eval chk P n env e := by
  intro n
  induction n with
  | zero => intro env e h; exact absurd rfl h
  | succ n ih =>
    intro env e
    cases e with
    | num | tru | nil => intro _; rfl
    | var => intro _; rfl
    | add a b | sub a b | mul a b | div a b | eq a b | lt a b =>
      exact bind_keeps (ih env a) fun x => bind_keeps (ih env b) fun y _ => rfl
    | ite c a b => exact bind_keeps (ih env c) (cond_keeps (ih env a) (ih env b))
    | let_ a b => exact bind_keeps (ih env a) fun v => ih _ b
    | cons a b | pair a b => exact bind_keeps (ih env a) fun x => bind_keeps (ih env b) fun y _ => rfl
    | matchL l a c =>
      refine bind_keeps (ih env l) fun v => ?_
      cases v with
      | nil => exact ih _ a
      | cons h t => exact ih _ c
      | _ => intro _; rfl
    | fst a | snd a | left a | right a => exact bind_keeps (ih env a) fun v _ => rfl
    | matchE a l r =>
      refine bind_keeps (ih env a) fun v => ?_
      cases v with
      | left x => exact ih _ l
      | right x => exact ih _ r
      | _ => intro _; rfl
    | call f a =>
      refine bind_keeps (ih env a) fun x => ?_
      dsimp only
      cases P[f]? with
      | none => intro _; rfl
      | some fn =>
        cases chk with
        | false => exact ih _ _
        | true =>
          exact bind_keeps (ih _ _) (cond_keeps
            (bind_keeps (ih _ _) fun r => bind_keeps (ih _ _) fun c _ => rfl) fun _ => rfl)

theorem fuel_more (h : eval chk P n env e ≠ .more) : ∀ k, eval chk P (n + k) env e = eval chk P n env e
  | 0 => rfl
  | k + 1 => by
    have ih := fuel_more h k
    rw [← Nat.add_assoc, fuel_step chk P (n + k) env e (by rw [ih]; exact h), ih]

theorem one_answer (hn : eval chk P n env e = .val v) (hm : eval chk P m env e = .val w) : v = w := by
  have a := fuel_more (n := n) (by rw [hn]; simp) m
  have b := fuel_more (n := m) (by rw [hm]; simp) n
  rw [Nat.add_comm, b, hm, hn] at a
  cases a; rfl

/-! ## Contracts -/
theorem bind_val {r : Res} (h : r.bind k = .val v) : ∃ x, r = .val x ∧ k x = .val v := by
  cases r with
  | val x => exact ⟨x, rfl, h⟩
  | _ => simp [Res.bind] at h

theorem cond_val (h : cond a b x = .val v) : (x = .tru true ∧ a = .val v) ∨ (x = .tru false ∧ b = .val v) := by
  match x, h with
  | .tru true, h => exact .inl ⟨rfl, h⟩
  | .tru false, h => exact .inr ⟨rfl, h⟩

/-- **The checks may go**: a run that ends with its contracts checked ends in the same value without them. -/
theorem checks_may_go (P : List Fn) :
    ∀ (n : Nat) (env : List Val) (e : Exp) (v : Val), eval true P n env e = .val v → eval false P n env e = .val v := by
  intro n
  induction n with
  | zero => intro env e v h; simp [eval] at h
  | succ n ih =>
    intro env e v h
    cases e with
    | num | tru | nil => exact h
    | var => exact h
    | add a b | sub a b | mul a b | div a b | eq a b | lt a b | cons a b | pair a b =>
      obtain ⟨x, hx, h⟩ := bind_val h; obtain ⟨y, hy, h⟩ := bind_val h
      simp only [eval, ih _ _ _ hx, ih _ _ _ hy, Res.bind]; exact h
    | ite c a b =>
      obtain ⟨x, hx, h⟩ := bind_val h
      simp only [eval, ih _ _ _ hx, Res.bind]
      rcases cond_val h with ⟨rfl, h⟩ | ⟨rfl, h⟩
      · exact ih _ _ _ h
      · exact ih _ _ _ h
    | let_ a b =>
      obtain ⟨x, hx, h⟩ := bind_val h
      simp only [eval, ih _ _ _ hx, Res.bind]; exact ih _ _ _ h
    | matchL l a c =>
      obtain ⟨x, hx, h⟩ := bind_val h
      simp only [eval, ih _ _ _ hx, Res.bind]
      cases x with
      | nil => exact ih _ _ _ h
      | cons p q => exact ih _ _ _ h
      | _ => simp at h
    | fst a | snd a | left a | right a =>
      obtain ⟨x, hx, h⟩ := bind_val h
      simp only [eval, ih _ _ _ hx, Res.bind]; exact h
    | matchE a l r =>
      obtain ⟨x, hx, h⟩ := bind_val h
      simp only [eval, ih _ _ _ hx, Res.bind]
      cases x with
      | left p => exact ih _ _ _ h
      | right p => exact ih _ _ _ h
      | _ => simp at h
    | call f a =>
      obtain ⟨x, hx, h⟩ := bind_val h
      simp only [eval, ih _ _ _ hx, Res.bind]
      cases hf : P[f]? with
      | none => simp [hf] at h
      | some fn =>
        simp only [hf, if_true] at h
        obtain ⟨q, _, h⟩ := bind_val h
        rcases cond_val h with ⟨_, h⟩ | ⟨_, h⟩
        · obtain ⟨r, hr, h⟩ := bind_val h
          obtain ⟨c, _, h⟩ := bind_val h
          rcases cond_val h with ⟨_, h⟩ | ⟨_, h⟩
          · cases h; simpa using ih _ _ _ hr
          · cases h
        · cases h

/-- What the prover has to show of every function: where `requires` holds and the body ends, `ensures` is not false. -/
def Proven (P : List Fn) : Prop := ∀ (f : Nat) (fn : Fn), P[f]? = some fn → ∀ (n : Nat) (x r : Val),
  eval true P n [x] fn.req = .val (.tru true) → eval true P n [x] fn.body = .val r → eval true P n [r, x] fn.ens ≠ .val (.tru false)

theorem bind_whole {r : Res} (hr : r ≠ .broken) (hk : ∀ v, r = .val v → k v ≠ .broken) : r.bind k ≠ .broken := by
  cases r with
  | val v => exact hk v rfl
  | broken => exact absurd rfl hr
  | _ => simp [Res.bind]

/-- **A proven program never breaks an `ensures`**, in any call, however deep. -/
theorem proven_never_breaks (proven : Proven P) :
    ∀ (n : Nat) (env : List Val) (e : Exp), eval true P n env e ≠ .broken := by
  intro n
  induction n with
  | zero => intro env e; simp [eval]
  | succ n ih =>
    intro env e
    have n2 : ∀ {k : Int → Int → Res} (x y : Val), (∀ a b, k a b ≠ .broken) → num2 k x y ≠ .broken := by
      intro k x y hk; cases x <;> cases y <;> simp [num2, hk]
    cases e with
    | num | tru | nil => simp [eval]
    | var i => simp only [eval]; split <;> simp
    | add a b | sub a b | mul a b | eq a b | lt a b =>
      exact bind_whole (ih _ _) fun x _ => bind_whole (ih _ _) fun y _ => n2 x y fun _ _ => by simp
    | div a b =>
      exact bind_whole (ih _ _) fun x _ => bind_whole (ih _ _) fun y _ => n2 x y fun _ _ => by split <;> simp
    | ite c a b =>
      refine bind_whole (ih _ _) fun x _ => ?_
      match x with
      | .tru true => exact ih _ _
      | .tru false => exact ih _ _
      | .num _ | .nil | .cons _ _ | .pair _ _ | .left _ | .right _ => simp [cond]
    | let_ a b => exact bind_whole (ih _ _) fun x _ => ih _ _
    | cons a b | pair a b => exact bind_whole (ih _ _) fun x _ => bind_whole (ih _ _) fun y _ => by simp
    | matchL l a c =>
      refine bind_whole (ih _ _) fun x _ => ?_
      cases x with
      | nil => exact ih _ _
      | cons p q => exact ih _ _
      | _ => simp
    | fst a | snd a => refine bind_whole (ih _ _) fun x _ => ?_; cases x <;> simp
    | left a | right a => exact bind_whole (ih _ _) fun x _ => by simp
    | matchE a l r =>
      refine bind_whole (ih _ _) fun x _ => ?_
      cases x with
      | left p => exact ih _ _
      | right p => exact ih _ _
      | _ => simp
    | call f a =>
      refine bind_whole (ih _ _) fun x _ => ?_
      cases hf : P[f]? with
      | none => simp
      | some fn =>
        simp only [if_true]
        refine bind_whole (ih _ _) fun q hq => ?_
        match q, hq with
        | .tru true, hq =>
          refine bind_whole (ih _ _) fun r hr => bind_whole (ih _ _) fun c hc => ?_
          match c, hc with
          | .tru true, _ => simp [cond]
          | .tru false, hc => exact absurd hc (proven f fn hf n x r hq hr)
          | .num _, _ | .nil, _ | .cons _ _, _ | .pair _ _, _ | .left _, _ | .right _, _ => simp [cond]
        | .tru false, _ => simp [cond]
        | .num _, _ | .nil, _ | .cons _ _, _ | .pair _ _, _ | .left _, _ | .right _, _ => simp [cond]

/-! ## A program, so that the model is seen to run: `len`, with `ensures result >= 0` -/
def len : Fn where
  param := .list .int
  ret := .int
  body := .matchL (.var 0) (.num 0) (.add (.num 1) (.call 0 (.var 1)))
  req := .tru true
  ens := .lt (.num (-1)) (.var 0)
def three : Exp := .cons (.num 7) (.cons (.num 8) (.cons (.num 9) .nil))

example : eval true [len] 20 [] (.call 0 three) = .val (.num 3) := by decide
example : eval false [len] 20 [] (.call 0 three) = .val (.num 3) := by decide
example : eval true [{ len with ens := .lt (.num 0) (.var 0) }] 20 [] (.call 0 .nil) = .broken := by decide
example : eval true [{ len with req := .tru false }] 20 [] (.call 0 .nil) = .refused := by decide
theorem len_good : Good [len] := by
  intro f fn h
  match f, h with
  | 0, h =>
    simp at h; subst h
    exact ⟨.matchL (.var rfl) .num (.add .num (.call (fn := len) rfl (.var rfl))), .tru, .lt .num (.var rfl)⟩
  | f + 1, h => simp at h

end LumeLang

#print axioms LumeLang.types_are_sound
#print axioms LumeLang.fuel_step
#print axioms LumeLang.one_answer
#print axioms LumeLang.checks_may_go
#print axioms LumeLang.proven_never_breaks
#print axioms LumeLang.len_good
