# Fewer Lean terms in the sentences: survey, tests and proposals (2026-12-02)

**Status: proposal for Emily. Nothing in the game has been changed.** Every candidate below was
tried on the v4.36 build; the experiments are in [`natural-syntax-prototypes/`](natural-syntax-prototypes/)
and can be rerun with `lake env lean`. The prototypical complaint was Advanced Function World 12,
whose solution starts with `Set g : B → A := fun b ↦ (surj b).choose`.

## 1. Where the sample proofs still speak Lean

All 1054 lines of the sample proofs in the 159 level files (`Branch` variants included) were
scanned for Lean-only syntax. Counts are proof lines / levels; the hints that quote the same
text come on top.

| Pattern | Lines | Levels | Where |
|---|---|---|---|
| `We conclude by rfl` | 98 | 50 | everywhere after a rewrite or a computation |
| constructor names in case announcements: `… where lemP is inl p` | 124 | 30 | Classical 3–6, Disjunction, Coproduct, Empty 6–7 |
| projections `h.1`, `h.2` | 65 | 29 | Conjunction, Dependent, Disjunction, Empty, Negation, … |
| anonymous constructor `⟨a, b⟩` | 52 | 25 | Boolean, Classical 3–4, Conjunction, Coproduct 7–8, … |
| named library functions in constructions: `Let's use Prod.swap`, `Function.uncurry`, `Sum.lift`, `Empty.elim`, `Prod.snd` | 34 | 19 | Coproduct, Empty, Equivalence |
| `We conclude by Or.inl p` / nested `Or.inr (Or.inl …)` | 24 | 10 | Disjunction, Classical 3–4, 6 |
| `fun b ↦ …` | 16 | 11 | Advanced Function 7, 12, 16; Boolean 8; Classical 5–6; Coproduct 3, 8; Natural Numbers 4, 11 |
| one-off lemma names: `absurd p np`, `Eq.symm (congrFun p₀ a₀)`, `And.symm`, `Or.symm`, `And.curry`, `Nat.zero_add`, `Function.Injective.of_comp`, `Bool.not_injective` | 10 | 8 | Advanced Function 8, 10, 16; Classical 5; Conjunction 8; Disjunction 4; Natural Numbers 9–10 |
| `By funext it suffices to prove that …` | 6 | 5 | Advanced Function 13–15, Equivalence 6, Natural Numbers 5 |
| `Claim lemP : P ∨ ¬ P from Classical.em P` | 6 | 4 | Classical 3–5, Quantifier 10 |
| `fun b ↦ match b with …` | 3 | 3 | Boolean 8, Natural Numbers 4, 11 |
| `(surj b).choose`, `.choose_spec` | 3 | 1 | Advanced Function 12 |

`id`, `∘`, `succ`, `⟨⟩ : True` and the theorem names shown in the Theorems tab are left out: they
are mathematical notation or library names the game deliberately teaches.

## 2. The prototypical case: Advanced Function World 12

Now:

    Set g : B → A := fun b ↦ (surj b).choose
    Let's prove that g works
    Let's first prove that ∀ a : A, g (f a) = a
    Fix x : A
    We apply inj
    We apply (surj (f x)).choose_spec
    Let's now prove that ∀ b : B, f (g b) = b
    Fix b : B
    We apply (surj b).choose_spec

Proposed:

    By surj we choose g such that (hg : ∀ b : B, f (g b) = b)
    Let's prove that g works
    Let's first prove that ∀ a : A, g (f a) = a
    Fix x : A
    We apply inj
    We apply hg
    Let's now prove that ∀ b : B, f (g b) = b
    We conclude by hg

- **Verbose already has the sentence.** `By h we choose g such that (hg : …)` (Verbose
  `By.lean`) is Mathlib's `choose` tactic: from `surj : ∀ b, ∃ x, f x = b` it produces the whole
  function `g : B → A` and the fact `hg : ∀ b, f (g b) = b` in one step. This is exactly "by the
  axiom of choice we choose `g b` for every `b` so that `f (g b) = b`", said once for all `b`
  instead of pointwise; the pointwise version is what `(surj b).choose` is, and it is what forces
  the `fun b ↦` back in. The Introduction can keep the pointwise explanation in prose and end
  with "the sentence that does this for all `b` at once is `By surj we choose …`".
