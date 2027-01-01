FROM aweaiteam/scaleswe:roniemartinez_latex2mathml_pr137
WORKDIR /workspace/latex2mathml
RUN git clean -fd -e '*.egg-info' -e '.tox' -e '.venv' && git checkout 3e16c2b53a5079a1d953d01f17b950fec8180a7c -f && git reset --hard HEAD && git checkout -b scaleswe && git config user.email 'scaleswe@example.com' && git config user.name 'scaleswe-engine' && rm -f .git/packed-refs && find .git/refs/heads -type f ! -name 'scaleswe' -delete && rm -rf .git/refs/tags .git/refs/remotes && git reflog expire --expire=now --all && git gc --prune=now --aggressive
