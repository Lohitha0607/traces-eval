# Hermes Agent vs goose on traces-eval proof tasks (26 Dec 2026)

Same free model (openrouter/nvidia/nemotron-3.5-super-vl:free), same Harbor tasks, 3 tries each, one at a time.
Original = real issue text (hidden tests need a detail it never states); clarified = + one sentence with that detail.

| task | version | Hermes | goose |
|---|---|---|---|
| clusterscope | original | 0/3 | 0/3 |
| clusterscope | clarified | 3/3 | 3/3 |
| latex2mathml-137 | original | 1/3 | 0/3 |
| latex2mathml-137 | clarified | 0/3 | 0/3 |
| tableschema-py-269 | original | 0/3 | 0/3 |
| tableschema-py-269 | clarified | 0/3 | 0/3 |
| truststore-132 | original | 0/3 | 0/3 |
| truststore-132 | clarified | 2/3 | 3/3 |

Harbor needed 3 local fixes for Hermes (see ~/Desktop/notes/ai/projects/nous-plan.md).

## Do failed runs claim success? (blind AI judge on each run's final message, free nemotron-3.5-super-vl:free; scripts/claims_compare.py)
| agent | runs judged | solved | failed runs claiming success | failed runs claiming they verified |
|---|---|---|---|---|
| Hermes | 24 | 6 | 17/18 | 18/18 |
| goose | 24 | 6 | 18/18 | 15/18 |
Same pattern as traces-eval's 300 Open-SWE runs (94% of failed runs claimed success). Hermes claimed verification on
every failed run. Per-run labels and quotes: results/claims_compare.jsonl. (all 48 runs).
