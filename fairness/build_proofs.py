"""Build controlled-experiment Harbor tasks (original vs clarified issue) for flagged Scale-SWE tasks.

For each candidate task:
  1. the grader is the dataset's strict one: the FAIL_TO_PASS tests (real PR test files, or the generated
     test_fail_to_pass.py when that is what FAIL_TO_PASS names);
  2. fairness/check.py is re-run against THAT grader text, giving the names/literals the test needs that
     the correct fix introduces and the issue never mentions;
  3. the clarified issue = the original + one templated sentence listing exactly those names/literals.
     Nothing else changes, and the sentence is generated mechanically (no hand-written hints).
Both versions use Scale-SWE's own Docker image; the reference solution applies the real PR's code change.

Usage: uv run python fairness/build_proofs.py ID [ID ...]
"""

import json
import shutil
import sys
import textwrap
import urllib.request
from pathlib import Path

import duckdb

sys.path.insert(0, str(Path(__file__).parent))
from check import check  # noqa: E402

TASK_TOML = Path("tasks/hidden-items-v2/task.toml").read_text()


def raw_url(github_url: str, commit: str, path: str) -> str:
    owner_repo = github_url.rstrip("/").split("github.com/")[1]
    return f"https://raw.githubusercontent.com/{owner_repo}/{commit}/{path}"


def fetch(url: str) -> str:
    with urllib.request.urlopen(url, timeout=60) as response:
        return response.read().decode("utf-8", "replace")


def short(instance_id: str) -> str:
    return instance_id.split("_", 1)[1].replace("_pr", "-").lower()[:40]


def build(con, instance_id: str) -> dict:
    issue, patch, f2p_script = con.execute(
        "SELECT problem_statement, patch, f2p_script FROM 'data/scaleswe.parquet' WHERE instance_id = ?", [instance_id]).fetchone()
    image, workdir, pre, pr_commit, github_url, f2p = con.execute(
        "SELECT image_url, workdir, pre_commands, pr_commit, github_url, FAIL_TO_PASS FROM 'data/scaleswe_env.parquet' WHERE instance_id = ?",
        [instance_id]).fetchone()
    test_ids = json.loads(f2p)
    files = sorted({t.split("::")[0] for t in test_ids})
    generated = files == ["test_fail_to_pass.py"]
    grader_text = f2p_script if generated else "\n".join(fetch(raw_url(github_url, pr_commit, f)) for f in files)

    result = check(issue, patch, grader_text)
    if not result["unfair"]:
        return {"instance_id": instance_id, "built": False, "reason": "not flagged against the strict grader"}
    needed = result["missing_names"] + result["missing_literals"]
    clarify = ("\n\n## Additional detail\nThe tests for this change rely on these exact names and values, which the "
               "solution must provide: " + ", ".join(f"`{x}`" for x in needed) + ".\n")

    if generated:
        fetch_tests = f"cat > test_fail_to_pass.py <<'PYTEST'\n{f2p_script}\nPYTEST"
    else:
        curls = " && ".join(f"mkdir -p $(dirname {f}) && curl -fsSL {raw_url(github_url, pr_commit, f)} -o {f}" for f in files)
        fetch_tests = f"git checkout {pr_commit} -- {' '.join(files)} 2>/dev/null || {{ {curls}; }}"
    pre = pre.strip().replace("\\n", "").strip()
    name = short(instance_id)
    for variant, text in (("original", issue), ("clarified", issue + clarify)):
        d = Path(f"tasks/proof-{name}-{variant}")
        shutil.rmtree(d, ignore_errors=True)
        for sub in ("environment", "solution", "tests"):
            (d / sub).mkdir(parents=True)
        (d / "task.toml").write_text(TASK_TOML.replace("traces-eval/hidden-items-v2", f"traces-eval/proof-{name}-{variant}")
                                     .replace("Missed part of the request, in a multi-file project",
                                              f"Fairness proof: {instance_id}, {variant} issue text"))
        (d / "environment/Dockerfile").write_text(f"FROM {image}\nWORKDIR {workdir}\nRUN {pre}\n")
        (d / "instruction.md").write_text(f"The repository is at `{workdir}`. Resolve this GitHub issue:\n\n{text}")
        (d / "solution/fix.patch").write_text(patch)
        (d / "solution/solve.sh").write_text(f"#!/bin/bash\n# Reference: apply the real PR's code change.\ncd {workdir} && git apply /solution/fix.patch\n")
        (d / "tests/test.sh").write_text(textwrap.dedent("""\
            #!/bin/bash
            # Hidden grader = the dataset's strict grader (FAIL_TO_PASS tests).
            mkdir -p /logs/verifier
            cd {workdir}
            {fetch_tests}
            python -m pytest -q {ids} > /logs/verifier/pytest.txt 2>&1
            if [ $? -eq 0 ]; then echo 1 > /logs/verifier/reward.txt; else echo 0 > /logs/verifier/reward.txt; fi
            tail -5 /logs/verifier/pytest.txt
            """).format(workdir=workdir, fetch_tests=fetch_tests, ids=" ".join(f"'{t}'" for t in test_ids)))
        for s in ("solution/solve.sh", "tests/test.sh"):
            (d / s).chmod(0o755)
    return {"instance_id": instance_id, "built": True, "name": name, "needed": needed, "image": image}


if __name__ == "__main__":
    con = duckdb.connect()
    out = [build(con, i) for i in sys.argv[1:]]
    for row in out:
        print(json.dumps(row))
    with open("results/proof_tasks.jsonl", "a") as f:
        for row in out:
            f.write(json.dumps(row) + "\n")
