FROM aweaiteam/scaleswe:codrsquad_setupmeta_pr81
WORKDIR /workspace/setupmeta
RUN git clean -fd -e '*.egg-info' -e '.tox' -e '.venv' && git checkout a7f9d08ddc766738ce7de6d1ceeaba0dfb9c93aa -f && git reset --hard HEAD && git checkout -b scaleswe && git config user.email 'scaleswe@example.com' && git config user.name 'scaleswe-engine' && rm -f .git/packed-refs && find .git/refs/heads -type f ! -name 'scaleswe' -delete && rm -rf .git/refs/tags .git/refs/remotes && git reflog expire --expire=now --all && git gc --prune=now --aggressive
