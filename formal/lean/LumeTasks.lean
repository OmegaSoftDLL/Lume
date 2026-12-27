/-
  formal/lean/LumeTasks.lean: tasks that own what they touch.

  `lean formal/lean/LumeTasks.lean`: silence but for the axioms at the end means that every proof was accepted.

  Lume lets a value into a task only when it is given up to it, or when nobody may change it. Here that is `Apart`: what one task writes, no other
  reads or writes. The proof says what it buys: there is no race, and whatever order the machine runs the steps in, the memory at the end is the same.
  A message on a channel moves the ownership of a place: it is the only way a place changes hands.

  It is a model written by hand. It is not made from the compiler, and no proof here ties it to the code of lumec.
-/
namespace LumeTasks

abbrev Mem := Nat → Int

/-- One step of a task: it reads places and writes one of them with what it computes. -/
structure Step where
  reads : List Nat
  write : Nat
  f : List Int → Int

def Step.run (s : Step) (m : Mem) : Mem := fun a => if a = s.write then s.f (s.reads.map m) else m a

/-- Two steps touch nothing in common that one of them writes. -/
def Free (s t : Step) : Prop := s.write ≠ t.write ∧ s.write ∉ t.reads ∧ t.write ∉ s.reads

theorem map_same (l : List Nat) (m m' : Mem) (h : ∀ a, a ∈ l → m' a = m a) : l.map m' = l.map m := by
  induction l with
  | nil => rfl
  | cons a l ih => simp [h a (by simp), ih fun b hb => h b (by simp [hb])]

