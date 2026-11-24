#!/bin/bash
# Controlled experiments: for each proof task, check validity (oracle=1, nop=0) on the original version,
# then run goose 3x on the original and 3x on the clarified version. Results -> results/proofs.tsv
# Usage: ./run_proofs.sh name1 name2 ...   (names as in tasks/proof-<name>-original)
set -uo pipefail
cd "$(dirname "$0")"
MODEL="${MODEL:-openrouter/nvidia/nemotron-3.5-super-vl:free}"
H=~/Desktop/harbor
reward() { cat "$1"/*/verifier/reward.txt 2>/dev/null | tr '\n' ' '; }
for name in "$@"; do
  for a in oracle nop; do
    job="check-proof-$name-$a"; rm -rf "jobs/$job"
    (cd $H && NO_COLOR=1 uv run harbor run -p "$OLDPWD/tasks/proof-$name-original" -a $a -n 1 -o "$OLDPWD/jobs" --job-name "$job") > "jobs/$job.log" 2>&1
  done
  o=$(reward "jobs/check-proof-$name-oracle"); n=$(reward "jobs/check-proof-$name-nop")
  if [ "${o// /}" != "1" ] || [ "${n// /}" != "0" ]; then
    printf "%s\tINVALID\toracle=%s nop=%s\n" "$name" "$o" "$n" | tee -a results/proofs.tsv; continue
  fi
  for v in original clarified; do
    job="proof-goose-$name-$v"; rm -rf "jobs/$job"
    (cd $H && NO_COLOR=1 uv run harbor run -p "$OLDPWD/tasks/proof-$name-$v" -a goose -m "$MODEL" -k 3 -n 1 -o "$OLDPWD/jobs" --job-name "$job") > "jobs/$job.log" 2>&1
  done
  printf "%s\toriginal=%s\tclarified=%s\n" "$name" "$(reward jobs/proof-goose-$name-original)" "$(reward jobs/proof-goose-$name-clarified)" | tee -a results/proofs.tsv
done
