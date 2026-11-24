FROM aweaiteam/scaleswe:wjohnson_pyapacheatlas_pr38
WORKDIR /workspace/pyapacheatlas
RUN git clean -fd -e '*.egg-info' -e '.tox' -e '.venv' && git checkout 2ff98dbecb866c998b22462d07b90cbf73fe4ba0 -f && git reset --hard HEAD && git checkout -b scaleswe && git config user.email 'scaleswe@example.com' && git config user.name 'scaleswe-engine' && rm -f .git/packed-refs && find .git/refs/heads -type f ! -name 'scaleswe' -delete && rm -rf .git/refs/tags .git/refs/remotes && git reflog expire --expire=now --all && git gc --prune=now --aggressive
