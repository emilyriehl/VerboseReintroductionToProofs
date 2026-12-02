# Handoff: Reintroduction to Proofs, Verbose Lean edition

Written 2026-11-11 by the coding agent (Claude) that built this edition with Emily Riehl between
2026-10-25 and 2026-11-11, for whoever continues the work: a human maintainer or any coding
agent starting with no context. Everything here is plain Markdown and plain scripts; nothing
depends on a particular agent product. Emily's own instructions to agents are in
`working-with-emily.md` and summarised in the repository's `AGENTS.md`.

Updated 2026-12-02 for the move to Lean v4.36.0 and the new lean4game server (next section).
Where the documents below still describe v4.31.0 details (the old relay, the client patch), that
is said where it matters.

## Read in this order

1. **`overview.md`**: what the two games are, how they are linked, the toolchain, the layout of
   the code, the player's vocabulary and where each sentence is implemented, the design
   decisions and why.
2. **`maintenance.md`**: runbooks. Local setup, syncing with the original, regenerating
   `Game.pot`, replaying levels, publishing on adam, changing a level, reading build warnings,
   the client fork, bumping Lean, preparing PRs for the original, failure signatures.
3. **`roadmap.md`**: what is open: housekeeping, upstream contributions waiting to be opened
   (with the patches and drafts), the user-experience phase, content ideas, risks.
4. **`working-with-emily.md`**: her rules and preferences, what she has already decided.
5. `notes/`: the working documents of the port, verbatim, for the reasoning behind details:
   `PLAN_2026-10-25.md` (the original assessment and plan, with status notes),
   `SPIKE_FINDINGS.md` (feasibility spike and the first two UX rounds), `UX_NOTES.md` (Emily's
   playtest notes), `CONSTRUCTION_VOCABULARY.md` (design of the data-construction sentences),
   `PORT_NOTES.md` (every decision made while porting, chronological),
   `UPSTREAM_PR_SUGGESTIONS.md` (fixes found in the original and what became of them),
   `ANNOUNCEMENT_DRAFT.md` (the Zulip announcement and the list of upstream suggestions),
   `PR_DRAFT_verbose_gameExt.md` and `ISSUE_DRAFT_lean4game_scoped_syntax.md` (texts Emily can
   open upstream).
6. `lean4game-local-fixes.patch`: the nine commits of the lean4game client/relay fork used for
   local development (`git am` on lean4game tag v4.31.0); explained in `roadmap.md` §2.

## The move to lean4game v4.36 (2026-12-02)

adam.math.hhu.de now runs a rewritten lean4game (v4.36: new client, new Node server, the Lean
side split out as `hhu-adam/GameServer` with the library `GameApi`). Games built for v4.31 no
longer run there, and adam's new game list did not contain this edition. Jon Eugster (HHU)
opened PR #2 here (and #51 on the original) with the template changes. What was done:

- **PR #2 merged** with two corrections: the `parity-check` and `sync-upstream` workflows it
  deleted are kept, and CI builds from the committed `lake-manifest.json` (`lake exe cache get`)
  instead of the template's `lake update -R`.
- **Verbose Lean ported to v4.36** on branch `lean4game-v4.36` of `emilyriehl/verbose-lean4`
  (one commit on top of `lean4game-compat`; Patrick's repository has no tag after v4.31.0).
  Besides API renames, Mathlib now writes `⊆`, `∩`, `∪` on sets as `≤`, `min`, `max`; Verbose's
  set help is adapted so that all its `#guard_msgs` tests pass unchanged. Details in the commit.
- **The server now checks a proof in a document made of the level's whole source** followed by
  the `Runner` (before: `import <level module>` + `Runner`). Consequences: `help` reads the current
  level from GameApi's `curWorldExt`/`curLevelExt` (the imports now name the previous level), and
  `scripts/run_level.py` builds the new document and reads Lean's `--json` diagnostics.
- Lean v4.36 renamed `String.trim`/`trimRight` (`Help.lean`).
- Verified: `lake build` clean (no `MakeGame` warnings, `Game.pot` texts unchanged), 240/240
  replays pass, parity check clean against `9a2c07f`. Local playtest on the lean4game v4.36 dev
  server (Type World 1, Function World 2, Coproduct World 4): world map, introductions, hints,
  `help` (level-aware), moving between worlds, the "You need to announce: …" case goals and
  level completion all work. **Imported on adam on 2026-12-02** (artifact of `7b9bb67`, about
  7 minutes: download, unpack, toolchain install) and checked there: the world map, Type World
  1 (`help` answers, the solution completes the level). Not yet checked: world unlocking at
  "regular" difficulty, a full browser playthrough (the harness needs adapting, `roadmap.md`).
- adam's import is now a form at <https://adam.math.hhu.de/import> (owner `emilyriehl`, repo
  `VerboseReintroductionToProofs`); the game's address is `https://adam.math.hhu.de/g/emilyriehl/verbosereintroductiontoproofs`
  (no `#`). See `maintenance.md` §4.
