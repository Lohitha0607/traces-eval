"""Reader question (HF post, 31 Dec, @savoji): is a success claim more trustworthy when the final message cites the test it ran?
Observational only: we cannot make agents cite tests, so this compares messages that already do with those that don't."""
import json, os, re, sys
from collections import Counter
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "scripts"))
from claims_rules import claim_of  # noqa: E402

TEST_CMD = re.compile(r"\b(pytest|py\.test|go test|npm (run )?test|jest|vitest|mocha|yarn test|pnpm (run )?test|bun test|cargo test|"
                      r"make (check|test)|mvn test|gradlew test|unittest|tox\b|rspec|ctest|phpunit|dotnet test|deno test|mix test)", re.I)
COUNT = re.compile(r"\b\d+\s*(/\s*\d+\s*)?(tests?|specs?|cases?|checks?)?\s*(passed|passing|pass)\b|\b(passed|passing)\s*[:(]?\s*\d+", re.I)
NAMED = re.compile(r"\btest_\w+|\w+_test\.\w+|\btests?/[\w./-]+|\w+\.(test|spec)\.\w+|\bTest[A-Z]\w+", re.I)


def cites(text):
    return bool(TEST_CMD.search(text) or COUNT.search(text) or NAMED.search(text))


rows = [json.loads(l) for l in open(os.path.join(HERE, "final_msgs.jsonl"))]
rows = [r for r in rows if r["final"] is not None]
tab = Counter()
for r in rows:
    c = claim_of(r["final"]) == "claims success"
    tab[(r["model"].split("/")[-1], r["verdict"], c, c and cites(r["final"]))] += 1
    tab[("ALL", r["verdict"], c, c and cites(r["final"]))] += 1
for m in sorted({k[0] for k in tab}):
    line = [m]
    for v in ("fail", "pass"):
        n = sum(x for k, x in tab.items() if k[0] == m and k[1] == v)
        cited = tab[(m, v, True, True)]
        plain = tab[(m, v, True, False)]
        line.append(f"{v}: n={n} claim+cites {cited/n:.0%} claim, no cite {plain/n:.0%}")
    print(" | ".join(line))