- **One obstacle, solved game-side.** Verbose calls the variant `choose!`, which insists on a
  `Nonempty A` instance and fails on the level's arbitrary `A` ("choose!: failed to synthesize
  any nonempty instances"). A 15-line override in the game (a copy of Verbose's `chooseTac` with
  the `nondep` flag set to `false`, `Proto2.lean`) uses plain `choose`. With it the proof above
  passes the game's own checker document for level 12 at difficulty 2 (named form), and so does
  the nameless form `By surj we choose g such that ∀ b : B, f (g b) = b`, which names the fact
  `hg` automatically, consistent with the game's nameless `we get`.
- **Optional synonym, tested:** `By the axiom of choice and surj we choose g such that …`, if the
  level should name the axiom in the sentence itself.
- **Game changes:** the override (+ nameless form) in `Game/Metadata/Tactic/Synonyms.lean` or a
  new `Choose.lean`; level 12's Introduction, three hints and the two docs (`DefinitionDoc
  Classical.choose`, `TheoremDoc Classical.choose_spec` become a `TacticDoc «choose»` explaining
  the sentence; the word `choose` is already in the inventory list of Type World 1); `taughtAt`
  in `Help.lean` (`By … we choose` at AdvancedFunctionWorld 12, matched like `we get`); replays
  `A12.txt`/`A12b.txt` (keep the old ones as variants: `(surj b).choose` still works). Decision
  for Emily: named, nameless, or both in the hints.

## 3. The other proposals, in suggested order

Each entry: the sentence, how it is implemented, what was tested, what changes in the game.
"Term phrase" means a few English words that stand for a Lean term and can be used inside any
existing sentence (`We conclude by …`, `By … it suffices to prove that …`, `Claim … from …`).

### P2. `By function extensionality it suffices to prove that ∀ x : A, f x = g x`
- Replaces `By funext …` (6 lines, 5 levels). Term phrase for `funext`; spelled as two atoms
  (`syntax "function" " extensionality" : term`). The single atom `"function extensionality"`
  does **not** parse (`Proto2.lean` V1–V3); a tactic-level macro is a safe alternative.
- New inventory words: `function`, `extensionality`. `NewTheorem funext` can stay in the
  Theorems tab or go. Hints in Advanced Function 13–15, Equivalence 6, Natural Numbers 5;
  `taughtAt` entry (`By function extensionality`, Advanced Function 13).

### P3. Excluded middle without `Classical.em`
Two options, both tested (`Proto1.lean` A, `Proto3.lean`):
- (a) keep the explicit claim: `Claim lemP : P ∨ ¬ P from the law of excluded middle applied to P`
  (term phrase for `Classical.em`; new words `law`, `excluded`, `middle`);
- (b) Verbose's own `We discuss depending on whether P or ¬ P` (a `by_cases`: two goals, the
  hypothesis in each is named automatically). The word list and `Help.lean` already treat it as
  taught in Classical 3, but no level uses it yet.
- Levels: Classical 3, 4, 5, Quantifier 10. (b) also removes the `lemP is inl p` announcements in
  those levels, (a) keeps the "name the fact, then consider its cases" rhythm. Decision for Emily.

### P4. Cases of a disjunction or sum announced by statement, not by constructor
- Now: `Let's first consider the case where lemP is inl p`, `… where x is inl a`. Proposed:
  `Let's first consider the case where p : P` and `… where a : A`; the old form stays valid.
- Prototype F in `Proto1.lean`: finds the blocked case whose field has the given type (and splits
  the right hypothesis itself if nothing is split yet); tested on `h : P ∨ Q` and `s : A ⊕ B`.
  Real work left: fold it into `Cases.lean` (the helpers are `private`), and decide the text of
  unannounced goals, now "You need to announce: Let's consider the case where s is inl val";
  for a disjunction it should probably read "… where p : P".