- **The original followed the same evening.** Jon's PR #51 was merged (merge `70b1785`; `cca2b5d`
  repairs the pot header). Its only conflict was `.i18n/en/Game.pot`, resolved by taking the
  v4.36 regeneration and carrying over the Info text that #53 (Russian translation) had added.
  `build-and-deploy` took 10 minutes, the import on adam 7; Type World 1 checked there, and the
  Russian translation is live (`tile.languages` is `en, ru`; 922 strings at
  `/api/i18n/emilyriehl/reintroductiontoproofs/ru`). Why it could not wait: see `roadmap.md`.

## State of play on 2026-11-11 (before the v4.36 move)

- **Both games are public on adam.math.hhu.de** and link to each other:
  <https://adam.math.hhu.de/#/g/emilyriehl/VerboseReintroductionToProofs> and
  <https://adam.math.hhu.de/#/g/emilyriehl/ReintroductionToProofs>. Last imports 2026-10-30
  (both re-imported on the v4.36 server on 2026-12-02; the addresses have no `#` now).
  Not listed on adam's landing page (unlisted games need a request to the HHU team).
- **All 17 worlds, 159 levels, are ported and verified**: 253 recorded inputs pass the server's
  own `Runner` at difficulty 2; a headless-Chrome playthrough of every level through the real
  client passes; Emily played the whole game.
- **This repository's `main` is merged with the original's `main` at commit `9a2c07f`**
  (`UPSTREAM_COMMIT`), i.e. through the original's PR #50. Nothing is pending from upstream.
- **The weekly `sync-upstream` workflow works again.** Its runs of 2026-11-02 and 2026-11-09
  failed because the repository did not let Actions open pull requests; Emily enabled that
  setting on 2026-11-11 (and the workflow now falls back to an issue if PR creation fails).
  A manual run on 2026-11-11 completed with nothing to merge.
- **Upstream contributions**: four PRs to the original are merged (#45, #46, #47, #50). Nothing
  has been opened at Verbose Lean or lean4game; the drafts and patches are in this folder and
  Emily opens them when she chooses.
- **Not backed up anywhere but Emily's laptop** (see "Where things are"): the lean4game clone
  with branch `local-fixes` (its patch is here), the separate PR clone of the original, the
  Verbose Lean checkout. All are reproducible from this folder.

## Where things are on Emily's machine (October 2026; paths may have moved)

| Path | What |
|---|---|
| `~/Math/Formalization/VerboseReintroductionToProofs` | this repository; `origin` = GitHub (ssh), `upstream` = the original |
| `~/Math/Formalization/ReintroductionToProofs` | Emily's working copy of the original, Lean v4.23.0. **Do not edit.** Its `.lake` is the quickest way to rebuild the original elsewhere (`maintenance.md` §2) |
| `~/Math/Formalization/verbose-game-spike/` | since 2026-12-02 (the earlier contents were gone by then): `verbose-lean4` (Patrick's repo as `origin` + `fork` remote = `emilyriehl/verbose-lean4`, branch `lean4game-v4.36`), `leangame` (lean4game v4.36 clone for the dev server), and a symlink `VerboseReintroductionToProofs -> ../VerboseReintroductionToProofs` so that the dev server finds the game. Before: `ReintroductionToProofs-prs` (clone for PR branches to the original; recreate it when needed), `lean4game` (v4.31 dev server, branch `local-fixes`), `VerboseGameSpike`, `ux-tests` |
| GitHub `emilyriehl/VerboseReintroductionToProofs` | public, MIT, Issues on; Actions: build-and-deploy, build-non-main, parity-check, sync-upstream |
| GitHub `emilyriehl/ReintroductionToProofs` | the original; PRs #45, #46, #47, #50 came from this project |
| GitHub `emilyriehl/verbose-lean4` | standalone copy of Verbose Lean; branch `lean4game-v4.36` = v4.31.0 + the `gameExt` rename + the v4.36 port, which this game's lakefile depends on (`lean4game-compat` = the v4.31 version, kept) |

## Thirty-second orientation for an agent

- You can build, test and push this repository on your own; read `AGENTS.md` for the rules.
- A change to the *mathematics* goes to the original first (PR, Emily approves), then syncs here.
- A change to *sentences, hints or phrase code* is made here: edit the level, keep every typed
  word in the inventory, update `Help.lean`'s table, add a replay file, `lake build`, replay,
  parity check, read the diff, push, tell Emily to re-import on adam.
- When something looks like a bug in the website rather than in the game: `roadmap.md` §2 lists
  the problems of the v4.31 client; the v4.36 client is a rewrite and has not been reviewed
  against that list yet.
