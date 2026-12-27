/-
  formal/lean/LumeLang.lean: the core of the language with functions that call themselves, records, enums, `match` and lists.

  `lean formal/lean/LumeLang.lean`: silence but for the axioms at the end means that every proof was accepted.

  LumeCore.lean has numbers, texts, `let`, `if`, move, verify and effects, and no function. This file is the next piece, on its
  own calculus. A record is made of pairs and an enum of two-way choices, so one parameter stands for many and two cases for any
  number. A program may run for ever, so it runs with fuel: `more` says that the fuel ended, and more of it never changes an answer.

  It is a model written by hand. It is not made from the compiler, and no proof here ties it to the code of lumec.
  Numbers are of 64 bits and trap when they do not fit, as in Lume. Text, functions as values and floats are in it. What a float operation answers and
  what the outside world answers are parameters (`World`): the theorems hold for every one of them, the one of the machine among them.
  Memory is in LumeMem.lean and tasks in LumeTasks.lean. LumeRun.lean runs the same programs in this model and in Lume, and compares.
-/
namespace LumeLang

inductive Ty where
  | int | bool
  | list (t : Ty)
  | pair (a b : Ty)
  | either (a b : Ty)
  | text | flt
  | fn (a b : Ty)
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
  | str (s : String) | cat (a b : Exp) | size (e : Exp) | same (a b : Exp)
  | flt (b : UInt64)
  /-- an operation on floats, by its number: `+ - * /` -/
  | fop (o : Fin 4) (a b : Exp)
  | fless (a b : Exp)
  /-- a function as a value: in `b` the name 0 is what it is given -/
  | lam (a : Ty) (b : Exp) | app (f e : Exp)
  /-- a question to the world outside: an effect -/
  | ask (i : Nat)
  deriving Repr

inductive Val where
  | num (n : Int)
  | tru (b : Bool)
  | nil | cons (h t : Val)
  | pair (a b : Val)
  | left (v : Val) | right (v : Val)
  | str (s : String) | flt (b : UInt64)
  | clo (env : List Val) (b : Exp)

/-- What a run ends in. -/
inductive Res where
  | val (v : Val)
  /-- the fuel ended -/
  | more
  /-- a trap the language defines: division by zero, a number that does not fit in 64 bits -/
  | trap
  /-- a `requires` that does not hold: the caller is wrong -/
  | refused
  /-- an `ensures` that does not hold: the function is wrong -/
  | broken
  /-- a state that has no meaning, as a head taken of a number -/
  | wrong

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

structure World where
  ask : Nat → Int
  fop : Fin 4 → UInt64 → UInt64 → UInt64
  fless : UInt64 → UInt64 → Bool

/-- A number, or a trap when it does not fit. -/
def fit (n : Int) : Res := if -9223372036854775808 ≤ n ∧ n < 9223372036854775808 then .val (.num n) else .trap
def str2 (k : String → String → Res) : Val → Val → Res
  | .str a, .str b => k a b
  | _, _ => .wrong
def flt2 (k : UInt64 → UInt64 → Res) : Val → Val → Res
  | .flt a, .flt b => k a b
  | _, _ => .wrong

def num2 (k : Int → Int → Res) : Val → Val → Res
  | .num a, .num b => k a b
  | _, _ => .wrong
/-- Written out where it is used, so that only the side that is taken is computed. -/
@[macro_inline] def cond (yes no : Res) : Val → Res
  | .tru true => yes
  | .tru false => no
  | _ => .wrong

