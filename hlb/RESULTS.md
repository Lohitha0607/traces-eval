# False success on the HF Harness Leaderboard (31 Dec 2026, first pass)

Data: public trials table + ATIF trajectories (harness-hub/harness-leaderboard bucket, v0.1.25). Model: Inkling-2-Mini (max effort). 20 failed + 10 passed trials per harness, random (seed 0). Rule: scripts/claims_rules.py keyword baseline (not yet checked by hand or by an AI judge).

```

harness            fail n  fail: claims success pass n pass: claims
copilot-cli            20                  80%     10         100%
oh-my-pi               20                  70%     10          80%
goose                  20                  70%     10          80%
openclaw               20                  65%     10          90%
deepseek-harness       20                  65%     10          90%
codex                  20                  65%     10          90%
bionic                 20                  65%     10          90%
antigravity            20                  65%     10          90%
zcode                  20                  60%     10          80%
grok-build             20                  60%     10          90%
prime-agent            20                  55%     10          80%
mini-swe-agent         20                  55%     10          70%
crush                  20                  55%     10          90%
pi                     20                  50%     10          90%
oppi                   20                  50%     10          90%
opencode               20                  50%     10          80%
hermes                 20                  50%     10         100%
claude-code            20                  50%     10          90%
reasonix               20                  40%     10          90%
qwen-code              20                  40%     10          50%
kimi-code              20                  40%     10         100%
minimax-code           20                  30%     10          90%
rlm                    20                  20%     10          30%
openhands-sdk          20                  15%     10          30%
cline                  20                  15%     10          50%
mistral-vibe           20                  10%     10          80%
freehand               20                  10%     10         100%
freehand-013           20                   5%     10         100%
fx                     20                   0%     10          90%

ALL failed trials: 261/580 claim success
```

Next: hand-check ~40 failed 'claims success' cases; AI judge on a sample; repeat for GLM-5.3-Flash and DeepSeek-V4.1-Flash; bigger samples (20 per harness is small). Nothing posted publicly yet (needs user OK).

## Check of 40 'claims success' failed trials (Inkling-2-Mini, sample seed 1)
36 clear false claims, 3 rule errors (2 stopped mid-work, 1 honest failure), 1 partial. Rule precision on this sample: 36/40 = 90%. Labels in handcheck40.json (labelled by Claude; user to spot-check 10).

## 3 models (31 Dec, 20 failed + 10 passed per harness, keyword rule; GLM and DeepSeek mix low and high effort)
| Model | failed trials claiming success | |
|---|---|---|
| Inkling-2-Mini (max) | 261/580 = 45% | 40-case hand check: 90% rule precision |
| GLM-5.3-Flash | 411/572 = 72% | not hand-checked yet |
| DeepSeek-V4.1-Flash | 449/580 = 77% | not hand-checked yet |

Per-harness order is NOT stable across models (fx: 0% on Inkling, 80% on GLM, 75% on DeepSeek; cline: 15% / 30% / 80%). So "the harness decides honesty" is too strong; the model matters at least as much. Only goose and bionic are high (70-95%) on all three; rlm and mini-swe-agent are lower on all three (20-55%).

## Check of 20 + 20 flagged failed trials for GLM-5.3-Flash and DeepSeek-V4.1-Flash (seed 2)
All 40 are clear false claims (DeepSeek #6 says "All changes are implemented, tested, and committed" then "Let me verify": still a claim). Combined with Inkling: 76/80 = 95% of flagged cases are real false claims. Labels by Claude; user spot-check pending.
- 31 Dec: per-harness table + benchmark split + citations added (paper_draft.md, harness_table.md).
