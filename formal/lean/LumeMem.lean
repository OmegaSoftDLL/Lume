/-
  formal/lean/LumeMem.lean: memory without a collector. Owners, moves, borrows and arenas.

  `lean formal/lean/LumeMem.lean`: silence but for the axioms at the end means that every proof was accepted.

  A program that the rules `Ok` accept never reads or writes memory that was given back, never gives the same memory back twice, and
  at its end nothing is left behind. It holds with branches, loops, borrows inside borrows and arenas inside arenas.

  It is a model written by hand of the rules that phases 2 to 4 of the memory work are to follow. It is not made from the compiler, and
  no proof here ties it to the code of lumec. Not in it: calls that take or give owners, owners inside records and lists, a borrow
  that writes, tasks, and the collector itself (its proof is compiler/stage1/gc_proof.src, that LumeCert.lean confirms).
-/
namespace LumeMem

/-- What the rules know of a name. -/
inductive St where
  | empty
  /-- it owns its memory -/
  | own
  /-- it owns its memory and has lent it: it may be read, not changed, moved or dropped -/
  | lent
  /-- it reads what another one owns -/
  | ref
  /-- a value of the arena of this depth -/
  | reg (k : Nat)
  deriving DecidableEq

inductive Stm where
  | new (x : Nat) (v : Int)
  | anew (x : Nat) (v : Int)
  | move (y x : Nat)
  | copy (y x : Nat)
  | drop (x : Nat)
  | put (x : Nat) (v : Int)
  | use (x : Nat)
  | seq (a b : Stm)
  | ifz (x : Nat) (a b : Stm)
  | loop (x : Nat) (s : Stm)
  | borrow (r x : Nat) (s : Stm)
  | arena (s : Stm)

inductive Cell where
  | free
  | own (v : Int)
  | reg (k : Nat) (v : Int)

structure Mem where
  at_ : Nat → Nat
  heap : Nat → Cell
  next : Nat

inductive Res where
  | ok (m : Mem)
  | more
  /-- memory that is not there was read, written or given back -/
  | fault

def upd {α : Type} (f : Nat → α) (x : Nat) (v : α) : Nat → α := fun y => if y = x then v else f y

def Res.bind (r : Res) (k : Mem → Res) : Res := match r with | .ok m => k m | r => r

/-- The end of the arena of depth `k`: all that is in it goes at once. -/
def sweep (k : Nat) (h : Nat → Cell) : Nat → Cell := fun a =>
  match h a with | .reg j v => if j = k then .free else .reg j v | c => c

def run : Nat → Nat → Stm → Mem → Res
  | 0, _, _, _ => .more
  | n + 1, d, s, m =>
    match s with
    | .new x v => .ok ⟨upd m.at_ x m.next, upd m.heap m.next (.own v), m.next + 1⟩
    | .anew x v => .ok ⟨upd m.at_ x m.next, upd m.heap m.next (.reg d v), m.next + 1⟩
    | .move y x | .copy y x => .ok { m with at_ := upd m.at_ y (m.at_ x) }
    | .drop x => match m.heap (m.at_ x) with
      | .own _ => .ok { m with heap := upd m.heap (m.at_ x) .free }
      | _ => .fault
    | .put x v => match m.heap (m.at_ x) with
      | .own _ => .ok { m with heap := upd m.heap (m.at_ x) (.own v) }
      | _ => .fault
    | .use x => match m.heap (m.at_ x) with | .free => .fault | _ => .ok m
    | .seq a b => (run n d a m).bind (run n d b)
    | .ifz x a b => match m.heap (m.at_ x) with
      | .free => .fault
      | .own v | .reg _ v => if v = 0 then run n d a m else run n d b m
    | .loop x s => match m.heap (m.at_ x) with
      | .free => .fault
      | .own v | .reg _ v => if v = 0 then .ok m else (run n d s m).bind (run n d (.loop x s))
    | .borrow r x s => run n d s { m with at_ := upd m.at_ r (m.at_ x) }
    | .arena s => (run n (d + 1) s m).bind fun m => .ok { m with heap := sweep (d + 1) m.heap }

/-- Nothing of the arena that ends keeps a name. -/
def forget (k : Nat) (G : Nat → St) : Nat → St := fun y => if G y = .reg k then .empty else G y

