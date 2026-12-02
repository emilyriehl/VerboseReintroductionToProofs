import Game.Metadata

/-! Prototype phrasings for the "natural syntax" plan. Each section is independent;
`#guard_msgs`-free so that every failure is visible in one run. -/

open Lean Meta Elab Tactic Verbose.English

/-! ## A. Named principles as multi-word terms

Order matters: the alias `extensionality` must be declared and used *before* the two-word phrase
below, because declaring the phrase reserves the word `extensionality` as a token. The single
atom `syntax "function extensionality" : term` does not parse at all ("unexpected token
'extensionality'"); two atoms do (see also `Proto2.lean` V1–V3). -/
alias extensionality := funext

example {A B : Type} {f g : A → B} (p : ∀ x : A, f x = g x) : f = g := by
  By extensionality it suffices to prove that ∀ x : A, f x = g x
  Fix x : A
  We conclude by p applied to x

syntax "function" " extensionality" : term      -- not: syntax "function extensionality" : term
macro_rules | `(function extensionality) => `(funext)
syntax "the law of excluded middle" : term
macro_rules | `(the law of excluded middle) => `(Classical.em)

example {A B : Type} {f g : A → B} (p : ∀ x : A, f x = g x) : f = g := by
  By function extensionality it suffices to prove that ∀ x : A, f x = g x
  Fix x : A
  We conclude by p applied to x

example {P : Prop} : P ∨ ¬ P := by
  We conclude by the law of excluded middle applied to P

example {P Q : Prop} : (P ∧ Q) ∨ (P ∧ ¬ Q) ∨ (¬ P ∧ Q) ∨ (¬ P ∧ ¬ Q) := by
  Claim lemP : P ∨ ¬ P from the law of excluded middle applied to P
  We discuss depending on whether Q or ¬ Q
  all_goals sorry

/-! ## B. Components of a pair / conjunction -/
syntax "the first component of " term:max : term
macro_rules | `(the first component of $t) => `(($t).1)
syntax "the second component of " term:max : term
macro_rules | `(the second component of $t) => `(($t).2)

example {P Q : Prop} (h : P ∧ Q) : Q := by
  We conclude by the second component of h

example {A B : Type} (p : A × B) : B := by
  Let's use the second component of p

/-! ## C. `We conclude by a and b` for pairs -/
elab "We" " conclude by " a:term " and " b:term : tactic => do
  evalTactic (← `(tactic| exact ⟨$a, $b⟩))

example {P Q : Prop} (h : P ∧ Q) : Q ∧ P := by
  We conclude by h.2 and h.1

example {P Q : Prop} (h : P ∧ Q) : Q ∧ P := by
  We conclude by the second component of h and the first component of h

example {A B : Type} (a : A) (b : B) : A × B := by
  We conclude by a and b

/-! ## D. `rfl` -/
alias reflexivity := rfl
macro "Both sides are equal by definition" : tactic => `(tactic| rfl)
macro "This holds by definition" : tactic => `(tactic| rfl)

example (n : ℕ) : n + 0 = n := by
  We conclude by reflexivity

example {A B : Type} (f : A → B) : (fun a ↦ f a) = f := by
  Both sides are equal by definition

example : (true && false) = false := by
  This holds by definition

/-! ## E. Functions without `fun ↦` -/
syntax "the function sending " ident " to " term : term
macro_rules | `(the function sending $x to $e) => `(fun $x ↦ $e)

example {A B C : Type} (f : A → B) (g : B → C) : A → C := by
  Let's use the function sending a to g (f a)

example {A : Type} (n : ℕ → ℕ) : ∃ h : ℕ → ℕ, ∀ k, h k = n (n k) := by
  Set h : ℕ → ℕ := the function sending k to n (n k)
  Let's prove that h works
  Fix k : ℕ
  We conclude by rfl

/-! ## F. Cases of a disjunction / sum by the proposition or type, not the constructor name -/
elab "Let's" (ppSpace caseOrder)? " consider the case where " x:ident " : " t:term : tactic => withMainContext do
  -- If nothing has been split yet, split the hypothesis whose disjunct / summand matches `t`.
  let blocked ← (← getGoals).filterM fun g => do
    return (← instantiateMVars (← g.getType)).isAppOfArity ``CaseBlocker 2
  if blocked.isEmpty then
    let tE ← elabTerm t none
    let mut found : Option Name := none
    for decl in (← getLCtx) do
      if decl.isImplementationDetail then continue
      let ty ← whnf decl.type
      if ty.isAppOfArity ``Or 2 ∨ ty.isAppOfArity ``Sum 2 then
        if (← isDefEq (ty.getArg! 0) tE) ∨ (← isDefEq (ty.getArg! 1) tE) then
          found := some decl.userName; break
    let some h := found | throwError "No hypothesis offers {t} as one of its cases."
    evalTactic (← `(tactic| Let's consider all cases for $(mkIdent h):ident))
  -- Try each blocked goal: announce it and see whether the introduced piece has type `t`.
  let goals ← getGoals
  for g in goals do
    let ty ← instantiateMVars (← g.getType)
    unless ty.isAppOfArity ``CaseBlocker 2 do continue
    let s ← saveState
    try
      setGoals [g]
      evalTactic (← `(tactic| apply CaseBlocker.mk))
      evalTactic (← `(tactic| intro $x:ident))
      let ok ← withMainContext do
        let some d := (← getLCtx).findFromUserName? x.getId | pure false
        let tE ← elabTerm t none
        isDefEq d.type tE
      if ok then
        let rest ← pure (goals.filter (· != g))
        setGoals ((← getGoals) ++ rest)
        return
      else s.restore
    catch _ => s.restore
  throwError "There is no remaining case where {x.getId} : {t}."

example {P Q : Prop} (h : P ∨ Q) : Q ∨ P := by
  Let's first consider the case where p : P
  Let's prove that P
  We conclude by p
  Let's next consider the case where q : Q
  Let's prove that Q
  We conclude by q

example {A B : Type} (s : A ⊕ B) : B ⊕ A := by
  Let's first consider the case where b : B
  Let's construct an element of B
  Let's use b
  Let's next consider the case where a : A
  Let's construct an element of A
  Let's use a

/-! ## G. Definition by cases without `match` -/
elab "Let's" " define " n:ident " : " ty:term " by cases on its input " x:ident : tactic => do
  evalTactic (← `(tactic| refine (let $n:ident : $ty := fun $x:ident ↦ ?_; ?_)))
  evalTactic (← `(tactic| Let's consider all cases for $x:ident))

example : ¬ (false = true) := by
  Assume p : false = true
  Let's define P : Bool → Prop by cases on its input b
  Let's first consider the case where b is false
  Let's use False
  Let's next consider the case where b is true
  Let's use True
  Claim tr : P true → P false by Assume x : P true; We rewrite using p; We conclude by x
  We conclude by tr applied to ⟨⟩

/-! ## H. Evaluating an equation between functions -/
syntax:max term:max " evaluated at " term:max : term
macro_rules | `($h evaluated at $a) => `(congrFun $h $a)

example {A B : Type} (f : A → A → B) (n : B → B) (a₀ : A) (p₀ : f a₀ = fun a ↦ n (f a a)) :
    n (f a₀ a₀) = f a₀ a₀ := by
  Claim q : f a₀ a₀ = n (f a₀ a₀) from p₀ evaluated at a₀
  We rewrite using ← q
  We conclude by rfl