- Size: 124 lines in 30 levels plus their hints and replays; the Boolean and ℕ cases (`b is
  false`, `n is succ k`) are unaffected and read fine already. Biggest single edit; mechanical.

### P5. Components of a pair or conjunction
- `We conclude by the second component of h` (term phrase for `h.2`, tested) and
  `We conclude by q and p` for `⟨q, p⟩` (new sentence, tested, including next to the game's
  high-priority `We conclude by`). Spell `component`/`second` as non-reserved words
  (`&"second"`, tested) so they stay usable as identifiers.
- The game already has natural alternatives, `By h we get p and q` (Product 4) and
  `Let's first prove that …`; the phrases above are for the one-liners the hints currently
  write with `.1`/`.2` and `⟨ , ⟩` (65 + 52 lines, ~35 levels; Conjunction 2 teaches `.1`/`.2`
  explicitly). Decision: wording (component / part / half), and whether `.1`/`.2` remain taught.

### P6. `Or.inl` / `Or.inr` in conclusions
- No new syntax: `Let's prove that P` then `We conclude by p` is taught in Disjunction 1 and the
  nested case of Classical 3 works as three `Let's prove that …` lines followed by
  `We conclude by np and q` (`Proto3.lean`). Disjunction 1's Conclusion currently advertises the
  `Or.inl` shortcut; it can stay as a remark. 24 lines in 10 levels.