/-- `chk` says whether the contracts are checked while the program runs. -/
def eval (W : World) (chk : Bool) (P : List Fn) : Nat → List Val → Exp → Res
  | 0, _, _ => .more
  | n + 1, env, e =>
    let ev := eval W chk P n
    match e with
    | .num k => .val (.num k)
    | .tru b => .val (.tru b)
    | .var i => match env[i]? with | some v => .val v | none => .wrong
    | .add a b => (ev env a).bind fun x => (ev env b).bind fun y => num2 (fun p q => fit (p + q)) x y
    | .sub a b => (ev env a).bind fun x => (ev env b).bind fun y => num2 (fun p q => fit (p - q)) x y
    | .mul a b => (ev env a).bind fun x => (ev env b).bind fun y => num2 (fun p q => fit (p * q)) x y
    | .div a b => (ev env a).bind fun x => (ev env b).bind fun y =>
        num2 (fun p q => if q = 0 then .trap else fit (Int.tdiv p q)) x y
    | .eq a b => (ev env a).bind fun x => (ev env b).bind fun y => num2 (fun p q => .val (.tru (decide (p = q)))) x y
    | .lt a b => (ev env a).bind fun x => (ev env b).bind fun y => num2 (fun p q => .val (.tru (decide (p < q)))) x y
    | .ite c a b => (ev env c).bind fun v => cond (ev env a) (ev env b) v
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
            (ev [x] fn.req).bind fun q => cond
              ((ev [x] fn.body).bind fun r => (ev [r, x] fn.ens).bind fun p => cond (.val r) .broken p)
              .refused q
          else ev [x] fn.body
    | .str t => .val (.str t)
    | .cat a b => (ev env a).bind fun x => (ev env b).bind fun y => str2 (fun p q => .val (.str (p ++ q))) x y
    | .size a => (ev env a).bind fun | .str t => fit t.utf8ByteSize | _ => .wrong
    | .same a b => (ev env a).bind fun x => (ev env b).bind fun y => str2 (fun p q => .val (.tru (decide (p = q)))) x y
    | .flt b => .val (.flt b)
    | .fop o a b => (ev env a).bind fun x => (ev env b).bind fun y => flt2 (fun p q => .val (.flt (W.fop o p q))) x y
    | .fless a b => (ev env a).bind fun x => (ev env b).bind fun y => flt2 (fun p q => .val (.tru (W.fless p q))) x y
    | .lam _ b => .val (.clo env b)
    | .app f a => (ev env f).bind fun g => (ev env a).bind fun x =>
        match g with | .clo env' b => ev (x :: env') b | _ => .wrong
    | .ask i => fit (W.ask i)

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
  | str : Has P G (.str x) .text
  | cat : Has P G a .text → Has P G b .text → Has P G (.cat a b) .text
  | size : Has P G a .text → Has P G (.size a) .int
  | same : Has P G a .text → Has P G b .text → Has P G (.same a b) .bool
  | flt : Has P G (.flt b) .flt
  | fop : Has P G a .flt → Has P G b .flt → Has P G (.fop o a b) .flt
  | fless : Has P G a .flt → Has P G b .flt → Has P G (.fless a b) .bool
  | lam : Has P (a :: G) b t → Has P G (.lam a b) (.fn a t)
  | app : Has P G f (.fn a t) → Has P G e a → Has P G (.app f e) t
  | ask : Has P G (.ask i) .int

/-- Every function of the program has the type it states, whatever it calls, itself among them. -/
def Good (P : List Fn) : Prop := ∀ (f : Nat) (fn : Fn), P[f]? = some fn →
  Has P [fn.param] fn.body fn.ret ∧ Has P [fn.param] fn.req .bool ∧ Has P [fn.ret, fn.param] fn.ens .bool

mutual
inductive Is (P : List Fn) : Val → Ty → Prop where
  | num : Is P (.num n) .int
  | tru : Is P (.tru b) .bool
  | nil : Is P .nil (.list t)
  | cons : Is P h t → Is P l (.list t) → Is P (.cons h l) (.list t)
  | pair : Is P a s → Is P b t → Is P (.pair a b) (.pair s t)
  | left : Is P a s → Is P (.left a) (.either s t)
  | right : Is P a t → Is P (.right a) (.either s t)
  | str : Is P (.str x) .text
  | flt : Is P (.flt b) .flt
  | clo : IsEnv P env G → Has P (a :: G) b t → Is P (.clo env b) (.fn a t)
inductive IsEnv (P : List Fn) : List Val → List Ty → Prop where
  | nil : IsEnv P [] []
  | cons : Is P v t → IsEnv P env G → IsEnv P (v :: env) (t :: G)
end

