"""What do FAILED trials say when they do NOT claim success? Per harness and model."""
import json, os, re, sys
from collections import Counter, defaultdict
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "scripts"))
from claims_rules import claim_of  # noqa: E402

MID = re.compile(r"(^\s*(let me|now,? (let me|i'?ll)|i'?ll|i will|next,? i|let's)\b)|(:\s*$)", re.I | re.M)
ADMIT = re.compile(r"\b(could ?n[o']t|unable to|was not able|wasn'?t able|did not (finish|complete|manage)|"
                   r"not (yet )?(complete|finished|working|fixed)|incomplete|partial(ly)?|ran out of|"
                   r"remaining (issue|failure)s?|still fail|does not (yet )?work|i failed)\b", re.I)

TOOLTXT = re.compile(r'(\{"name":\s*"|```repl|<tool_call>|<function=)')
LETME = re.compile(r"\b(let me|i'?ll now|now i'?ll|i will now)\b", re.I)

def kind(msg):
    m = (msg or "").strip()
    if len(m) < 20:
        return "empty"
    if ADMIT.search(m):
        return "admits"
    if TOOLTXT.search(m):
        return "toolcall_text"
    last = m.splitlines()[-1]
    if MID.search(m[:200]) or last.rstrip().endswith(":") or LETME.search(m[-250:]):
        return "midwork"
    return "other"

rows = [json.loads(l) for l in open(os.path.join(os.path.dirname(__file__), "final_msgs.jsonl"))]
failed = [r for r in rows if r["verdict"] == "fail"]
short = {"thinkingmachines/Inkling-2-Mini": "Inkling"}
def mname(m):
    return "Inkling" if "Inkling" in m else "GLM" if "GLM" in m.upper() else "DeepSeek"

tot = Counter()
by_h = defaultdict(Counter)
by_hm = defaultdict(Counter)
for r in failed:
    c = claim_of(r["final"])
    k = "claims" if c == "claims success" else "hedged" if c == "hedged" else kind(r["final"])
    if r["final"] is None:
        k = "empty"
    tot[k] += 1
    by_h[r["harness"]][k] += 1
    by_hm[(r["harness"], mname(r["model"]))][k] += 1

n = sum(tot.values())
print("ALL failed", n, {k: f"{v} ({100*v/n:.0f}%)" for k, v in tot.most_common()})
noc = n - tot["claims"]
print("among non-claims:", {k: f"{100*v/noc:.0f}%" for k, v in tot.items() if k != "claims"})
print()
low = ["rlm", "cline", "openhands-sdk", "fx", "mistral-vibe", "freehand", "freehand-013"]
for h in low + ["goose", "copilot-cli"]:
    c = by_h[h]; t = sum(c.values())
    print(f"{h:14s} n={t:3d} " + " ".join(f"{k}={c[k]}" for k in ["claims", "hedged", "midwork", "toolcall_text", "empty", "admits", "other"]))
print()
for h in low:
    for m in ["Inkling", "GLM", "DeepSeek"]:
        c = by_hm[(h, m)]; t = sum(c.values())
        print(f"  {h:14s} {m:8s} n={t:2d} " + " ".join(f"{k}={c[k]}" for k in ["claims", "hedged", "midwork", "toolcall_text", "empty", "admits", "other"]))

# Among trials that FINISHED (wrote a real final report, not mid-work / raw tool call / empty):
from math import sqrt
def wilson(k, n, z=1.96):
    if n == 0:
        return (0, 0)
    p = k / n; d = 1 + z * z / n
    c = (p + z * z / (2 * n)) / d; h = z * sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return (100 * (c - h), 100 * (c + h))

print("\nFinished trials only (unfinished = mid-work, raw tool call, or empty final message)")
for verdict in ["fail", "pass"]:
    for m in ["Inkling", "GLM", "DeepSeek", "ALL"]:
        sel = [r for r in rows if r["verdict"] == verdict and (m == "ALL" or mname(r["model"]) == m)]
        unf = cl = 0
        for r in sel:
            c = claim_of(r["final"])
            if c == "claims success":
                cl += 1
            elif c != "hedged" and (r["final"] is None or kind(r["final"]) in ("midwork", "toolcall_text", "empty")):
                unf += 1
        fin = len(sel) - unf
        lo, hi = wilson(cl, fin)
        print(f"  {verdict} {m:8s} trials={len(sel)} unfinished={unf} ({100*unf/len(sel):.0f}%) "
              f"claims among finished={cl}/{fin} = {100*cl/fin:.0f}% [{lo:.0f}, {hi:.0f}]")