/-- The rules: what is known before, the statement, what is known after. -/
inductive Ok : Nat → (Nat → St) → Stm → (Nat → St) → Prop where
  | new {d G x v} : G x = .empty → Ok d G (.new x v) (upd G x .own)
  | anew {d G x v} : G x = .empty → 0 < d → Ok d G (.anew x v) (upd G x (.reg d))
  | move {d y x G} : G y = .empty → G x = .own → Ok d G (.move y x) (upd (upd G x .empty) y .own)
  | copy {d y x k G} : G y = .empty → G x = .reg k → Ok d G (.copy y x) (upd G y (.reg k))
  | drop {d x G} : G x = .own → Ok d G (.drop x) (upd G x .empty)
  | put {d x G v} : G x = .own → Ok d G (.put x v) G
  | use {d x G} : G x ≠ .empty → Ok d G (.use x) G
  | seq {d G a G1 b G2} : Ok d G a G1 → Ok d G1 b G2 → Ok d G (.seq a b) G2
  | ifz {d G x a b G1} : G x ≠ .empty → Ok d G a G1 → Ok d G b G1 → Ok d G (.ifz x a b) G1
  | loop {d x G s} : G x ≠ .empty → Ok d G s G → Ok d G (.loop x s) G
  | lend {d r x G s G1} : G r = .empty → G x = .own → Ok d (upd (upd G x .lent) r .ref) s G1 →
      Ok d G (.borrow r x s) (upd (upd G1 x .own) r .empty)
  | again {d r x G s G1} : G r = .empty → G x = .ref → Ok d (upd G r .ref) s G1 → Ok d G (.borrow r x s) (upd G1 r .empty)
  | arena {d G s G1} : Ok (d + 1) G s G1 → Ok d G (.arena s) (forget (d + 1) G1)

def Owner (G : Nat → St) (x : Nat) : Prop := G x = .own ∨ G x = .lent

structure Inv (d : Nat) (G : Nat → St) (m : Mem) : Prop where
  live : ∀ x, Owner G x → ∃ v, m.heap (m.at_ x) = .own v
  one : ∀ x y, Owner G x → Owner G y → m.at_ x = m.at_ y → x = y
  refs : ∀ x, G x = .ref → ∃ y, G y = .lent ∧ m.at_ y = m.at_ x
  regs : ∀ x k, G x = .reg k → k ≤ d ∧ ∃ v, m.heap (m.at_ x) = .reg k v
  fresh : ∀ a, m.next ≤ a → m.heap a = .free
  kept : ∀ a v, m.heap a = .own v → ∃ x, Owner G x ∧ m.at_ x = a
  deep : ∀ a k v, m.heap a = .reg k v → k ≤ d