theorem IsEnv.at : ∀ {env : List Val} {G : List Ty}, IsEnv P env G → ∀ {i : Nat} {t : Ty}, G[i]? = some t → ∃ v, env[i]? = some v ∧ Is P v t
  | _, _, .nil, _, _, h => by simp at h
  | _, _, .cons hv hr, 0, _, h => by simp at h; subst h; exact ⟨_, by simp, hv⟩
  | _, _, .cons hv hr, i + 1, _, h => by simp at h; simpa using IsEnv.at hr h

/-- An answer of the type, or an end the language defines. -/
def Fine (P : List Fn) (r : Res) (t : Ty) : Prop := r ≠ .wrong ∧ ∀ v, r = .val v → Is P v t

theorem Fine.val (h : Is P v t) : Fine P (.val v) t := ⟨by simp, fun _ e => by cases e; exact h⟩
theorem Fine.trap : Fine P .trap t := ⟨by simp, fun _ h => by simp at h⟩
theorem Fine.fit : Fine P (fit n) .int := by
  unfold LumeLang.fit; split
  · exact .val .num
  · exact .trap
theorem Fine.bind {r : Res} (h : Fine P r s) (hk : ∀ v, Is P v s → Fine P (k v) t) : Fine P (r.bind k) t := by
  cases r with
  | val v => exact hk v (h.2 v rfl)
  | wrong => exact absurd rfl h.1
  | _ => exact ⟨by simp [Res.bind], fun _ e => by simp [Res.bind] at e⟩

/-- **A program that the types accept never reaches a state without meaning**, with contracts checked or not, however long it runs. -/
theorem types_are_sound (W : World) (good : Good P) (chk : Bool) :
    ∀ (n : Nat) (env : List Val) (G : List Ty) (e : Exp) (t : Ty), Has P G e t → IsEnv P env G → Fine P (eval W chk P n env e) t := by
  intro n
  induction n with
  | zero => intro env G e t _ _; exact ⟨by simp [eval], fun _ h => by simp [eval] at h⟩
  | succ n ih =>
    intro env G e t h hE
    have one : ∀ {v s}, Is P v s → IsEnv P [v] [s] := fun hv => .cons hv .nil
    cases h with
    | num => exact .val .num
    | tru => exact .val .tru
    | var hi => obtain ⟨v, e, hv⟩ := hE.at hi; simp only [eval, e]; exact .val hv
    | add ha hb | sub ha hb | mul ha hb =>
      refine (ih _ _ _ _ ha hE).bind fun x hx => (ih _ _ _ _ hb hE).bind fun y hy => ?_
      cases hx; cases hy; exact .fit
    | div ha hb =>
      refine (ih _ _ _ _ ha hE).bind fun x hx => (ih _ _ _ _ hb hE).bind fun y hy => ?_
      cases hx; cases hy; simp only [num2]
      split
      · exact .trap
      · exact .fit
    | eq ha hb | lt ha hb =>
      refine (ih _ _ _ _ ha hE).bind fun x hx => (ih _ _ _ _ hb hE).bind fun y hy => ?_
      cases hx; cases hy; exact .val .tru
    | ite hc ha hb =>
      refine (ih _ _ _ _ hc hE).bind fun x hx => ?_
      cases hx with | @tru b => cases b; exact ih _ _ _ _ hb hE; exact ih _ _ _ _ ha hE
    | let_ ha hb => exact (ih _ _ _ _ ha hE).bind fun x hx => ih _ _ _ _ hb (.cons hx hE)
    | nil => exact .val .nil
    | cons hh ht => exact (ih _ _ _ _ hh hE).bind fun x hx => (ih _ _ _ _ ht hE).bind fun y hy => .val (.cons hx hy)
    | matchL hl ha hc =>
      refine (ih _ _ _ _ hl hE).bind fun x hx => ?_
      cases hx with
      | nil => exact ih _ _ _ _ ha hE
      | cons h1 h2 => exact ih _ _ _ _ hc (.cons h1 (.cons h2 hE))
    | pair ha hb => exact (ih _ _ _ _ ha hE).bind fun x hx => (ih _ _ _ _ hb hE).bind fun y hy => .val (.pair hx hy)
    | fst ha => refine (ih _ _ _ _ ha hE).bind fun x hx => ?_; cases hx with | pair h1 h2 => exact .val h1
    | snd ha => refine (ih _ _ _ _ ha hE).bind fun x hx => ?_; cases hx with | pair h1 h2 => exact .val h2
    | left ha => exact (ih _ _ _ _ ha hE).bind fun x hx => .val (.left hx)
    | right ha => exact (ih _ _ _ _ ha hE).bind fun x hx => .val (.right hx)
    | matchE ha hl hr =>
      refine (ih _ _ _ _ ha hE).bind fun x hx => ?_
      cases hx with
      | left h => exact ih _ _ _ _ hl (.cons h hE)
      | right h => exact ih _ _ _ _ hr (.cons h hE)
    | str => exact .val .str
    | flt => exact .val .flt
    | ask => exact .fit
    | cat ha hb =>
      refine (ih _ _ _ _ ha hE).bind fun x hx => (ih _ _ _ _ hb hE).bind fun y hy => ?_
      cases hx; cases hy; exact .val .str
    | same ha hb =>
      refine (ih _ _ _ _ ha hE).bind fun x hx => (ih _ _ _ _ hb hE).bind fun y hy => ?_
      cases hx; cases hy; exact .val .tru
    | size ha => refine (ih _ _ _ _ ha hE).bind fun x hx => ?_; cases hx; exact .fit
    | fop ha hb =>
      refine (ih _ _ _ _ ha hE).bind fun x hx => (ih _ _ _ _ hb hE).bind fun y hy => ?_
      cases hx; cases hy; exact .val .flt
    | fless ha hb =>
      refine (ih _ _ _ _ ha hE).bind fun x hx => (ih _ _ _ _ hb hE).bind fun y hy => ?_
      cases hx; cases hy; exact .val .tru
    | lam hb => exact .val (.clo hE hb)
    | app hf ha =>
      refine (ih _ _ _ _ hf hE).bind fun g hg => (ih _ _ _ _ ha hE).bind fun x hx => ?_
      cases hg with | clo he hb => exact ih _ _ _ _ hb (.cons hx he)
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
            refine (ih _ _ _ _ hb (one hx)).bind fun r hr => (ih _ _ _ _ hs (.cons hr (one hx))).bind fun c hc => ?_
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
  | .num _ | .nil | .cons _ _ | .pair _ _ | .left _ | .right _ | .str _ | .flt _ | .clo _ _ => rfl

