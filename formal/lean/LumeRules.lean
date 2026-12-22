/-
  formal/lean/LumeRules.lean: the rules of Lume's kernel (`compiler/lcert.src`) are right, checked by Lean.

  `lean formal/lean/LumeRules.lean`: silence but for the axioms at the end means that every proof was accepted.

  LumeCert.lean confirms each case of an induction, of a termination or of a transition system one by one. That those cases are
  ENOUGH is what is proven here. This says the rules are right. It does not say that the code of lcert.src follows them: that
  takes contracts and laws over lcert.src itself, which it does not have today.
-/
namespace LumeRules

/-! ## Induction -/
/-- `induction-list`: the empty list, and one element more. -/
theorem list_rule {α : Type} (P : List α → Prop) (base : P []) (step : ∀ h t, P t → P (h :: t)) : ∀ l, P l
  | [] => base
  | h :: t => step h t (list_rule P base step t)

/-- `induction-adt`: any type of the language is a tree whose nodes carry a constructor's number, data and the parts of the same type.
    One case for each constructor, with the law assumed of its parts, is enough. -/
inductive Tree (α : Type) where
  | node : Nat → α → List (Tree α) → Tree α

theorem adt_rule {α : Type} (P : Tree α → Prop) (cases : ∀ c d ts, (∀ t, t ∈ ts → P t) → P (.node c d ts)) (t : Tree α) : P t :=
  match t with
  | .node c d ts => cases c d ts fun s _ => adt_rule P cases s

/-! ## Termination -/
/-- What `(terminates f (measure m..) (call H a..))` asks of a call: the measures fall in the order of a dictionary, and the one that
    falls was not negative. -/
def Falls : List Int → List Int → Prop
  | a :: as, m :: ms => as.length = ms.length ∧ ((a < m ∧ 0 ≤ m) ∨ (a = m ∧ Falls as ms))
  | _, _ => False

theorem falls_ends : ∀ (n : Nat) (l : List Int), l.length = n → Acc Falls l
  | 0, [], _ => ⟨_, fun y h => by cases y <;> exact h.elim⟩
  | 0, _ :: _, h => by simp at h
  | n + 1, [], h => by simp at h
  | n + 1, m :: ms, hl => by
    have len : ms.length = n := by simpa using hl
    -- on the first measure, and for each value of it on the rest
    have go : ∀ (k : Nat) (m : Int), m.toNat < k ∨ m < 0 → ∀ ms : List Int, ms.length = n → Acc Falls (m :: ms) := by
      intro k
      induction k with
      | zero =>
        intro m hm ms len
        have neg : m < 0 := by omega
        induction falls_ends n ms len with
        | intro ms _ ih =>
          refine ⟨_, fun y hy => ?_⟩
          match y, hy with
          | a :: as, ⟨e, .inl h⟩ => omega
          | a :: as, ⟨e, .inr ⟨same, h⟩⟩ => rw [same]; exact ih as h (e.trans len)
      | succ k ihk =>
        intro m hm ms len
        induction falls_ends n ms len with
        | intro ms _ ih =>
          refine ⟨_, fun y hy => ?_⟩
          match y, hy with
          | a :: as, ⟨e, .inl h⟩ => exact ihk a (by omega) as (e.trans len)
          | a :: as, ⟨e, .inr ⟨same, h⟩⟩ => rw [same]; exact ih as h (e.trans len)
    exact go (m.toNat + 1) m (.inl (Nat.lt_succ_self _)) ms len

/-- No run calls itself for ever when every call makes the measures fall. -/
theorem termination_rule {State : Type} (measure : State → List Int) (run : Nat → State)
    (falls : ∀ i, Falls (measure (run (i + 1))) (measure (run i))) : False := by
  have go : ∀ l, Acc Falls l → ∀ i, measure (run i) = l → False := by
    intro l h
    induction h with
    | intro l _ ih => intro i e; exact ih _ (e ▸ falls i) (i + 1) rfl
  exact go _ (falls_ends _ _ rfl) 0 rfl

