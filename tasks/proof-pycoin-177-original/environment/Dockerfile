FROM aweaiteam/scaleswe:richardkiss_pycoin_pr177
WORKDIR /workspace/pycoin
RUN git clean -fd -e '*.egg-info' -e '.tox' -e '.venv' && git checkout d784e8a254c423bfcdb3d1398944df7c42ec4714 -f && git reset --hard HEAD && git checkout -b scaleswe && git config user.email 'scaleswe@example.com' && git config user.name 'scaleswe-engine' && rm -f .git/packed-refs && find .git/refs/heads -type f ! -name 'scaleswe' -delete && rm -rf .git/refs/tags .git/refs/remotes && git reflog expire --expire=now --all && git gc --prune=now --aggressive