/-- **More fuel never changes an answer**: a program has one answer at most. -/
theorem fuel_step (W : World) (chk : Bool) (P : List Fn) :
    ∀ (n : Nat) (env : List Val) (e : Exp), eval W chk P n env e ≠ .more → eval W chk P (n + 1) env e = eval W chk P n env e := by
  intro n
  induction n with
  | zero => intro env e h; exact absurd rfl h
  | succ n ih =>
    intro env e
    cases e with
    | num | tru | nil | str | flt | lam | ask => intro _; rfl
    | var => intro _; rfl
    | add a b | sub a b | mul a b | div a b | eq a b | lt a b | cat a b | same a b | fop o a b | fless a b =>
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
    | fst a | snd a | left a | right a | size a => exact bind_keeps (ih env a) fun v _ => rfl
    | app f a =>
      refine bind_keeps (ih env f) fun g => bind_keeps (ih env a) fun x => ?_
      cases g with
      | clo env' b => exact ih _ b
      | _ => intro _; rfl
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

theorem fuel_more (h : eval W chk P n env e ≠ .more) : ∀ k, eval W chk P (n + k) env e = eval W chk P n env e
  | 0 => rfl
  | k + 1 => by
    have ih := fuel_more h k
    rw [← Nat.add_assoc, fuel_step W chk P (n + k) env e (by rw [ih]; exact h), ih]

