import Game.Metadata
open Lean Meta Elab Tactic Verbose Verbose.English

elab "Let's" " define " n:ident " : " ty:term " by cases on its input " x:ident : tactic => do
  evalTactic (← `(tactic| refine (let $n:ident : $ty := fun $x:ident ↦ ?_; ?_)))
  evalTactic (← `(tactic| Let's consider all cases for $x:ident))

-- a predecessor-like function on ℕ defined by cases, then used
example : ∃ f : ℕ → ℕ, ∀ k : ℕ, f (k + 1) = k := by
  Let's define f : ℕ → ℕ by cases on its input n
  Let's first consider the case where n is zero
  Let's use 0
  Let's next consider the case where n is succ k
  Let's use k
  Let's prove that f works
  Fix k : ℕ
  We conclude by rfl

syntax "the trivial proof" : term
macro_rules | `(the trivial proof) => `(True.intro)
example (tr : True → False) : False := by
  We conclude by tr applied to the trivial proof
