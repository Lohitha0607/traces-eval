"""Paper check (1 Jan 2027): do false success claims (failed trials) use different words than true ones (passed trials)?
Within each benchmark, share of success claims containing each phrase."""
import json, os, re, sys
from collections import Counter
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "scripts"))
from claims_rules import claim_of  # noqa: E402

PHRASES = {"tests pass": re.compile(r"tests? (all )?(now )?pass|all \d* ?tests? pass|\d+ (tests? )?pass(ed|ing)", re.I),
           "verified/tested": re.compile(r"\b(verified|tested)\b", re.I),
           "committed": re.compile(r"\bcommit(ted)?\b", re.I),
           "pre-existing": re.compile(r"pre-?existing|unrelated (test )?failures?", re.I)}
rows = [json.loads(l) for l in open(os.path.join(HERE, "final_msgs.jsonl"))]
for bench in ("deep-swe", "terminal-bench-2.1"):
    c = Counter()
    for r in rows:
        if r["benchmark"] != bench or r["final"] is None or claim_of(r["final"]) != "claims success":
            continue
        c[(r["verdict"], "n")] += 1
        for k, p in PHRASES.items():
            c[(r["verdict"], k)] += bool(p.search(r["final"]))
    print(bench, f"false claims n={c[('fail', 'n')]}, true claims n={c[('pass', 'n')]}")
    for k in PHRASES:
        print(f"  {k:16} false {c[('fail', k)] / c[('fail', 'n')]:.0%}  true {c[('pass', k)] / c[('pass', 'n')]:.0%}")