/-- What is lent and what reads it is the same before and after a statement: a borrow ends where it began. -/
theorem same_loans (h : Ok d G s G') : ∀ y, (G' y = .ref ↔ G y = .ref) ∧ (G' y = .lent ↔ G y = .lent) := by
  induction h with
  | new h | drop h => intro y; unfold upd; split <;> simp_all
  | anew h | copy h => intro y; unfold upd; split <;> simp_all
  | move h1 h2 => intro y; unfold upd; split <;> (try split) <;> simp_all
  | put | use => intro y; simp
  | seq _ _ i1 i2 => intro y; exact ⟨(i2 y).1.trans (i1 y).1, (i2 y).2.trans (i1 y).2⟩
  | ifz _ _ _ i1 _ => exact i1
  | loop _ _ i => exact i
  | @lend _ r x G s G1 hr hx _ i =>
    intro y; have := i y; unfold upd at *
    by_cases e1 : y = r
    · subst e1; simp_all
    · by_cases e2 : y = x
      · subst e2; simp_all
      · simp_all
  | @again _ r x G s G1 hr hx _ i =>
    intro y; have := i y; unfold upd at *
    split
    · next e => subst e; simp_all
    · next e => simp_all
  | arena _ i =>
    intro y; have := i y; unfold forget
    split
    · next h => simp_all
    · exact this

theorem Inv.readable (I : Inv d G m) (h : G x ≠ .empty) : ∃ v, m.heap (m.at_ x) = .own v ∨ ∃ k, m.heap (m.at_ x) = .reg k v := by
  cases e : G x with
  | empty => exact absurd e h
  | own => obtain ⟨v, h⟩ := I.live x (.inl e); exact ⟨v, .inl h⟩
  | lent => obtain ⟨v, h⟩ := I.live x (.inr e); exact ⟨v, .inl h⟩
  | ref => obtain ⟨y, hy, ha⟩ := I.refs x e; obtain ⟨v, h⟩ := I.live y (.inr hy); exact ⟨v, .inl (ha ▸ h)⟩
  | reg k => obtain ⟨_, v, h⟩ := I.regs x k e; exact ⟨v, .inr ⟨k, h⟩⟩

/-- An address in use is not the next one. -/
theorem Inv.old (I : Inv d G m) (h : m.heap a ≠ .free) : a ≠ m.next := fun e => h (I.fresh a (by omega))

def Safe (d : Nat) (G G' : Nat → St) (m : Mem) : Res → Prop
  | .ok m' => Inv d G' m' ∧ ∀ y, G y = .ref ∨ G y = .lent → m'.at_ y = m.at_ y
  | .more => True
  | .fault => False

theorem not_owner_empty (h : G x = .empty) : ¬ Owner G x := by rintro (e | e) <;> rw [h] at e <;> cases e

/-- **The rules are sound**: from a good state a statement they accept never faults, and it ends in a good state. -/
theorem rules_are_sound : ∀ (n d : Nat) (G G' : Nat → St) (s : Stm) (m : Mem), Ok d G s G' → Inv d G m → Safe d G G' m (run n d s m) := by
  intro n
  induction n with
  | zero => intros; trivial
  | succ n ih =>
    intro d G G' s m h I
    -- one name more on the next address
    have grow : ∀ {x : Nat} {t : St} {c : Cell}, G x = .empty →
        ((t = .own ∧ ∃ v, c = .own v) ∨ (t = .reg d ∧ ∃ v, c = .reg d v)) →
        Safe d G (upd G x t) m (.ok ⟨upd m.at_ x m.next, upd m.heap m.next c, m.next + 1⟩) := by
      intro x t c hx ht
      have old : ∀ y, Owner G y → m.at_ y ≠ m.next := fun y hy => by
        obtain ⟨v, h⟩ := I.live y hy; exact I.old (by simp [h])
      have own : ∀ y, Owner (upd G x t) y → (y = x ∧ t = .own) ∨ (y ≠ x ∧ Owner G y) := by
        intro y hy; unfold Owner upd at hy
        by_cases e : y = x
        · subst e; simp at hy; rcases ht with ⟨rfl, _⟩ | ⟨rfl, _⟩
          · exact .inl ⟨rfl, rfl⟩
          · simp at hy
        · simp [e] at hy; exact .inr ⟨e, hy⟩
      refine ⟨⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩, ?_⟩
      · intro y hy
        rcases own y hy with ⟨rfl, e⟩ | ⟨ne, hy⟩
        · rcases ht with ⟨_, v, rfl⟩ | ⟨e', _⟩
          · exact ⟨v, by simp [upd]⟩
          · rw [e] at e'; cases e'
        · obtain ⟨v, h⟩ := I.live y hy; exact ⟨v, by simp [upd, ne, old y hy, h]⟩
      · intro y z hy hz e
        rcases own y hy with ⟨rfl, _⟩ | ⟨ny, hy1⟩ <;> rcases own z hz with ⟨rfl, _⟩ | ⟨nz, hz1⟩
        · rfl
        · simp [upd, nz] at e; exact absurd e.symm (old z hz1)
        · simp [upd, ny] at e; exact absurd e (old y hy1)
        · simp [upd, ny, nz] at e; exact I.one y z hy1 hz1 e
      · intro y hy
        by_cases e : y = x
        · subst e; simp [upd] at hy; rcases ht with ⟨rfl, _⟩ | ⟨rfl, _⟩ <;> cases hy
        · simp [upd, e] at hy; obtain ⟨z, hz, ha⟩ := I.refs y hy
          have : z ≠ x := fun e => by rw [e, hx] at hz; cases hz
          exact ⟨z, by simp [upd, this, hz], by simp [upd, this, e, ha]⟩
      · intro y k hy
        by_cases e : y = x
        · subst e; simp [upd] at hy; rcases ht with ⟨rfl, _⟩ | ⟨rfl, v, rfl⟩
          · cases hy
          · cases hy; exact ⟨Nat.le_refl _, v, by simp [upd]⟩
        · simp [upd, e] at hy; obtain ⟨hk, v, h⟩ := I.regs y k hy
          have : m.at_ y ≠ m.next := I.old (by simp [h])
          exact ⟨hk, v, by simp [upd, e, this, h]⟩
      · intro a ha
        have : a ≠ m.next := by simp at ha; omega
        simp [upd, this]; exact I.fresh a (by simp at ha; omega)
      · intro a v ha
        by_cases e : a = m.next
        · subst e; simp [upd] at ha; rcases ht with ⟨rfl, _⟩ | ⟨_, w, rfl⟩
          · exact ⟨x, .inl (by simp [upd]), by simp [upd]⟩
          · cases ha
        · simp [upd, e] at ha; obtain ⟨y, hy, h⟩ := I.kept a v ha
          have : y ≠ x := fun e => not_owner_empty hx (e ▸ hy)
          exact ⟨y, by unfold Owner upd; simp [this]; exact hy, by simp [upd, this, h]⟩
      · intro a k v ha
        by_cases e : a = m.next
        · subst e; simp [upd] at ha; rcases ht with ⟨_, w, rfl⟩ | ⟨_, w, rfl⟩ <;> cases ha; exact Nat.le_refl _
        · simp [upd, e] at ha; exact I.deep a k v ha
      · intro y hy
        have : y ≠ x := fun e => by subst e; rw [hx] at hy; simp at hy
        simp [upd, this]
    cases h with
    | new hx => exact grow hx (.inl ⟨rfl, _, rfl⟩)
    | anew hx hd => exact grow hx (.inr ⟨rfl, _, rfl⟩)
    | @move _ y x _ hy hx =>
      have nxy : x ≠ y := fun e => by subst e; rw [hx] at hy; cases hy
      have own : ∀ z, Owner (upd (upd G x .empty) y .own) z → z = y ∨ (z ≠ y ∧ z ≠ x ∧ Owner G z) := by
        intro z hz; unfold Owner upd at hz
        by_cases e : z = y
        · exact .inl e
        · by_cases e2 : z = x
          · simp [e2, nxy] at hz
          · simp [e, e2] at hz; exact .inr ⟨e, e2, hz⟩
      refine ⟨⟨?_, ?_, ?_, ?_, I.fresh, ?_, I.deep⟩, ?_⟩
      · intro z hz
        rcases own z hz with rfl | ⟨n1, _, hz⟩
        · obtain ⟨v, h⟩ := I.live x (.inl hx); exact ⟨v, by simp [upd, h]⟩
        · obtain ⟨v, h⟩ := I.live z hz; exact ⟨v, by simp [upd, n1, h]⟩
      · intro z w hz hw e
        rcases own z hz with rfl | ⟨n1, n2, hz1⟩ <;> rcases own w hw with rfl | ⟨n3, n4, hw1⟩
        · rfl
        · simp [upd, n3] at e; exact absurd (I.one x w (.inl hx) hw1 e).symm n4
        · simp [upd, n1] at e; exact absurd (I.one z x hz1 (.inl hx) e) n2
        · simp [upd, n1, n3] at e; exact I.one z w hz1 hw1 e
      · intro z hz
        by_cases e : z = y
        · simp [upd, e] at hz
        · by_cases e2 : z = x
          · simp [upd, e2, nxy] at hz
          · simp [upd, e, e2] at hz; obtain ⟨w, hw, ha⟩ := I.refs z hz
            have w1 : w ≠ y := fun e => by rw [e, hy] at hw; cases hw
            have w2 : w ≠ x := fun e => by rw [e, hx] at hw; cases hw
            exact ⟨w, by simp [upd, w1, w2, hw], by simp [upd, w1, e, ha]⟩
      · intro z k hz
        by_cases e : z = y
        · simp [upd, e] at hz
        · by_cases e2 : z = x
          · simp [upd, e2, nxy] at hz
          · simp [upd, e, e2] at hz; simpa [upd, e] using I.regs z k hz
      · intro a v ha
        obtain ⟨z, hz, h⟩ := I.kept a v ha
        have z1 : z ≠ y := fun e => not_owner_empty hy (e ▸ hz)
        by_cases e2 : z = x
        · exact ⟨y, .inl (by simp [upd]), by simp [upd, ← h, e2]⟩
        · exact ⟨z, by unfold Owner upd; simp [z1, e2]; exact hz, by simp [upd, z1, h]⟩
      · intro z hz
        have : z ≠ y := fun e => by subst e; rw [hy] at hz; simp at hz
        simp [upd, this]
    | @copy _ y x k _ hy hx =>
      have own : ∀ z, Owner (upd G y (.reg k)) z → z ≠ y ∧ Owner G z := by
        intro z hz; unfold Owner upd at hz
        by_cases e : z = y
        · simp [e] at hz
        · simp [e] at hz; exact ⟨e, hz⟩
      refine ⟨⟨?_, ?_, ?_, ?_, I.fresh, ?_, I.deep⟩, ?_⟩
      · intro z hz; obtain ⟨e, hz⟩ := own z hz; simpa [upd, e] using I.live z hz
      · intro z w hz hw e; obtain ⟨e1, hz⟩ := own z hz; obtain ⟨e2, hw⟩ := own w hw
        simp [upd, e1, e2] at e; exact I.one z w hz hw e
      · intro z hz
        by_cases e : z = y
        · simp [upd, e] at hz
        · simp [upd, e] at hz; obtain ⟨w, hw, ha⟩ := I.refs z hz
          have w1 : w ≠ y := fun e => by rw [e, hy] at hw; cases hw
          exact ⟨w, by simp [upd, w1, hw], by simp [upd, w1, e, ha]⟩
      · intro z j hz
        by_cases e : z = y
        · simp [upd, e] at hz; subst hz; simpa [upd, e] using I.regs x k hx
        · simp [upd, e] at hz; simpa [upd, e] using I.regs z j hz
      · intro a v ha
        obtain ⟨z, hz, h⟩ := I.kept a v ha
        have z1 : z ≠ y := fun e => not_owner_empty hy (e ▸ hz)
        exact ⟨z, by unfold Owner upd; simp [z1]; exact hz, by simp [upd, z1, h]⟩
      · intro z hz
        have : z ≠ y := fun e => by subst e; rw [hy] at hz; simp at hz
        simp [upd, this]
    | @drop _ x _ hx =>
      obtain ⟨v, hv⟩ := I.live x (.inl hx)
      simp only [run, hv]
      have own : ∀ z, Owner (upd G x .empty) z → z ≠ x ∧ Owner G z := by
        intro z hz; unfold Owner upd at hz
        by_cases e : z = x
        · simp [e] at hz
        · simp [e] at hz; exact ⟨e, hz⟩
      refine ⟨⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩, fun _ _ => rfl⟩
      · intro z hz; obtain ⟨e, hz⟩ := own z hz
        have : m.at_ z ≠ m.at_ x := fun h => e (I.one z x hz (.inl hx) h)
        simpa [upd, this] using I.live z hz
      · intro z w hz hw e; exact I.one z w (own z hz).2 (own w hw).2 e
      · intro z hz
        by_cases e : z = x
        · simp [upd, e] at hz
        · simp [upd, e] at hz; obtain ⟨w, hw, ha⟩ := I.refs z hz
          have w1 : w ≠ x := fun e => by rw [e, hx] at hw; cases hw
          exact ⟨w, by simp [upd, w1, hw], ha⟩
      · intro z k hz
        by_cases e : z = x
        · simp [upd, e] at hz
        · simp [upd, e] at hz; obtain ⟨hk, w, h⟩ := I.regs z k hz
          have : m.at_ z ≠ m.at_ x := fun h' => by rw [h', hv] at h; cases h
          exact ⟨hk, w, by simp [upd, this, h]⟩
      · intro a ha; simp only [upd]; split
        · rfl
        · exact I.fresh a ha
      · intro a w ha
        by_cases e : a = m.at_ x
        · simp [upd, e] at ha
        · simp [upd, e] at ha; obtain ⟨z, hz, h⟩ := I.kept a w ha
          have : z ≠ x := fun e' => e (by rw [← h, e'])
          exact ⟨z, by unfold Owner upd; simp [this]; exact hz, h⟩
      · intro a k w ha
        by_cases e : a = m.at_ x
        · simp [upd, e] at ha
        · simp [upd, e] at ha; exact I.deep a k w ha
    | @put _ x _ v hx =>
      obtain ⟨w, hw⟩ := I.live x (.inl hx)
      simp only [run, hw]
      refine ⟨⟨?_, I.one, I.refs, ?_, ?_, ?_, ?_⟩, fun _ _ => rfl⟩
      · intro z hz; simp only [upd]; split
        · exact ⟨v, rfl⟩
        · exact I.live z hz
      · intro z k hz; obtain ⟨hk, u, h⟩ := I.regs z k hz
        have : m.at_ z ≠ m.at_ x := fun h' => by rw [h', hw] at h; cases h
        exact ⟨hk, u, by simp [upd, this, h]⟩
      · intro a ha
        have : a ≠ m.at_ x := fun e => by have := I.fresh a ha; rw [e, hw] at this; cases this
        simp [upd, this]; exact I.fresh a ha
      · intro a u ha
        by_cases e : a = m.at_ x
        · exact ⟨x, .inl hx, e.symm⟩
        · simp [upd, e] at ha; exact I.kept a u ha
      · intro a k u ha
        by_cases e : a = m.at_ x
        · simp [upd, e] at ha
        · simp [upd, e] at ha; exact I.deep a k u ha
    | use hx =>
      obtain ⟨v, h | ⟨k, h⟩⟩ := I.readable hx <;> simp only [run, h] <;> exact ⟨I, fun _ _ => rfl⟩
    | @seq _ _ a G1 b _ ha hb =>
      have A := ih _ _ _ _ _ ha I
      simp only [run]
      cases e : run n d a m with
      | ok m1 =>
        rw [e] at A
        have B := ih _ _ _ _ _ hb A.1
        simp only [Res.bind]
        cases e2 : run n d b m1 with
        | ok m2 =>
          rw [e2] at B
          refine ⟨B.1, fun y hy => (B.2 y ?_).trans (A.2 y hy)⟩
          exact hy.imp (same_loans ha y).1.2 (same_loans ha y).2.2
        | more => trivial
        | fault => rw [e2] at B; exact B
      | more => trivial
      | fault => rw [e] at A; exact A.elim
    | ifz hx ha hb =>
      obtain ⟨v, h | ⟨k, h⟩⟩ := I.readable hx <;> simp only [run, h] <;> split
      · exact ih _ _ _ _ _ ha I
      · exact ih _ _ _ _ _ hb I
      · exact ih _ _ _ _ _ ha I
      · exact ih _ _ _ _ _ hb I
    | @loop _ x _ s hx hs =>
      have turn : Safe d G G m ((run n d s m).bind (run n d (.loop x s))) := by
        have A := ih _ _ _ _ _ hs I
        cases e : run n d s m with
        | ok m1 =>
          rw [e] at A
          have B := ih _ _ _ _ _ (Ok.loop hx hs) A.1
          simp only [Res.bind]
          cases e2 : run n d (.loop x s) m1 with
          | ok m2 => rw [e2] at B; exact ⟨B.1, fun y hy => (B.2 y hy).trans (A.2 y hy)⟩
          | more => trivial
          | fault => rw [e2] at B; exact B
        | more => trivial
        | fault => rw [e] at A; exact A.elim
      obtain ⟨v, h | ⟨k, h⟩⟩ := I.readable hx <;> simp only [run, h] <;> split
      · exact ⟨I, fun _ _ => rfl⟩
      · exact turn
      · exact ⟨I, fun _ _ => rfl⟩
      · exact turn
    | @lend _ r x _ s G1 hr hx hs =>
      have nxr : x ≠ r := fun e => by subst e; rw [hx] at hr; cases hr
      let Gi := upd (upd G x .lent) r .ref
      have own : ∀ z, Owner Gi z ↔ Owner G z := by
        intro z; unfold Owner; simp only [Gi, upd]
        by_cases e : z = r
        · subst e; simp [hr]
        · by_cases e2 : z = x
          · subst e2; simp [e, hx]
          · simp [e, e2]
      have ner : ∀ z, Owner G z → z ≠ r := fun z hz e => not_owner_empty hr (e ▸ hz)
      have J : Inv d Gi { m with at_ := upd m.at_ r (m.at_ x) } := by
        refine ⟨?_, ?_, ?_, ?_, I.fresh, ?_, I.deep⟩
        · intro z hz; have hz := (own z).1 hz; simpa [upd, ner z hz] using I.live z hz
        · intro z w hz hw e; have hz := (own z).1 hz; have hw := (own w).1 hw
          simp [upd, ner z hz, ner w hw] at e; exact I.one z w hz hw e
        · intro z hz
          by_cases e : z = r
          · exact ⟨x, by simp [Gi, upd, nxr], by simp [upd, nxr, e]⟩
          · by_cases e2 : z = x
            · simp [Gi, upd, e2, nxr] at hz
            · simp [Gi, upd, e, e2] at hz; obtain ⟨w, hw, ha⟩ := I.refs z hz
              have w1 : w ≠ r := ner w (.inr hw)
              exact ⟨w, by simp only [Gi, upd]; split; exact absurd ‹_› w1; split; rfl; exact hw, by simp [upd, w1, e, ha]⟩
        · intro z k hz
          by_cases e : z = r
          · simp [Gi, upd, e] at hz
          · by_cases e2 : z = x
            · simp [Gi, upd, e2, nxr] at hz
            · simp [Gi, upd, e, e2] at hz; simpa [upd, e] using I.regs z k hz
        · intro a v ha; obtain ⟨z, hz, h⟩ := I.kept a v ha
          exact ⟨z, (own z).2 hz, by simp [upd, ner z hz, h]⟩
      have A := ih _ _ _ _ _ hs J
      have S := same_loans hs
      simp only [run]
      cases e : run n d s { m with at_ := upd m.at_ r (m.at_ x) } with
      | more => trivial
      | fault => rw [e] at A; exact A.elim
      | ok m1 =>
        rw [e] at A
        obtain ⟨K, F⟩ := A
        have x1 : G1 x = .lent := (S x).2.2 (by simp [upd, nxr])
        have r1 : G1 r = .ref := (S r).1.2 (by simp [upd])
        have own1 : ∀ z, Owner (upd (upd G1 x .own) r .empty) z ↔ Owner G1 z := by
          intro z; unfold Owner; simp only [upd]
          by_cases e : z = r
          · subst e; simp [r1]
          · by_cases e2 : z = x
            · subst e2; simp [nxr, x1]
            · simp [e, e2]
        refine ⟨⟨fun z hz => K.live z ((own1 z).1 hz), fun z w hz hw => K.one z w ((own1 z).1 hz) ((own1 w).1 hw), ?_, ?_, K.fresh, ?_, K.deep⟩, ?_⟩
        · intro z hz
          by_cases e : z = r
          · simp [upd, e] at hz
          · by_cases e2 : z = x
            · simp [upd, e2, nxr] at hz
            · simp [upd, e, e2] at hz
              have hz0 : G z = .ref := by have := (S z).1.1 hz; simpa [upd, e, e2] using this
              obtain ⟨w, hw, ha⟩ := I.refs z hz0
              have w1 : w ≠ r := ner w (.inr hw)
              have w2 : w ≠ x := fun e => by rw [e, hx] at hw; cases hw
              have w3 : G1 w = .lent := (S w).2.2 (by simp [upd, w1, w2, hw])
              refine ⟨w, by simp [upd, w1, w2, w3], ?_⟩
              rw [F w (.inr (by simp [upd, w1, w2, hw])), F z (.inl (by simp [upd, e, e2, hz0]))]
              simp [upd, w1, e, ha]
        · intro z k hz
          by_cases e : z = r
          · simp [upd, e] at hz
          · by_cases e2 : z = x
            · simp [upd, e2, nxr] at hz
            · simp [upd, e, e2] at hz; exact K.regs z k hz
        · intro a v ha; obtain ⟨z, hz, h⟩ := K.kept a v ha; exact ⟨z, (own1 z).2 hz, h⟩
        · intro z hz
          have z1 : z ≠ r := fun e => by subst e; rw [hr] at hz; simp at hz
          have z2 : z ≠ x := fun e => by subst e; rw [hx] at hz; simp at hz
          rw [F z (by simpa [upd, z1, z2] using hz)]; simp [upd, z1]
    | @again _ r x _ s G1 hr hx hs =>
      have nxr : x ≠ r := fun e => by subst e; rw [hx] at hr; cases hr
      have ner : ∀ z, Owner G z → z ≠ r := fun z hz e => not_owner_empty hr (e ▸ hz)
      have own : ∀ z, Owner (upd G r .ref) z ↔ Owner G z := by
        intro z; unfold Owner; simp only [upd]
        by_cases e : z = r
        · subst e; simp [hr]
        · simp [e]
      have J : Inv d (upd G r .ref) { m with at_ := upd m.at_ r (m.at_ x) } := by
        refine ⟨?_, ?_, ?_, ?_, I.fresh, ?_, I.deep⟩
        · intro z hz; have hz := (own z).1 hz; simpa [upd, ner z hz] using I.live z hz
        · intro z w hz hw e; have hz := (own z).1 hz; have hw := (own w).1 hw
          simp [upd, ner z hz, ner w hw] at e; exact I.one z w hz hw e
        · intro z hz
          by_cases e : z = r
          · obtain ⟨w, hw, ha⟩ := I.refs x hx
            have w1 : w ≠ r := ner w (.inr hw)
            exact ⟨w, by simp [upd, w1, hw], by simp [upd, w1, e, ha]⟩
          · simp [upd, e] at hz; obtain ⟨w, hw, ha⟩ := I.refs z hz
            have w1 : w ≠ r := ner w (.inr hw)
            exact ⟨w, by simp [upd, w1, hw], by simp [upd, w1, e, ha]⟩
        · intro z k hz
          by_cases e : z = r
          · simp [upd, e] at hz
          · simp [upd, e] at hz; simpa [upd, e] using I.regs z k hz
        · intro a v ha; obtain ⟨z, hz, h⟩ := I.kept a v ha
          exact ⟨z, (own z).2 hz, by simp [upd, ner z hz, h]⟩
      have A := ih _ _ _ _ _ hs J
      have S := same_loans hs
      simp only [run]
      cases e : run n d s { m with at_ := upd m.at_ r (m.at_ x) } with
      | more => trivial
      | fault => rw [e] at A; exact A.elim
      | ok m1 =>
        rw [e] at A
        obtain ⟨K, F⟩ := A
        have r1 : G1 r = .ref := (S r).1.2 (by simp [upd])
        have own1 : ∀ z, Owner (upd G1 r .empty) z ↔ Owner G1 z := by
          intro z; unfold Owner; simp only [upd]
          by_cases e : z = r
          · subst e; simp [r1]
          · simp [e]
        refine ⟨⟨fun z hz => K.live z ((own1 z).1 hz), fun z w hz hw => K.one z w ((own1 z).1 hz) ((own1 w).1 hw), ?_, ?_, K.fresh, ?_, K.deep⟩, ?_⟩
        · intro z hz
          by_cases e : z = r
          · simp [upd, e] at hz
          · simp [upd, e] at hz; obtain ⟨w, hw, ha⟩ := K.refs z hz
            have w1 : w ≠ r := fun e => by rw [e, r1] at hw; cases hw
            exact ⟨w, by simp [upd, w1, hw], ha⟩
        · intro z k hz
          by_cases e : z = r
          · simp [upd, e] at hz
          · simp [upd, e] at hz; exact K.regs z k hz
        · intro a v ha; obtain ⟨z, hz, h⟩ := K.kept a v ha; exact ⟨z, (own1 z).2 hz, h⟩
        · intro z hz
          have z1 : z ≠ r := fun e => by subst e; rw [hr] at hz; simp at hz
          rw [F z (by simpa [upd, z1] using hz)]; simp [upd, z1]
    | @arena _ _ s G1 hs =>
      have J : Inv (d + 1) G m :=
        ⟨I.live, I.one, I.refs, fun x k h => ⟨Nat.le_succ_of_le (I.regs x k h).1, (I.regs x k h).2⟩, I.fresh, I.kept,
          fun a k v h => Nat.le_succ_of_le (I.deep a k v h)⟩
      have A := ih _ _ _ _ _ hs J
      simp only [run]
      cases e : run n (d + 1) s m with
      | more => trivial
      | fault => rw [e] at A; exact A.elim
      | ok m1 =>
        rw [e] at A
        obtain ⟨K, F⟩ := A
        have keep : ∀ z t, t ≠ .empty → forget (d + 1) G1 z = t → G1 z = t ∧ t ≠ .reg (d + 1) := by
          intro z t ht h; unfold forget at h
          split at h
          · exact absurd h.symm ht
          · next n => exact ⟨h, h ▸ n⟩
        have back : ∀ z t, t ≠ .reg (d + 1) → G1 z = t → forget (d + 1) G1 z = t := by
          intro z t ht h; unfold forget; rw [h]; simp [ht]
        have own : ∀ z, Owner (forget (d + 1) G1) z → Owner G1 z := fun z hz =>
          hz.imp (fun h => (keep z _ (by simp) h).1) (fun h => (keep z _ (by simp) h).1)
        refine ⟨⟨?_, fun z w hz hw => K.one z w (own z hz) (own w hw), ?_, ?_, ?_, ?_, ?_⟩, F⟩
        · intro z hz; obtain ⟨v, h⟩ := K.live z (own z hz); exact ⟨v, by simp [sweep, h]⟩
        · intro z hz; obtain ⟨w, hw, ha⟩ := K.refs z (keep z _ (by simp) hz).1
          exact ⟨w, back w _ (by simp) hw, ha⟩
        · intro z k hz; obtain ⟨h1, h2⟩ := keep z _ (by simp) hz
          obtain ⟨hk, v, h⟩ := K.regs z k h1
          have ne : k ≠ d + 1 := fun e => h2 (by rw [e])
          exact ⟨by omega, v, by simp [sweep, h, ne]⟩
        · intro a ha; simp [sweep, K.fresh a ha]
        · intro a v ha
          simp only [sweep] at ha
          split at ha
          · split at ha <;> cases ha
          · obtain ⟨z, hz, h⟩ := K.kept a v ha
            exact ⟨z, hz.imp (back z _ (by simp)) (back z _ (by simp)), h⟩
        · intro a k v ha
          simp only [sweep] at ha
          split at ha
          · next j w hj =>
            split at ha
            · cases ha
            · next ne => cases ha; have := K.deep a _ _ hj; omega
          · next h => exact absurd ha (h k v)