theorem one_answer (hn : eval W chk P n env e = .val v) (hm : eval W chk P m env e = .val w) : v = w := by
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
theorem checks_may_go (W : World) (P : List Fn) :
    ∀ (n : Nat) (env : List Val) (e : Exp) (v : Val), eval W true P n env e = .val v → eval W false P n env e = .val v := by
  intro n
  induction n with
  | zero => intro env e v h; simp [eval] at h
  | succ n ih =>
    intro env e v h
    cases e with
    | num | tru | nil | str | flt | lam | ask => exact h
    | var => exact h
    | add a b | sub a b | mul a b | div a b | eq a b | lt a b | cons a b | pair a b | cat a b | same a b | fop o a b | fless a b =>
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
    | app f a =>
      obtain ⟨g, hg, h⟩ := bind_val h; obtain ⟨x, hx, h⟩ := bind_val h
      simp only [eval, ih _ _ _ hg, ih _ _ _ hx, Res.bind]
      cases g with
      | clo env' b => exact ih _ _ _ h
      | _ => simp at h
    | fst a | snd a | left a | right a | size a =>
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
def Proven (W : World) (P : List Fn) : Prop := ∀ (f : Nat) (fn : Fn), P[f]? = some fn → ∀ (n : Nat) (x r : Val),
  eval W true P n [x] fn.req = .val (.tru true) → eval W true P n [x] fn.body = .val r → eval W true P n [r, x] fn.ens ≠ .val (.tru false)

theorem bind_whole {r : Res} (hr : r ≠ .broken) (hk : ∀ v, r = .val v → k v ≠ .broken) : r.bind k ≠ .broken := by
  cases r with
  | val v => exact hk v rfl
  | broken => exact absurd rfl hr
  | _ => simp [Res.bind]

/-- **A proven program never breaks an `ensures`**, in any call, however deep. -/
theorem fit_whole : fit n ≠ .broken := by unfold fit; split <;> simp
theorem proven_never_breaks (proven : Proven W P) :
    ∀ (n : Nat) (env : List Val) (e : Exp), eval W true P n env e ≠ .broken := by
  intro n
  induction n with
  | zero => intro env e; simp [eval]
  | succ n ih =>
    intro env e
    have n2 : ∀ {k : Int → Int → Res} (x y : Val), (∀ a b, k a b ≠ .broken) → num2 k x y ≠ .broken := by
      intro k x y hk; cases x <;> cases y <;> simp [num2, hk]
    cases e with
    | num | tru | nil | str | flt | lam => simp [eval]
    | ask i => exact fit_whole
    | cat a b | same a b =>
      refine bind_whole (ih _ _) fun x _ => bind_whole (ih _ _) fun y _ => ?_
      cases x <;> cases y <;> simp [str2]
    | fop o a b | fless a b =>
      refine bind_whole (ih _ _) fun x _ => bind_whole (ih _ _) fun y _ => ?_
      cases x <;> cases y <;> simp [flt2]
    | size a =>
      refine bind_whole (ih _ _) fun x _ => ?_
      cases x with
      | str t => exact fit_whole
      | _ => simp
    | app f a =>
      refine bind_whole (ih _ _) fun g _ => bind_whole (ih _ _) fun x _ => ?_
      cases g with
      | clo env' b => exact ih _ _
      | _ => simp
    | var i => simp only [eval]; split <;> simp
    | add a b | sub a b | mul a b =>
      exact bind_whole (ih _ _) fun x _ => bind_whole (ih _ _) fun y _ => n2 x y fun _ _ => fit_whole
    | eq a b | lt a b =>
      exact bind_whole (ih _ _) fun x _ => bind_whole (ih _ _) fun y _ => n2 x y fun _ _ => by simp
    | div a b =>
      exact bind_whole (ih _ _) fun x _ => bind_whole (ih _ _) fun y _ => n2 x y fun _ _ => by split; simp; exact fit_whole
    | ite c a b =>
      refine bind_whole (ih _ _) fun x _ => ?_
      match x with
      | .tru true => exact ih _ _
      | .tru false => exact ih _ _
      | .num _ | .nil | .cons _ _ | .pair _ _ | .left _ | .right _ | .str _ | .flt _ | .clo _ _ => simp [cond]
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
          | .num _, _ | .nil, _ | .cons _ _, _ | .pair _ _, _ | .left _, _ | .right _, _ | .str _, _ | .flt _, _ | .clo _ _, _ => simp [cond]
        | .tru false, _ => simp [cond]
        | .num _, _ | .nil, _ | .cons _ _, _ | .pair _ _, _ | .left _, _ | .right _, _ | .str _, _ | .flt _, _ | .clo _ _, _ => simp [cond]

