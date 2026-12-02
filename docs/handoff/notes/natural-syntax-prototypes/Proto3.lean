import Game.Metadata
open Lean Meta Elab Tactic Verbose Verbose.English

/-! ## Classical World 3 without `Or.inl`/`Or.inr` nests: choose disjuncts by statement -/
elab "We" " conclude by " a:term " and " b:term : tactic => do
  evalTactic (← `(tactic| exact ⟨$a, $b⟩))

example {P Q : Prop} (np : ¬ P) (q : Q) : (P ∧ Q) ∨ (P ∧ ¬ Q) ∨ (¬ P ∧ Q) ∨ (¬ P ∧ ¬ Q) := by
  Let's prove that (P ∧ ¬ Q) ∨ (¬ P ∧ Q) ∨ (¬ P ∧ ¬ Q)
  Let's prove that (¬ P ∧ Q) ∨ (¬ P ∧ ¬ Q)
  Let's prove that ¬ P ∧ Q
  We conclude by np and q

/-! ## Excluded middle via Verbose's own sentence, no `Classical.em` -/
example {P Q : Prop} : (P ∧ Q) ∨ (P ∧ ¬ Q) ∨ (¬ P ∧ Q) ∨ (¬ P ∧ ¬ Q) := by
  We discuss depending on whether P or ¬ P
  all_goals sorry

/-! ## Synonym naming the axiom of choice explicitly -/
syntax "By the axiom of choice and " maybeApplied " we choose " newStuff : tactic
macro_rules | `(tactic| By the axiom of choice and $e:maybeApplied we choose $n:newStuff) => `(tactic| By $e:maybeApplied we choose $n:newStuff)
example (f : ℕ → ℕ) (surj : ∀ b : ℕ, ∃ x : ℕ, f x = b) : ∃ g : ℕ → ℕ, ∀ b : ℕ, f (g b) = b := by
  By the axiom of choice and surj we choose g such that (hg : ∀ b : ℕ, f (g b) = b)
  Let's prove that g works
  We conclude by hg

/-! ## `⟨⟩ : True` -/
syntax "the trivial proof" : term
macro_rules | `(the trivial proof) => `(True.intro)
example (tr : True → False) : False := by
  We conclude by tr applied to the trivial proof

/-! ## Non-reserved words: does `&"word"` keep the word usable as an identifier? -/
syntax "the " &"second" " half of " term:max : term
macro_rules | `(the second half of $t) => `(($t).2)
def second : ℕ := 2   -- must still parse as an identifier
example {P Q : Prop} (h : P ∧ Q) : Q := by
  We conclude by the second half of h
#eval second
