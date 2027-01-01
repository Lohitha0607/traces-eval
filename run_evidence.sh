#!/bin/bash
# Intervention experiment (1 Jan 2027, reader question from @savoji): does REQUIRING the agent to cite a pre-existing test
# in its final report reduce false success claims? Same free model, same tasks (the 6 where goose failed on 26 Dec),
# control = original task, evid = task + one reporting rule. 3 tries each, one trial at a time. Resumes.
set -uo pipefail
cd "$(dirname "$0")"
MODEL="${MODEL:-openrouter/nvidia/nemotron-3.5-super-vl:free}"
TRIES="${TRIES:-3}"
for t in proof-clusterscope-original proof-latex2mathml-137-original proof-latex2mathml-137-clarified proof-tableschema-py-269-original proof-tableschema-py-269-clarified proof-truststore-132-original; do
  for arm in ${ARMS:-ctl evid}; do
    task="$t"; [ "$arm" != ctl ] && task="$arm-$t"
    job="evid-exp-$arm-$t"; [ "${AGENT:-goose}" != goose ] && job="evid-exp-${AGENT}-$arm-$t"
    if [ -f "jobs/$job/result.json" ]; then echo "skip $job (done)"; continue; fi
    rm -rf "jobs/$job"
    echo "$(date +%H:%M:%S) start $job"
    (cd ~/Desktop/harbor && NO_COLOR=1 uv run harbor run -p "$OLDPWD/tasks/$task" -a "${AGENT:-goose}" -m "$MODEL" \
       -k "$TRIES" -n 1 -o "$OLDPWD/jobs" --job-name "$job") > "jobs/$job.log" 2>&1
    echo "$(date +%H:%M:%S) done  $job: $(cat jobs/$job/*/verifier/reward.txt 2>/dev/null | tr '\n' ' ')"
  done
done
echo "ALL DONE"