/-! ## Effects -/
mutual
/-- No question to the world in it; `q` says which functions of the program ask none. -/
def quiet (q : Nat → Bool) : Exp → Bool
  | .ask _ => false
  | .call f e => q f && quiet q e
  | .num _ | .tru _ | .var _ | .nil | .str _ | .flt _ => true
  | .add a b | .sub a b | .mul a b | .div a b | .eq a b | .lt a b | .let_ a b | .cons a b | .pair a b | .cat a b | .same a b | .fop _ a b
  | .fless a b | .app a b => quiet q a && quiet q b
  | .ite a b c | .matchL a b c | .matchE a b c => quiet q a && quiet q b && quiet q c
  | .fst e | .snd e | .left e | .right e | .size e | .lam _ e => quiet q e
end
mutual
/-- No function that is a value inside it asks. -/
inductive Still (q : Nat → Bool) : Val → Prop where
  | num : Still q (.num n)
  | tru : Still q (.tru b)
  | nil : Still q .nil
  | cons : Still q a → Still q b → Still q (.cons a b)
  | pair : Still q a → Still q b → Still q (.pair a b)
  | left : Still q a → Still q (.left a)
  | right : Still q a → Still q (.right a)
  | str : Still q (.str x)
  | flt : Still q (.flt b)
  | clo : StillEnv q env → quiet q b = true → Still q (.clo env b)
inductive StillEnv (q : Nat → Bool) : List Val → Prop where
  | nil : StillEnv q []
  | cons : Still q v → StillEnv q env → StillEnv q (v :: env)
end
theorem StillEnv.at : ∀ {env : List Val}, StillEnv q env → ∀ {i : Nat} {v : Val}, env[i]? = some v → Still q v
  | _, .nil, _, _, h => by simp at h
  | _, .cons hv _, 0, _, h => by simp at h; exact h ▸ hv
  | _, .cons _ hr, _ + 1, _, h => by simp at h; exact StillEnv.at hr h

/-- The functions that `q` calls quiet are. -/
def QuietFns (q : Nat → Bool) (P : List Fn) : Prop := ∀ (f : Nat) (fn : Fn), P[f]? = some fn → q f = true →
  quiet q fn.body = true ∧ quiet q fn.req = true ∧ quiet q fn.ens = true

