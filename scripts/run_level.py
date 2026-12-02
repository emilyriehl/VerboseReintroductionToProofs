#!/usr/bin/env python3
"""Replay a player's proof through lean4game's Runner exactly as the relay does, using `lake env lean`.

usage: run_level.py GAME_DIR WORLD LEVEL PROOF_FILE [--difficulty N] [--inventory all|level|none]

The generated document mirrors server/src/lean/proofCheck.ts (lean4game v4.36.0):
    import GameServer
    <the level's source file>

    Runner "<game name>" "<world>" <level> (difficulty := N) (inventory := [...]) := by
      <proof lines, blank lines dropped, each indented by two spaces>
Only diagnostics on the proof lines are reported (the level's own source is elaborated too),
with line numbers counted from the first proof line.
"""
import json, pathlib, subprocess, sys, argparse

ap = argparse.ArgumentParser()
ap.add_argument("game_dir"); ap.add_argument("world"); ap.add_argument("level", type=int)
ap.add_argument("proof_file", help="file with the player's proof lines, or - for stdin")
ap.add_argument("--difficulty", type=int, default=2, help="0 = no inventory checks, 1 = warnings, 2 = errors (game default)")
ap.add_argument("--inventory", default="all", help="all = every item in the game's inventory.json, level = items this level lists, none")
ap.add_argument("--open", action="append", default=[], help="namespace to `open` in the document header before Runner (experiment: what a lean4game-side fix would emit)")
a = ap.parse_args()

game_dir = pathlib.Path(a.game_dir).resolve()
gd = game_dir / ".lake" / "gamedata"
game = json.load(open(gd / "game.json"))
level = json.load(open(gd / f"level__{a.world}__{a.level}.json"))

def names(obj, keys=("tactics", "lemmas", "definitions")):
    out = []
    for k in keys:
        for t in obj.get(k, []) or []:
            n = t.get("name") if isinstance(t, dict) else t
            if n: out.append(n)
    return out

if a.inventory == "all":
    inv_path = gd / "inventory.json"
    inv = json.load(open(inv_path)) if inv_path.exists() else {}
    inventory = names(inv) or names(level)
elif a.inventory == "level":
    inventory = names(level)
else:
    inventory = []

proof = sys.stdin.read() if a.proof_file == "-" else open(a.proof_file).read()
steps = [line.rstrip() for line in proof.splitlines() if line.strip()]
source = (game_dir / (level["module"].replace(".", "/") + ".lean")).read_text()
opens = ''.join(f'open {ns}\n' for ns in a.open)
header = (f'import GameServer\n{source}\n\n' + opens +
          f'Runner {json.dumps(game["name"])} {json.dumps(a.world)} {a.level} '
          f'(difficulty := {a.difficulty}) '
          f'(inventory := [{", ".join(json.dumps(s) for s in inventory)}]) '
          f':= by\n')
doc = header + ''.join(f'  {line}\n' for line in steps)
# 1-based Lean line of the first proof line, minus one
SHIFT = header.count('\n')

out_dir = pathlib.Path(__file__).resolve().parent.parent / ".lake" / "runner-out"
out_dir.mkdir(exist_ok=True)
stem = pathlib.Path(a.proof_file).stem if a.proof_file != "-" else "stdin"
doc_path = out_dir / f"{a.world}_{a.level}_{stem}.lean"
doc_path.write_text(doc)

# The game server runs Lean with the package's leanOptions (in particular linter.all=false, which
# silences Mathlib's unusedTactic/unreachableTactic linters); `lake env lean` does not, so pass them.
opts = ["-Dlinter.all=false", "-Dpp.showLetValues=true", "-Dtactic.hygienic=false"]
r = subprocess.run(["lake", "env", "lean", "--json", *opts, str(doc_path)], cwd=game_dir,
                   capture_output=True, text=True)
# Keep the messages on the `Runner` line (shown as line 0) or the proof lines, counting lines from
# the first proof line like the client does; of the level's own source keep only errors.
severity = {"information": "info", "warning": "warning", "error": "error"}
kept, errors, parsed = [], False, 0
for raw in r.stdout.splitlines():
    try:
        msg = json.loads(raw)
    except ValueError:
        continue  # e.g. lake's notes about the module system
    parsed += 1
    line = msg["pos"]["line"] - SHIFT
    sev = severity.get(msg["severity"], msg["severity"])
    if line < 0 and sev != "error":
        continue
    errors |= sev == "error"
    where = f"{line}" if line >= 0 else f"level source line {msg['pos']['line'] - 1}"
    kept.append(f"{doc_path}:{where}:{msg['pos']['column']}: {sev}: {msg['data']}")
if r.returncode != 0 and not errors:
    # e.g. a missing import: Lean failed without a positioned error
    kept, errors = kept + [(r.stdout + r.stderr).strip()], True
code = 1 if errors else 0
print(f"### {a.world} level {a.level}  (difficulty {a.difficulty}, {len(inventory)} inventory items)  exit {code}")
print("\n".join(kept) if kept else "(no diagnostics: proof accepted)")
sys.exit(code)
