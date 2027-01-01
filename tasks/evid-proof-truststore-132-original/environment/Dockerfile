FROM aweaiteam/scaleswe:sethmlarson_truststore_pr132
WORKDIR /workspace/truststore
RUN git clean -fd -e '*.egg-info' -e '.tox' -e '.venv' && git checkout 178fea29c3fb5b14a62deeb112ed3e3d81e95157 -f && git reset --hard HEAD && git checkout -b scaleswe && git config user.email 'scaleswe@example.com' && git config user.name 'scaleswe-engine' && rm -f .git/packed-refs && find .git/refs/heads -type f ! -name 'scaleswe' -delete && rm -rf .git/refs/tags .git/refs/remotes && git reflog expire --expire=now --all && git gc --prune=now --aggressive
