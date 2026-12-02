# Prototypes for the natural-syntax plan

Companions of [`../NATURAL_SYNTAX_PLAN.md`](../NATURAL_SYNTAX_PLAN.md). Nothing here is imported
by the game; each file is a standalone experiment on top of `Game.Metadata`.

    lake build                                           # once
    lake env lean docs/handoff/notes/natural-syntax-prototypes/Proto1.lean   # and Proto2–4

A file is "green" when `lake env lean` prints no `error:` (warnings about `sorry`, unused
variables and the module system are expected). All four were green on 2026-12-02 against
lean4game v4.36 / Mathlib v4.36.0 / Verbose `lean4game-v4.36`.

| File | What it tests |
|---|---|
| `Proto1.lean` | multi-word terms (`the law of excluded middle`), `the first/second component of h`, `We conclude by a and b`, `reflexivity` and "by definition" sentences, `the function sending x to e`, cases of a disjunction / sum announced by statement (`Let's first consider the case where p : P`), `Let's define P : Bool → Prop by cases on its input b`, `p₀ evaluated at a₀` |
| `Proto2.lean` | the game-side `By h we choose …` (plain `choose` instead of Verbose's `choose!`), named and nameless, on the exact statement of Advanced Function World 12; three spellings of "function extensionality" (only the two-atom term and the tactic-level forms parse) |
| `Proto3.lean` | Classical World 3 without `Or.inl`/`Or.inr`; `We discuss depending on whether P or ¬ P`; the synonym `By the axiom of choice and surj we choose …`; `&"second"` keeps `second` usable as an identifier |
| `Proto4.lean` | definition by cases on `ℕ` (Natural Numbers World 4 shape), `the trivial proof` for `⟨⟩ : True` |
| `A12_choose.txt`, `A12_choose_nameless.txt` | player inputs for level 12 in the new phrasing. They pass the game's own checker (`scripts/run_level.py`) only once the `choose` override of `Proto2.lean` is part of `Game.Metadata`; on 2026-12-02 this was verified by pasting the override into the generated `.lake/runner-out/…A12_choose.lean` document before its `Runner` line |