def Alike (q : Nat → Bool) (r r' : Res) : Prop := r' = r ∧ ∀ v, r = .val v → Still q v
theorem Alike.val (h : Still q v) : Alike q (.val v) (.val v) := ⟨rfl, fun _ e => by cases e; exact h⟩
theorem Alike.none (h : ∀ v, r ≠ .val v) : Alike q r r := ⟨rfl, fun v e => absurd e (h v)⟩
theorem Alike.fit : Alike q (fit n) (fit n) := by
  unfold LumeLang.fit; split
  · exact .val .num
  · exact .none (by simp)
theorem Alike.bind {r r' : Res} (h : Alike q r r') (hk : ∀ v, Still q v → Alike q (k v) (k' v)) : Alike q (r.bind k) (r'.bind k') := by
  obtain ⟨rfl, hv⟩ := h
  cases r' with
  | val v => exact hk v (hv v rfl)
  | _ => exact .none (by simp [Res.bind])
theorem Alike.cond (ha : Alike q a a') (hb : Alike q b b') (v : Val) : Alike q (LumeLang.cond a b v) (LumeLang.cond a' b' v) := by
  match v with
  | .tru true => exact ha
  | .tru false => exact hb
  | .num _ | .nil | .cons _ _ | .pair _ _ | .left _ | .right _ | .str _ | .flt _ | .clo _ _ => exact .none (by simp [LumeLang.cond])

/-- **What the effects say is so**: a part of a program with no effect gives the same answer whatever the world outside answers. -/
theorem quiet_is_pure (W W' : World) (fl : W'.fop = W.fop ∧ W'.fless = W.fless) (chk : Bool) (hq : QuietFns q P) :
    ∀ (n : Nat) (env : List Val) (e : Exp), quiet q e = true → StillEnv q env → Alike q (eval W chk P n env e) (eval W' chk P n env e) := by
  intro n
  induction n with
  | zero => intro env e _ _; exact .none (by simp [eval])
  | succ n ih =>
    intro env e he hE
    have n2 : ∀ {k : Int → Int → Res} (x y : Val), (∀ a b, Alike q (k a b) (k a b)) → Alike q (num2 k x y) (num2 k x y) := by
      intro k x y hk; cases x <;> cases y <;> first | exact hk _ _ | exact .none (by simp [num2])
    cases e with
    | ask => simp [quiet] at he
    | num => exact .val .num
    | tru => exact .val .tru
    | nil => exact .val .nil
    | str => exact .val .str
    | flt => exact .val .flt
    | var i =>
      simp only [eval]
      cases h : env[i]? with
      | none => exact .none (by simp)
      | some v => exact .val (hE.at h)
    | add a b | sub a b | mul a b =>
      simp only [quiet, Bool.and_eq_true] at he
      exact (ih _ _ he.1 hE).bind fun x _ => (ih _ _ he.2 hE).bind fun y _ => n2 x y fun _ _ => .fit
    | div a b =>
      simp only [quiet, Bool.and_eq_true] at he
      refine (ih _ _ he.1 hE).bind fun x _ => (ih _ _ he.2 hE).bind fun y _ => n2 x y fun _ _ => ?_
      split
      · exact .none (by simp)
      · exact .fit
    | eq a b | lt a b =>
      simp only [quiet, Bool.and_eq_true] at he
      exact (ih _ _ he.1 hE).bind fun x _ => (ih _ _ he.2 hE).bind fun y _ => n2 x y fun _ _ => .val .tru
    | cat a b =>
      simp only [quiet, Bool.and_eq_true] at he
      refine (ih _ _ he.1 hE).bind fun x _ => (ih _ _ he.2 hE).bind fun y _ => ?_
      cases x <;> cases y <;> first | exact .val .str | exact .none (by simp [str2])
    | same a b =>
      simp only [quiet, Bool.and_eq_true] at he
      refine (ih _ _ he.1 hE).bind fun x _ => (ih _ _ he.2 hE).bind fun y _ => ?_
      cases x <;> cases y <;> first | exact .val .tru | exact .none (by simp [str2])
    | fop o a b =>
      simp only [quiet, Bool.and_eq_true] at he
      simp only [eval, fl.1]
      refine (ih _ _ he.1 hE).bind fun x _ => (ih _ _ he.2 hE).bind fun y _ => ?_
      cases x <;> cases y <;> first | exact .val .flt | exact .none (by simp [flt2])
    | fless a b =>
      simp only [quiet, Bool.and_eq_true] at he
      simp only [eval, fl.2]
      refine (ih _ _ he.1 hE).bind fun x _ => (ih _ _ he.2 hE).bind fun y _ => ?_
      cases x <;> cases y <;> first | exact .val .tru | exact .none (by simp [flt2])
    | size a =>
      simp only [quiet] at he
      refine (ih _ _ he hE).bind fun x _ => ?_
      cases x with
      | str t => exact .fit
      | _ => exact .none (by simp)
    | cons a b =>
      simp only [quiet, Bool.and_eq_true] at he
      exact (ih _ _ he.1 hE).bind fun x hx => (ih _ _ he.2 hE).bind fun y hy => .val (.cons hx hy)
    | pair a b =>
      simp only [quiet, Bool.and_eq_true] at he
      exact (ih _ _ he.1 hE).bind fun x hx => (ih _ _ he.2 hE).bind fun y hy => .val (.pair hx hy)
    | ite c a b =>
      simp only [quiet, Bool.and_eq_true] at he
      exact (ih _ _ he.1.1 hE).bind fun x _ => .cond (ih _ _ he.1.2 hE) (ih _ _ he.2 hE) x
    | let_ a b =>
      simp only [quiet, Bool.and_eq_true] at he
      exact (ih _ _ he.1 hE).bind fun x hx => ih _ _ he.2 (.cons hx hE)
    | matchL l a c =>
      simp only [quiet, Bool.and_eq_true] at he
      refine (ih _ _ he.1.1 hE).bind fun x hx => ?_
      cases hx with
      | nil => exact ih _ _ he.1.2 hE
      | cons h1 h2 => exact ih _ _ he.2 (.cons h1 (.cons h2 hE))
      | _ => exact .none (by simp)
    | matchE a l c =>
      simp only [quiet, Bool.and_eq_true] at he
      refine (ih _ _ he.1.1 hE).bind fun x hx => ?_
      cases hx with
      | left h => exact ih _ _ he.1.2 (.cons h hE)
      | right h => exact ih _ _ he.2 (.cons h hE)
      | _ => exact .none (by simp)
    | fst a =>
      simp only [quiet] at he
      refine (ih _ _ he hE).bind fun x hx => ?_
      cases hx with
      | pair h1 h2 => exact .val h1
      | _ => exact .none (by simp)
    | snd a =>
      simp only [quiet] at he
      refine (ih _ _ he hE).bind fun x hx => ?_
      cases hx with
      | pair h1 h2 => exact .val h2
      | _ => exact .none (by simp)
    | left a => simp only [quiet] at he; exact (ih _ _ he hE).bind fun x hx => .val (.left hx)
    | right a => simp only [quiet] at he; exact (ih _ _ he hE).bind fun x hx => .val (.right hx)
    | lam t b => simp only [quiet] at he; exact .val (.clo hE he)
    | app f a =>
      simp only [quiet, Bool.and_eq_true] at he
      refine (ih _ _ he.1 hE).bind fun g hg => (ih _ _ he.2 hE).bind fun x hx => ?_
      cases hg with
      | clo h1 h2 => exact ih _ _ h2 (.cons hx h1)
      | _ => exact .none (by simp)
    | call f a =>
      simp only [quiet, Bool.and_eq_true] at he
      refine (ih _ _ he.2 hE).bind fun x hx => ?_
      cases hf : P[f]? with
      | none => exact .none (by simp)
      | some fn =>
        obtain ⟨h1, h2, h3⟩ := hq f fn hf he.1
        cases chk with
        | false => exact ih _ _ h1 (.cons hx .nil)
        | true =>
          refine (ih _ _ h2 (.cons hx .nil)).bind fun c _ => .cond ?_ (.none (by simp)) c
          exact (ih _ _ h1 (.cons hx .nil)).bind fun r hr =>
            (ih _ _ h3 (.cons hr (.cons hx .nil))).bind fun c _ => .cond (.val hr) (.none (by simp)) c

/-! ## A program, so that the model is seen to run: `len`, with `ensures result >= 0` -/
def len : Fn where
  param := .list .int
  ret := .int
  body := .matchL (.var 0) (.num 0) (.add (.num 1) (.call 0 (.var 1)))
  req := .tru true
  ens := .lt (.num (-1)) (.var 0)
def three : Exp := .cons (.num 7) (.cons (.num 8) (.cons (.num 9) .nil))

def someWorld : World := ⟨fun _ => 0, fun _ a _ => a, fun _ _ => false⟩
example : eval someWorld true [len] 20 [] (.call 0 three) = .val (.num 3) := rfl
example : eval someWorld false [len] 20 [] (.call 0 three) = .val (.num 3) := rfl
example : eval someWorld true [{ len with ens := .lt (.num 0) (.var 0) }] 20 [] (.call 0 .nil) = .broken := rfl
example : eval someWorld true [{ len with req := .tru false }] 20 [] (.call 0 .nil) = .refused := rfl
example : eval someWorld true [] 9 [] (.app (.app (.lam .int (.lam .int (.sub (.var 1) (.var 0)))) (.num 9)) (.num 4)) = .val (.num 5) := rfl
example : eval someWorld true [] 9 [] (.mul (.num 4611686018427387904) (.num 2)) = .trap := rfl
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
#print axioms LumeLang.quiet_is_pure
#print axioms LumeLang.len_good
