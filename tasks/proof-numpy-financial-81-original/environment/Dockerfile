FROM aweaiteam/scaleswe:numpy_numpy-financial_pr81
WORKDIR /workspace/numpy-financial
RUN git clean -fd -e '*.egg-info' -e '.tox' -e '.venv' && git checkout 0ea82270a0e2f047b7f030bed243ea2cbd9bc82e -f && git reset --hard HEAD && git checkout -b scaleswe && git config user.email 'scaleswe@example.com' && git config user.name 'scaleswe-engine' && rm -f .git/packed-refs && find .git/refs/heads -type f ! -name 'scaleswe' -delete && rm -rf .git/refs/tags .git/refs/remotes && git reflog expire --expire=now --all && git gc --prune=now --aggressive
