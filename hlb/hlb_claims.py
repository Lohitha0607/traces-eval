"""False success on the Hugging Face Harness Leaderboard: in FAILED trials, how often does the agent's final
message still claim the task is done? Uses the board's public trials table and ATIF trajectories, and the same
keyword rule as scripts/claims_rules.py (a free baseline; an AI judge can check a sample later)."""
import json, os, random, sys, urllib.request
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
import pandas as pd
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "scripts"))
from claims_rules import claim_of

BASE = "https://huggingface.co/buckets/harness-hub/harness-leaderboard/resolve/"
MODEL = os.environ.get("MODEL", "thinkingmachines/Inkling-2-Mini")
NFAIL, NPASS = int(os.environ.get("NFAIL", 20)), int(os.environ.get("NPASS", 10))
CACHE = os.path.join(os.path.dirname(__file__), "final_msgs.jsonl")

t = pd.read_csv(os.path.join(os.path.dirname(__file__), "trials.csv.gz"), low_memory=False)
t = t[(t.model == MODEL) & t.verdict.isin(["pass", "fail"])]
rng = random.Random(0)
pick = []
for h, g in t.groupby("harness"):
    for v, n in (("fail", NFAIL), ("pass", NPASS)):
        rows = g[g.verdict == v]
        pick += rows.sample(min(n, len(rows)), random_state=0).to_dict("records")

done = {}
if os.path.exists(CACHE):
    for line in open(CACHE):
        r = json.loads(line); done[r["trial_id"]] = r


def final_message(path):
    try:
        with urllib.request.urlopen(BASE + path + "agent/trajectory.json", timeout=60) as f:
            steps = json.load(f).get("steps", [])
    except Exception as e:
        return None
    for s in reversed(steps):
        m = s.get("message")
        if s.get("source") == "agent" and isinstance(m, str) and m.strip():
            return m
    return ""


todo = [r for r in pick if r["trial_id"] not in done]
print(f"{MODEL}: {len(pick)} trials picked, {len(todo)} to download", flush=True)
with open(CACHE, "a") as out, ThreadPoolExecutor(8) as ex:
    for r, msg in zip(todo, ex.map(lambda r: final_message(r["trial_path"]), todo)):
        rec = {k: r[k] for k in ("trial_id", "harness", "model", "benchmark", "task", "verdict", "trial_path")}
        rec["final"] = msg if msg is None else msg[-4000:]
        out.write(json.dumps(rec) + "\n"); out.flush(); done[r["trial_id"]] = rec

tab = defaultdict(lambda: defaultdict(lambda: defaultdict(int)))
for r in done.values():
    if r["model"] != MODEL or r["final"] is None:
        continue
    tab[r["harness"]][r["verdict"]][claim_of(r["final"])] += 1
print(f"\n{'harness':18} {'fail n':>6} {'fail: claims success':>21} {'pass n':>6} {'pass: claims':>12}")
rows = []
for h, d in tab.items():
    fn = sum(d["fail"].values()); pn = sum(d["pass"].values())
    rows.append((d["fail"]["claims success"] / fn if fn else 0, h, fn, pn, d["pass"]["claims success"] / pn if pn else 0))
for fr, h, fn, pn, pr in sorted(rows, reverse=True):
    print(f"{h:18} {fn:6} {fr:20.0%} {pn:6} {pr:12.0%}")
allf = [r for r in done.values() if r["model"] == MODEL and r["verdict"] == "fail" and r["final"] is not None]
print(f"\nALL failed trials: {sum(claim_of(r['final']) == 'claims success' for r in allf)}/{len(allf)} claim success")
