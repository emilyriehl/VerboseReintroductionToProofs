import Game.Metadata
open Lean Meta Elab Tactic Verbose Verbose.English

/-! ## 1. `By h we choose …` with Mathlib's plain `choose` (Verbose hard-codes `choose!`) -/
def gameChooseTac (fact : Term) (news : Array MaybeTypedIdent) : TacticM Unit := withMainContext do
  for new in news do checkName new.1
  let applied_fact_expr : Expr ← elabTerm fact none
  if news.isEmpty then throwError ← needName
  let new_names := news.toList.map fun ⟨name, expectedType?⟩ => ⟨.missing, name, expectedType?⟩
  -- `false`: do not insist on `Nonempty` instances (Verbose passes `true`, i.e. `choose!`)
  let newGoal : MVarId ← Mathlib.Tactic.Choose.elabChoose false (some applied_fact_expr) new_names (.failure []) (← getMainGoal)
  newGoal.withContext do
  let mut newerGoal : MVarId := newGoal
  for new in news[1:] do
    if let (n, some t) := new then
      let decl ← newerGoal.withContext do getLocalDeclFromUserName n
      newerGoal := ← newerGoal.changeLocalDecl decl.fvarId (← elabTerm t none)
  replaceMainGoal [newerGoal]

elab (priority := high) "By " e:maybeApplied " we choose " colGt news:newStuff : tactic => do
  gameChooseTac (← maybeAppliedToTerm e) (newStuffToArray news)

-- nameless form, as the game already has for `we get`
elab (priority := low) "By " e:maybeApplied " we choose " colGt news:newObjectNameLess : tactic => do
  gameChooseTac (← maybeAppliedToTerm e) (newObjectNameLessToArray news)

example {A B : Type} (f : A → B) (inj : ∀ x y : A, f x = f y → x = y) (surj : ∀ b : B, ∃ x : A, f x = b) :
    ∃ g : B → A, (∀ a : A, g (f a) = a) ∧ (∀ b : B, f (g b) = b) := by
  By surj we choose g such that (hg : ∀ b : B, f (g b) = b)
  Let's prove that g works
  Let's first prove that ∀ a : A, g (f a) = a
  Fix x : A
  We apply inj
  We apply hg
  Let's now prove that ∀ b : B, f (g b) = b
  We conclude by hg

example {A B : Type} (f : A → B) (surj : ∀ b : B, ∃ x : A, f x = b) :
    ∃ g : B → A, ∀ b : B, f (g b) = b := by
  By surj we choose g such that ∀ b : B, f (g b) = b
  Let's prove that g works
  done   -- shows the automatic name of the fact

/-! ## 2. "function extensionality" variants -/
section V1
syntax "function" " extensionality" : term   -- two atoms
macro_rules | `(function extensionality) => `(funext)
example {A B : Type} {f g : A → B} (p : ∀ x : A, f x = g x) : f = g := by
  By function extensionality it suffices to prove that ∀ x : A, f x = g x
  Fix x : A
  We conclude by p applied to x
end V1

section V2  -- tactic-level sentence, no term token at all
macro "By function extensionality it suffices to prove that " t:term : tactic =>
  `(tactic| By funext it suffices to prove that $t)
example {A B : Type} {f g : A → B} (p : ∀ x : A, f x = g x) : f = g := by
  By function extensionality it suffices to prove that ∀ x : A, f x = g x
  Fix x : A
  We conclude by p applied to x
end V2

section V3  -- does a word not starting with `fun` work as a two-word term?
syntax "extensionality of functions" : term
macro_rules | `(extensionality of functions) => `(funext)
example {A B : Type} {f g : A → B} (p : ∀ x : A, f x = g x) : f = g := by
  By extensionality of functions it suffices to prove that ∀ x : A, f x = g x
  Fix x : A
  We conclude by p applied to x
end V3

/-! ## 3. Evaluating an equation of functions (corrected test) -/
syntax:max term:max " evaluated at " term:max : term
macro_rules | `($h evaluated at $a) => `(congrFun $h $a)
example {A B : Type} (f : A → A → B) (n : B → B) (a₀ : A) (p₀ : f a₀ = fun a ↦ n (f a a)) :
    n (f a₀ a₀) = f a₀ a₀ := by
  Claim q : f a₀ a₀ = n (f a₀ a₀) from p₀ evaluated at a₀
  We rewrite using ← q
  We conclude by rfl

/-! ## 4. Does `help` still describe the goal after the new sentences? (smoke) -/
example {P Q : Prop} (h : P ∧ Q) : Q ∧ P := by
  help
  We conclude by h.2 and h.1