/-! ## Transition systems -/
/-- `temporal-always`: true at the start and kept by a step, true for ever. -/
theorem always_rule {S : Type} (P : S → Prop) (step : S → S → Prop) (run : Nat → S)
    (init : P (run 0)) (keep : ∀ s t, P s → step s t → P t) (go : ∀ i, step (run i) (run (i + 1))) : ∀ i, P (run i)
  | 0 => init
  | i + 1 => keep _ _ (always_rule P step run init keep go i) (go i)

/-- `temporal-eventually`: while the goal is not reached a measure that is not negative falls, so it is reached. -/
theorem eventually_rule {S : Type} (Q : S → Prop) (m : S → Int) (run : Nat → S)
    (down : ∀ i, ¬ Q (run i) → 0 ≤ m (run i) ∧ m (run (i + 1)) < m (run i)) : ∃ i, Q (run i) := by
  refine Classical.byContradiction fun no => ?_
  have never : ∀ i, ¬ Q (run i) := fun i h => no ⟨i, h⟩
  have low : ∀ i : Nat, m (run i) ≤ m (run 0) - i := by
    intro i
    induction i with
    | zero => omega
    | succ i ih => have := (down i (never i)).2; omega
  have a := low ((m (run 0)).toNat + 1)
  have b := (down ((m (run 0)).toNat + 1) (never _)).1
  omega

/-! ## Arithmetic -/
/-- One step of the elimination of a variable (Fourier-Motzkin): facts scaled by numbers that are not negative may be added. -/
theorem combine_rule (k l a b : Int) (hk : 0 ≤ k) (hl : 0 ≤ l) (ha : 0 ≤ a) (hb : 0 ≤ b) : 0 ≤ k * a + l * b :=
  Int.add_nonneg (Int.mul_nonneg hk ha) (Int.mul_nonneg hl hb)
/-- What the elimination ends on: a negative constant that should not be negative. -/
theorem refute_rule (c : Int) (neg : c < 0) (h : 0 ≤ c) : False := by omega
/-- Dividing a fact by a factor of all its coefficients rounds the constant down: no integer is lost. -/
theorem tighten_rule (g x c : Int) (hg : 0 < g) (h : 0 ≤ g * x + c) : 0 ≤ x + c / g := by
  have e := Int.ediv_add_emod c g
  have u := Int.emod_lt_of_pos c hg
  refine Classical.byContradiction fun no => ?_
  have s : x + c / g + 1 ≤ 0 := by omega
  have p : g * (x + c / g + 1) ≤ g * 0 := Int.mul_le_mul_of_nonneg_left s (Int.le_of_lt hg)
  rw [Int.mul_add, Int.mul_add] at p
  omega
theorem square_rule (x : Int) : 0 ≤ x * x := by
  rcases Int.le_total 0 x with h | h
  · exact Int.mul_nonneg h h
  · exact Int.mul_nonneg_of_nonpos_of_nonpos h h
/-- The product of two distances to a bound (McCormick). -/
theorem product_rule (x y a b : Int) (hx : a ≤ x) (hy : b ≤ y) : a * y + x * b - a * b ≤ x * y := by
  have h : 0 ≤ (x - a) * (y - b) := Int.mul_nonneg (by omega) (by omega)
  rw [Int.sub_mul, Int.mul_sub, Int.mul_sub] at h
  omega

/-! ## Memory -/
/-- `array_store` read back at the same place and at another one. -/
def store (h : Int → Int) (i v : Int) : Int → Int := fun j => if j = i then v else h j
theorem read_same (h : Int → Int) (i v : Int) : store h i v i = v := by simp [store]
theorem read_other (h : Int → Int) (i j v : Int) (d : j ≠ i) : store h i v j = h j := by simp [store, d]
/-- `sep_conj`: a write to one of two separate parts leaves the other as it was. -/
theorem frame_rule (h : Int → Int) (i v : Int) (Other : Int → Prop) (apart : ¬ Other i) : ∀ j, Other j → store h i v j = h j :=
  fun j hj => read_other h i j v fun e => apart (e ▸ hj)

end LumeRules

#print axioms LumeRules.list_rule
#print axioms LumeRules.adt_rule
#print axioms LumeRules.termination_rule
#print axioms LumeRules.always_rule
#print axioms LumeRules.eventually_rule
#print axioms LumeRules.tighten_rule
#print axioms LumeRules.product_rule
#print axioms LumeRules.frame_rule
