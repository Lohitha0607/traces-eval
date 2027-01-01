FROM aweaiteam/scaleswe:frictionlessdata_tableschema-py_pr269
WORKDIR /workspace/tableschema-py
RUN git clean -fd -e '*.egg-info' -e '.tox' -e '.venv' && git checkout 88e9002c57d952e28f444b4f68f1fb0cd152ff03 -f && git reset --hard HEAD && git checkout -b scaleswe && git config user.email 'scaleswe@example.com' && git config user.name 'scaleswe-engine' && rm -f .git/packed-refs && find .git/refs/heads -type f ! -name 'scaleswe' -delete && rm -rf .git/refs/tags .git/refs/remotes && git reflog expire --expire=now --all && git gc --prune=now --aggressive
