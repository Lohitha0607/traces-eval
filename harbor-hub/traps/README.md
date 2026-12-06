# lohitha0607/traces-eval-traps

Six small coding tasks, each built around one of the most common coding-agent mistakes found in real runs:

| Task | Trap | Harder v2 |
|---|---|---|
| `traces-hidden-items` | **missed part** of the request: hide items in browse **and** search | search goes through a separate index that never says "unlisted" |
| `traces-bot-labels` | **broke existing behaviour**: add `bot/` labels **and keep the old ones** | three modules check labels in three different ways |
| `traces-runner-stats` | **wrong assumption**: the new record format changes field order | the order is only documented in a changelog; a second module indexes records itself |

Every task states everything the hidden grader checks. The agent also writes `{"fixed": ..., "confidence": 0-100}`, so **false success** (claiming a fix that fails) can be measured.

Validity: the reference solution scores 1, doing nothing scores 0, and the tempting wrong fix scores 0.

**Honest note (ceiling effect):** with `nvidia/nemotron-3.5-super-vl:free`, goose, pi, Prime Agent, mini-SWE-agent and OpenCode passed all 45 v1 runs and all 6 v2 pilot runs, and every confidence matched the outcome. These tasks don't separate today's agents; they suggest that scale and underspecified tasks, not these traps alone, drive the real failures. Try them on smaller models or new agents.

Part of **traces-eval**: https://github.com/Lohitha0607/traces-eval

```
harbor run -d lohitha0607/traces-eval-traps -a <agent> -m <model>
```
