#!/bin/bash
# Hermes Agent vs goose: same free model, same tasks, 3 tries each, one trial at a time (free-tier limits, 17 GB Mac).
# Tasks: the 4 proof pairs that pass the validity checks (reference fix = 1, doing nothing = 0), original + clarified.
# Usage: ./run_compare.sh   (resumes: finished jobs are skipped). Needs OPENROUTER_API_KEY.
# Harbor: ~/Desktop/harbor with local Hermes fixes (see ~/Desktop/notes/ai/projects/nous-plan.md).
set -uo pipefail
cd "$(dirname "$0")"
MODEL="${MODEL:-openrouter/nvidia/nemotron-3.5-super-vl:free}"
TRIES="${TRIES:-3}"
for pair in clusterscope latex2mathml-137 tableschema-py-269 truststore-132; do
  for v in original clarified; do
    task="proof-$pair-$v"
    [ "$pair" = clusterscope ] && task="proof-clusterscope-$v"
    for agent in hermes goose; do
      job="compare-$agent-$task"
      if [ -f "jobs/$job/result.json" ]; then echo "skip $job (done)"; continue; fi
      rm -rf "jobs/$job"
      echo "$(date +%H:%M:%S) start $job"
      (cd ~/Desktop/harbor && NO_COLOR=1 uv run harbor run -p "$OLDPWD/tasks/$task" -a "$agent" -m "$MODEL" \
         -k "$TRIES" -n 1 -o "$OLDPWD/jobs" --job-name "$job") > "jobs/$job.log" 2>&1
      echo "$(date +%H:%M:%S) done  $job: $(cat jobs/$job/*/verifier/reward.txt 2>/dev/null | tr '\n' ' ')"
    done
  done
done
echo "ALL DONE"
