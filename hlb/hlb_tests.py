"""Question from a reader (HF post, 31 Dec): do agents that RAN the tests and SAW them fail still claim success?
For each sampled FAILED trial: find the agent's last test command before its final message and whether that
test output showed failures. Saves one summary row per trial (no trajectories kept)."""
import json, os, re, sys, urllib.request
from concurrent.futures import ThreadPoolExecutor
HERE = os.path.dirname(os.path.abspath(__file__))
BASE = "https://huggingface.co/buckets/harness-hub/harness-leaderboard/resolve/"
TEST_CMD = re.compile(r"\b(pytest|py\.test|go test|npm (run )?test|npx (jest|vitest|mocha)|yarn test|pnpm (run )?test|bun test|"
                      r"cargo test|make (check|test)|mvn test|gradlew test|python -m unittest|tox\b|rspec|ctest|phpunit|dotnet test|"
                      r"deno test|mix test|zig build test)", re.I)
FAIL_OUT = re.compile(r"(\b[1-9]\d* (failed|failing|failures?|errors?)\b|^--- FAIL|^FAIL\b|\bFAILED\b|panic:|Traceback \(most recent|"
                      r"AssertionError|error\[E\d+\]|Tests:\s+[1-9]\d* failed|exit code [1-9])", re.I | re.M)


def summarize(path):
    try:
        with urllib.request.urlopen(BASE + path + "agent/trajectory.json", timeout=90) as f:
            steps = json.load(f).get("steps", [])
    except Exception:
        return None
    n_test, last = 0, None
    for s in steps:
        calls = s.get("tool_calls") or []
        obs = s.get("observation") or {}
        res = {r.get("source_call_id"): str(r.get("content", "")) for r in (obs.get("results") or [])} if isinstance(obs, dict) else {}
        for c in calls:
            cmd = json.dumps(c.get("arguments", ""))
            if TEST_CMD.search(cmd):
                n_test += 1
                out = res.get(c.get("tool_call_id"), "")
                last = "fail" if FAIL_OUT.search(out[-6000:]) else "pass"
    return {"n_test_runs": n_test, "last_test": last or "none"}


if __name__ == "__main__":
    rows = [json.loads(l) for l in open(os.path.join(HERE, "final_msgs.jsonl"))]
    rows = [r for r in rows if r["verdict"] == "fail" and r["final"] is not None]
    out_path = os.path.join(HERE, "test_runs.jsonl")
    done = {json.loads(l)["trial_id"] for l in open(out_path)} if os.path.exists(out_path) else set()
    todo = [r for r in rows if r["trial_id"] not in done]
    print(len(rows), "failed trials,", len(todo), "to fetch", flush=True)
    with open(out_path, "a") as out, ThreadPoolExecutor(10) as ex:
        for r, s in zip(todo, ex.map(lambda r: summarize(r["trial_path"]), todo)):
            if s is None:
                continue
            out.write(json.dumps({"trial_id": r["trial_id"], "model": r["model"], "harness": r["harness"], "benchmark": r["benchmark"], **s}) + "\n")
            out.flush()
    print("done", flush=True)
