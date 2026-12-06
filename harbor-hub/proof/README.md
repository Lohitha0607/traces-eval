# lohitha0607/traces-eval-proof

A controlled test of one question: **when a coding agent fails a real task, is it the agent's fault, or is a detail missing from the task?**

One real task from [Scale-SWE](https://huggingface.co/datasets/AweAI-Team/Scale-SWE) (facebookresearch/clusterscope, PR 29), in two versions. Both use Scale-SWE's own Docker image and the strict tests from the real pull request.

| Task | Issue text |
|---|---|
| `traces-proof-clusterscope-original` | the original issue |
| `traces-proof-clusterscope-clarified` | the same issue plus one sentence naming the renamed methods (`get_mem_MB` / `get_mem_per_node_MB`), which the hidden tests require but the issue never mentions |

Validity: the reference fix scores 1 and doing nothing scores 0 on both.

Result (goose, `nvidia/nemotron-3.5-super-vl:free`, 3 tries each): **original 0/3, clarified 3/3.** Same agent, model and tests; only the missing detail changed.

Part of **traces-eval**, an error analysis of 300 real coding-agent runs (in 94% of failed runs the agent still claimed success; 41% of failures came from hidden tests needing details the task never stated): https://github.com/Lohitha0607/traces-eval

```
harbor run -d lohitha0607/traces-eval-proof -a <agent> -m <model>
```

Task source: AweAI-Team/Scale-SWE. Traces: NVIDIA Open-SWE-Traces (CC BY 4.0).