/-- Steps that are free of each other may change places. -/
theorem swap (s t : Step) (h : Free s t) (m : Mem) : t.run (s.run m) = s.run (t.run m) := by
  obtain ⟨h1, h2, h3⟩ := h
  have a : t.reads.map (s.run m) = t.reads.map m := map_same _ _ _ fun a ha => by
    have : a ≠ s.write := fun e => h2 (e ▸ ha)
    simp [Step.run, this]
  have b : s.reads.map (t.run m) = s.reads.map m := map_same _ _ _ fun a ha => by
    have : a ≠ t.write := fun e => h3 (e ▸ ha)
    simp [Step.run, this]
  funext x
  by_cases e1 : x = t.write
  · have : x ≠ s.write := fun e => h1 (e.symm.trans e1)
    have h1' : ¬ t.write = s.write := fun e => h1 e.symm
    simp [Step.run, e1, h1', a]
  · by_cases e2 : x = s.write
    · simp [Step.run, e2, b, h1] 
    · simp [Step.run, e1, e2]

def runAll (l : List Step) (m : Mem) : Mem := l.foldl (fun m s => s.run m) m

theorem runAll_append (a b : List Step) (m : Mem) : runAll (a ++ b) m = runAll b (runAll a m) := by simp [runAll]

/-- One task goes past the steps of another that is free of it. -/
theorem past (s : Step) : ∀ (l : List Step), (∀ t, t ∈ l → Free s t) → ∀ m, runAll l (s.run m) = s.run (runAll l m)
  | [], _, _ => rfl
  | t :: l, h, m => by
    show runAll l (t.run (s.run m)) = s.run (runAll l (t.run m))
    rw [swap s t (h t (by simp))]
    exact past s l (fun u hu => h u (by simp [hu])) _

/-- `Mix a b l`: `l` is the steps of `a` and of `b`, each in its order, one between the other in any way. -/
inductive Mix : List Step → List Step → List Step → Prop where
  | nil : Mix [] [] []
  | left : Mix a b l → Mix (s :: a) b (s :: l)
  | right : Mix a b l → Mix a (s :: b) (s :: l)

/-- **No race**: two tasks that own what they touch end in the same memory in every order of their steps. -/
theorem any_order (h : Mix a b l) (apart : ∀ s, s ∈ a → ∀ t, t ∈ b → Free s t) (m : Mem) : runAll l m = runAll b (runAll a m) := by
  induction h generalizing m with
  | nil => rfl
  | left _ ih => exact ih (fun s hs t ht => apart s (by simp [hs]) t ht) _
  | @right a b l s hm ih =>
    show runAll l (s.run m) = runAll b (s.run (runAll a m))
    rw [ih (fun u hu t ht => apart u hu t (by simp [ht]))]
    refine congrArg (runAll b) (past s a (fun u hu => ?_) m)
    have f := apart u hu s (by simp)
    exact ⟨f.1.symm, f.2.2, f.2.1⟩

/-- Any number of tasks: the steps of all of them, mixed in any way. -/
inductive MixAll : List (List Step) → List Step → Prop where
  | nil : MixAll [] []
  | cons : MixAll ts r → Mix t r l → MixAll (t :: ts) l

theorem mix_mem (h : Mix a b l) : ∀ s, s ∈ l ↔ s ∈ a ∨ s ∈ b := by
  induction h with
  | nil => simp
  | left _ ih => intro s; simp [ih, or_assoc]
  | right _ ih => intro s; simp [ih]; constructor <;> (rintro (h | h | h) <;> simp [h])

theorem mixAll_mem (h : MixAll ts l) : ∀ s, s ∈ l → ∃ t, t ∈ ts ∧ s ∈ t := by
  induction h with
  | nil => simp
  | cons _ hm ih =>
    intro s hs
    rcases (mix_mem hm s).1 hs with h | h
    · exact ⟨_, by simp, h⟩
    · obtain ⟨t, ht, hs⟩ := ih s h; exact ⟨t, by simp [ht], hs⟩

def Apart : List (List Step) → Prop
  | [] => True
  | t :: ts => (∀ u, u ∈ ts → ∀ s, s ∈ t → ∀ r, r ∈ u → Free s r) ∧ Apart ts

/-- **What `par` answers does not depend on the machine**: every order of the steps of tasks that are apart gives the memory of running the tasks one after the other. -/
theorem same_answer (h : MixAll ts l) (ap : Apart ts) (m : Mem) : runAll l m = runAll ts.flatten m := by
  induction h generalizing m with
  | nil => rfl
  | @cons ts r t l hr hm ih =>
    rw [any_order hm (fun s hs u hu => ?_) m, List.flatten_cons, runAll_append, ih ap.2]
    obtain ⟨v, hv, hu⟩ := mixAll_mem hr u hu
    exact ap.1 v hv s hs u hu

/-! ## Who owns a place: tasks, channels -/
/-- What happens in a program of tasks, as ownership sees it. -/
inductive Ev where
  /-- the task reads or writes the place -/
  | touch (t a : Nat)
  /-- the task gives the place to a channel, and forgets it -/
  | send (t a : Nat)
  /-- the task takes the place from the channel -/
  | recv (t a : Nat)

/-- Who holds a place: a task, or a channel on the way. -/
inductive Holder where
  | task (t : Nat) | channel
  deriving DecidableEq

/-- What the compiler lets through: only who holds a place touches it or sends it. -/
def step (h : Nat → Option Holder) : Ev → Option (Nat → Option Holder)
  | .touch t a => if h a = some (.task t) then some h else none
  | .send t a => if h a = some (.task t) then some (fun b => if b = a then some .channel else h b) else none
  | .recv t a => if h a = some .channel then some (fun b => if b = a then some (.task t) else h b) else none
def steps (h : Nat → Option Holder) : List Ev → Option (Nat → Option Holder)
  | [] => some h
  | e :: es => (step h e).bind fun h' => steps h' es

/-- **Between two tasks that touch the same place there is always a message**: the second one had it from a channel after the first one was done. -/
theorem handed_over : ∀ (es : List Ev) (h h' : Nat → Option Holder) (t u a : Nat), t ≠ u → h a = some (.task t) →
    steps h (es ++ [.touch u a]) = some h' → Ev.recv u a ∈ es
  | es, h, h', t, u, a, ne, ha, hs => by
    -- who holds it at the end is `u`; it changes hands to a task only by a `recv`
    have key : ∀ (es : List Ev) (h : Nat → Option Holder), h a ≠ some (.task u) → steps h (es ++ [.touch u a]) = some h' → Ev.recv u a ∈ es := by
      intro es
      induction es with
      | nil => intro h hn hs; simp [steps, step, hn] at hs
      | cons e es ih =>
        intro h hn hs
        simp only [List.cons_append, steps] at hs
        cases e with
        | touch v b =>
          simp only [step] at hs
          split at hs
          · simp at hs; exact List.mem_cons_of_mem _ (ih h hn hs)
          · simp at hs
        | send v b =>
          simp only [step] at hs
          split at hs
          · simp at hs
            refine List.mem_cons_of_mem _ (ih _ ?_ hs)
            by_cases e : a = b
            · simp [e]
            · simp [e, hn]
          · simp at hs
        | recv v b =>
          simp only [step] at hs
          split at hs
          · simp at hs
            by_cases e : a = b
            · by_cases e2 : v = u
              · subst e; subst e2; simp
              · refine List.mem_cons_of_mem _ (ih _ ?_ hs); simp [e, e2]
            · refine List.mem_cons_of_mem _ (ih _ ?_ hs); simp [e, hn]
          · simp at hs
    refine key es h ?_ hs
    rw [ha]; intro e; cases e; exact ne rfl

/-! ## The rule is needed: two tasks that write the same place do not have one answer -/
def one : Step := ⟨[], 0, fun _ => 1⟩
def two : Step := ⟨[], 0, fun _ => 2⟩
example : runAll [one, two] (fun _ => 0) 0 ≠ runAll [two, one] (fun _ => 0) 0 := by decide
example : ¬ Free one two := fun h => h.1 rfl

end LumeTasks

#print axioms LumeTasks.any_order
#print axioms LumeTasks.same_answer
#print axioms LumeTasks.handed_over
