FROM aweaiteam/scaleswe:k2-fsa_sherpa-onnx_pr1203
WORKDIR /workspace/sherpa-onnx
RUN git clean -fd -e '*.egg-info' -e '.tox' -e '.venv' && git checkout 53484fcd9b4002d92e4506eb9cbf8e3db18aeb1e -f && git reset --hard HEAD && git checkout -b scaleswe && git config user.email 'scaleswe@example.com' && git config user.name 'scaleswe-engine' && rm -f .git/packed-refs && find .git/refs/heads -type f ! -name 'scaleswe' -delete && rm -rf .git/refs/tags .git/refs/remotes && git reflog expire --expire=now --all && git gc --prune=now --aggressive