### P7. Functions without `fun ↦`
- `the function sending b to e` as a term phrase (tested in `Let's use …` and `Set h := …`):
  `Set g : B → A := the function sending b to …`. New word `sending`. 16 lines in 11 levels;
  occurrences inside statements (Advanced Function 16's goal) are Lean and stay.

### P8. `We conclude by rfl`
- Options (all tested): `We conclude by reflexivity` (`alias reflexivity := rfl`, smallest
  change), or a sentence, `Both sides are equal by definition` / `This holds by definition`
  (the `rfl` tactic, so it also closes `Iff` and `HEq` goals). 98 lines in 50 levels plus
  hints; `rfl` would remain accepted. The game's rule that rewrites never close goals stays.
  Decision: wording; recommendation `We conclude by reflexivity`, because it keeps the frame
  players already know and `rfl` is explained as "reflexivity" today.

### P9. Definitions by `match`
- `Let's define P : Bool → Prop by cases on its input b`, then the usual case announcements and
  `Let's use False` / `Let's use True` (prototype G, tested on Boolean 8's full proof and on a
  `ℕ` predecessor, `Proto4.lean`). Replaces the three `fun b ↦ match b with …` lines (Boolean 8,
  Natural Numbers 4, 11). New words `its`, `input`. The let-value shows as the case split
  (`Bool.rec …`) rather than a `match`, which is fine for the proofs that follow.

### P10. One-offs
- `We conclude by Eq.symm (congrFun p₀ a₀)` (Advanced Function 16):
  `Claim q : f a₀ a₀ = n (f a₀ a₀) from p₀ evaluated at a₀`, `We rewrite using ← q`,
  `We conclude by rfl` (term phrase `evaluated at` = `congrFun`, tested).
- `We conclude by absurd p np` (Classical 5): `This is impossible because of np applied to p`
  (exists).
- `We conclude by tr applied to ⟨⟩` (Boolean 8, Natural Numbers 11): `… applied to the trivial
  proof` (term phrase; must expand to `True.intro`, since `trivial` is a Lean keyword; tested).
- `And.symm applied to inv`, `Or.symm`, `And.curry`/`uncurry` (Advanced Function 10,
  Disjunction 4, Conjunction 8): say it with `By inv we get l and r` + `We conclude by r and l`,
  or case analysis; no new syntax.
- `Nat.zero_add`, `Nat.pred_comp_succ`, `Function.Injective.of_comp`, `Bool.not_injective`,
  `Bool.not_surjective`: library theorems the levels put in the Theorems tab on purpose; keep.

### P11. Leave alone
`Let's use Prod.swap`, `Function.uncurry`, `Sum.lift`, `Prod.lift`, `Prod.components`,
`Prod.snd` (Coproduct, Empty, Equivalence): these functions are the objects the levels are about
and sit in the Definitions tab. `Empty.elim` can become `This is impossible because of e` where a
goal is being closed (Empty 5), otherwise keep.

## 4. Mechanics, the same for every new sentence

1. **Code** goes in `Game/Metadata/Tactic/` (new file or `Synonyms.lean`), imported from
   `Game/Metadata.lean`. Term phrases are `syntax … : term` + `macro_rules`; sentences are
   `elab`/`macro … : tactic`, as in `Construct.lean`.
2. **Inventory words.** Every alphabetic word a player types must be in the inventory or
   difficulty 2 rejects it. All sentence words are declared once, in Type World 1
   (`NewHiddenTactic «and» «applied» …` plus one `TacticDoc «word»` each). New words from the
   proposals: `function`, `extensionality`, `law`, `excluded`, `middle`, `component`, `second`,
   `sending`, `evaluated`, `reflexivity` (or `Both`, `sides`, `equal`, `definition`, `holds`),
   `its`, `input`, `trivial`. `choose`, `the`, `of`, `to`, `define`, `cases`, `on`, `and`, `first`
   exist. Check each new sentence with `scripts/run_level.py` at difficulty 2 (the default).
3. **`help`.** Add a `taughtAt` prefix in `Help.lean` for each sentence players should be
   offered, at the level that introduces it.
4. **Level texts**: hints, `Introduction`/`Conclusion`, and the `TacticDoc`/`DefinitionDoc` of
   what the sentence replaces. `{g}`-style placeholders keep working.
5. **Replays**: update `tests/replays/*.txt`, keep the old inputs as variants where the old
   form stays valid, run `scripts/replay_all.py` (≈45 min). `Game.pot` regenerates on
   `lake build`; `check_parity.py` is unaffected (statements do not change).

## 5. Hazards learned while testing

- **Words become tokens.** Each word of a multi-word atom is reserved in every file that imports
  the game, so an identifier of that name stops parsing (the `extensionality` alias broke the
  moment `"function extensionality"` was declared). Use `&"word"` for words that could be
  identifiers, and prefer multi-word *sentences* over multi-word *terms* when a term is not needed.
  None of the candidate words is used as an identifier in the game's Lean code (checked).
- **Single-atom multi-word terms are unreliable**: `"the law of excluded middle"` parses,
  `"function extensionality"` does not; separate atoms always worked. Test each phrase with
  `lake env lean` on an `example`, then through `run_level.py`.
- **Verbose's `choose` is `choose!`**: anything that chooses from an arbitrary type needs the
  game's override (section 2).
- **`trivial` is a keyword**, so `the trivial proof` must expand to `True.intro`.

## 6. Suggested order

1. Level 12 (section 2) together with P2, P3 and the P10 one-offs: about ten levels, one
   session, high visibility.
2. P7 and P6: about twenty levels, no new mechanism beyond one term phrase.
3. P8 and P5 once the wording is chosen: large but mechanical, mostly hints and replays.
4. P4 (needs the `Cases.lean` integration and the blocked-goal text) and P9.

## 7. Decisions for Emily

- Level 12: named `(hg : …)`, nameless, or both; mention the axiom in the sentence
  (`By the axiom of choice and surj we choose …`) or only in the prose?
- Excluded middle: keep the explicit `Claim … from the law of excluded middle applied to P`, or
  switch to `We discuss depending on whether P or ¬ P`?
- `rfl`: `We conclude by reflexivity`, `Both sides are equal by definition`, or `This holds by
  definition`?
- Pairs: `the second component of h` vs `part`/`half`; and should `.1`/`.2` stay taught?
- Case announcements: `where p : P` (and `where a : A` for sums), keeping `is inl p` as an
  accepted alternative?
- Functions: `the function sending b to …` wording.
