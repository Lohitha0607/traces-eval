FROM aweaiteam/scaleswe:pdm-project_pdm-backend_pr120
WORKDIR /workspace/pdm-backend
RUN git clean -fd -e '*.egg-info' -e '.tox' -e '.venv' && git checkout 8d43250b6714c8432e268be992a456fc641eae81 -f && git reset --hard HEAD && git checkout -b scaleswe && git config user.email 'scaleswe@example.com' && git config user.name 'scaleswe-engine' && rm -f .git/packed-refs && find .git/refs/heads -type f ! -name 'scaleswe' -delete && rm -rf .git/refs/tags .git/refs/remotes && git reflog expire --expire=now --all && git gc --prune=now --aggressive