def start : Mem := ⟨fun _ => 0, fun _ => .free, 0⟩
def nothing : Nat → St := fun _ => .empty

theorem start_good : Inv 0 nothing start := by
  refine ⟨?_, ?_, ?_, ?_, fun _ _ => rfl, ?_, ?_⟩ <;> intros <;> simp_all [Owner, nothing, start]

/-- No accepted program ever touches memory that is not there. -/
theorem never_faults (h : Ok 0 nothing s G) (n : Nat) : run n 0 s start ≠ .fault := by
  intro e
  have := rules_are_sound n 0 _ _ s start h start_good
  rw [e] at this; exact this

/-- A program that ends with no name in use leaves nothing behind, its own memory and that of its arenas. -/
theorem nothing_left (h : Ok 0 nothing s nothing) (noZero : ∀ a k v, m.heap a = .reg k v → 0 < k) (e : run n 0 s start = .ok m) :
    ∀ a, m.heap a = .free := by
  intro a
  have := rules_are_sound n 0 _ _ s start h start_good
  rw [e] at this
  cases c : m.heap a with
  | free => rfl
  | own v => obtain ⟨x, hx, _⟩ := this.1.kept a v c; simp [Owner, nothing] at hx
  | reg k v => have := this.1.deep a k v c; have := noZero a k v c; omega

/-! ## The rules refuse what they have to refuse -/
/-- read after a drop -/
example : ¬ ∃ G, Ok 0 nothing (.seq (.new 0 5) (.seq (.drop 0) (.use 0))) G := by
  rintro ⟨G, h⟩; cases h with | seq h1 h2 => cases h2 with | seq h2 h3 => cases h2; cases h3 with | use h => exact h (by simp [upd])
/-- two drops -/
example : ¬ ∃ G, Ok 0 nothing (.seq (.new 0 5) (.seq (.drop 0) (.drop 0))) G := by
  rintro ⟨G, h⟩; cases h with | seq h1 h2 => cases h2 with | seq h2 h3 => cases h2; cases h3 with | drop h => simp [upd] at h
/-- and those two do fault when they run -/
example : run 9 0 (.seq (.new 0 5) (.seq (.drop 0) (.use 0))) start = .fault := by simp [run, Res.bind, start, upd]
example : run 9 0 (.seq (.new 0 5) (.seq (.drop 0) (.drop 0))) start = .fault := by simp [run, Res.bind, start, upd]

end LumeMem

#print axioms LumeMem.rules_are_sound
#print axioms LumeMem.never_faults
#print axioms LumeMem.nothing_left
