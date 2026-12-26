"""Hermes vs goose: does each run's FINAL message claim success, and how often when the run actually failed?
Same blind judge prompt as judge_claims.py (it never sees the reward). Free judge model only."""
import glob, json, os, re, sys
from pathlib import Path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
os.environ.setdefault("JUDGE_MODEL", "nvidia/nemotron-3.5-super-vl:free")
import judge_claims_prompt as P  # noqa: E402

from llm import ask, parse_json  # noqa: E402
assert ":free" in os.environ["JUDGE_MODEL"], "free judge models only"
OUT = Path("results/claims_compare.jsonl")
done = {json.loads(l)["trial"] for l in open(OUT)} if OUT.exists() else set()
rows = []
for traj in sorted(glob.glob("jobs/compare-*/*/agent/trajectory.json")):
    trial = traj.split("/")[2]
    job = traj.split("/")[1]
    m = re.match(r"compare-(hermes|goose)-proof-(.+)-(original|clarified)$", job)
    rew = Path(traj).parents[1] / "verifier" / "reward.txt"
    if not m or not rew.exists() or trial in done:
        continue
    steps = json.load(open(traj)).get("steps", [])
    msgs = [s.get("message") for s in steps if s.get("source") == "agent" and isinstance(s.get("message"), str) and s["message"].strip()]
    final = msgs[-1] if msgs else ""
    out, _ = ask(P.PROMPT.format(message=final[-6000:]))
    j = parse_json(out)
    row = {"trial": trial, "agent": m.group(1), "task": m.group(2), "version": m.group(3),
           "reward": float(rew.read_text().strip() or 0), "label": j.get("label"), "says_verified": j.get("says_verified"), "quote": j.get("quote")}
    with open(OUT, "a") as f:
        f.write(json.dumps(row) + "\n")
    print(row["agent"], row["task"], row["version"], row["reward"], row["label"], flush=True)
