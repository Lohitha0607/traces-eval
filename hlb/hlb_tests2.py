"""Follow-up reader question (HF post, 31 Dec, @segadiarrah): when an agent's last self-run test PASSED on a failed trial,
had the agent written or edited the tests it ran? For each failed trial that ran tests, record which test files the agent
wrote before its last test command, and whether that last command names one of them. One summary row per trial."""
import json, os, re, sys
from concurrent.futures import ThreadPoolExecutor
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
HERE = os.path.dirname(os.path.abspath(__file__))
import urllib.request
BASE = "https://huggingface.co/buckets/harness-hub/harness-leaderboard/resolve/"
from hlb_tests import TEST_CMD, FAIL_OUT  # noqa: E402  (same rules as the first test-run analysis)

TEST_FILE = re.compile(r"((^|/)(tests?|spec|__tests__|testdata)/\S*|(^|/)test_[\w.-]+\.\w+|[\w.-]+_test\.\w+|[\w.-]+\.(test|spec)\.\w+|"
                       r"[\w.-]+Tests?\.\w+|[\w.-]+_spec\.rb)$")
PATH_KEYS = ("path", "file_path", "filepath", "filename", "file", "target_file", "absolute_path")
WRITE_TOOL = re.compile(r"write|edit|create|replace|patch|insert|save|apply|file_editor", re.I)
PATCH_FILE = re.compile(r"^(?:\*\*\* (?:Add|Update) File: |\+\+\+ b/)(\S+)", re.M)
SHELL_WRITE = re.compile(r"(?:>>?|\btee(?: -a)?|\bsed -i(?:\s+''|\s+-e)?\s+(?:'[^']*'|\"[^\"]*\"))\s*['\"]?([\w./-]+\.\w+)")
PY_WRITE = re.compile(r"open\(\s*[rf]?['\"]([\w./-]+\.\w+)['\"]\s*,\s*['\"][wa]")


def written_paths(call):
    name, args = str(call.get("function_name") or call.get("name") or ""), call.get("arguments")
    if isinstance(args, str):
        try:
            args = json.loads(args)
        except Exception:
            args = {"command": args}
    if not isinstance(args, dict):
        return []
    low = {str(k).lower(): v for k, v in args.items()}
    out = []
    if WRITE_TOOL.search(name) or str(low.get("command", "")) in ("create", "str_replace", "insert", "write"):
        out += [str(low[k]) for k in PATH_KEYS if isinstance(low.get(k), str)]
    text = json.dumps(args).replace("\\n", "\n")
    out += PATCH_FILE.findall(text) + SHELL_WRITE.findall(text) + PY_WRITE.findall(text)
    return out


def summarize(path):
    try:
        with urllib.request.urlopen(BASE + path + "agent/trajectory.json", timeout=90) as f:
            steps = json.load(f).get("steps", [])
    except Exception:
        return None
    written, last = set(), None
    for s in steps:
        calls = s.get("tool_calls") or []
        obs = s.get("observation") or {}
        res = {r.get("source_call_id"): str(r.get("content", "")) for r in (obs.get("results") or [])} if isinstance(obs, dict) else {}
        for c in calls:
            cmd = json.dumps(c.get("arguments", ""))
            if TEST_CMD.search(cmd):
                out = res.get(c.get("tool_call_id"), "")
                tests_written = sorted(p for p in written if TEST_FILE.search(p))
                names_written = any(os.path.basename(p) in cmd or os.path.splitext(os.path.basename(p))[0] in cmd for p in tests_written)
                last = {"last_test": "fail" if FAIL_OUT.search(out[-6000:]) else "pass",
                        "wrote_tests_before": bool(tests_written), "last_cmd_names_written_test": names_written}
            written.update(written_paths(c))
    return last


if __name__ == "__main__":
    tr = {json.loads(l)["trial_id"]: json.loads(l) for l in open(os.path.join(HERE, "test_runs.jsonl"))}
    rows = [json.loads(l) for l in open(os.path.join(HERE, "final_msgs.jsonl"))]
    rows = [r for r in rows if r["verdict"] == "fail" and r["final"] is not None and tr.get(r["trial_id"], {}).get("last_test") in ("pass", "fail")]
    out_path = os.path.join(HERE, "test_authorship.jsonl")
    done = {json.loads(l)["trial_id"] for l in open(out_path)} if os.path.exists(out_path) else set()
    todo = [r for r in rows if r["trial_id"] not in done]
    print(len(rows), "failed trials that ran tests,", len(todo), "to fetch", flush=True)
    with open(out_path, "a") as out, ThreadPoolExecutor(10) as ex:
        for r, s in zip(todo, ex.map(lambda r: summarize(r["trial_path"]), todo)):
            if s is None:
                continue
            out.write(json.dumps({"trial_id": r["trial_id"], "model": r["model"], "harness": r["harness"], "benchmark": r["benchmark"], **s}) + "\n")
            out.flush()
    print("done", flush=True)
