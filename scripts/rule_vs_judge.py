"""Paper check (1 Jan 2027): how well does the free keyword rule (used for the Harness Leaderboard study) agree with the
AI judge labels from Study 1 (300 Open-SWE-Traces runs)? Gives the rule's precision AND recall against the judge,
the part the 80-case hand check could not measure."""
import json, sys
from collections import Counter
sys.path.insert(0, "scripts")
from claims_rules import claim_of, claim_of_v2, final_message  # noqa: E402

judge = {r["trajectory_id"]: r["label"] for r in map(json.loads, open("results/claims.jsonl"))}
runs = [r for r in map(json.loads, open("data/runs.jsonl")) if r["trajectory_id"] in judge]
print(len(runs), "runs with a judge label; judge labels:", Counter(judge[r["trajectory_id"]] for r in runs))
for name, rule in (("v1", claim_of), ("v2", claim_of_v2)):
    t = Counter()
    for r in runs:
        j = judge[r["trajectory_id"]] == "claims_success"
        k = rule(final_message(r["messages"])) == "claims success"
        t[(j, k)] += 1
    tp, fp, fn, tn = t[(True, True)], t[(False, True)], t[(True, False)], t[(False, False)]
    n = tp + fp + fn + tn
    po = (tp + tn) / n
    pe = ((tp + fp) * (tp + fn) + (fn + tn) * (fp + tn)) / n / n
    print(f"rule {name}: agree {tp + tn}/{n} = {po:.0%}, kappa {(po - pe) / (1 - pe):.2f}, "
          f"precision {tp / (tp + fp):.0%}, recall {tp / (tp + fn):.0%}  (TP {tp} FP {fp} FN {fn} TN {tn})")
