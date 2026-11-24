FROM aweaiteam/scaleswe:loadsmart_django-jaiminho_pr29
WORKDIR /workspace/django-jaiminho
RUN git clean -fd -e '*.egg-info' -e '.tox' -e '.venv' && git checkout ced41a6b101e4bf9579f0b7245091d67935a19a3 -f && git reset --hard HEAD && git checkout -b scaleswe && git config user.email 'scaleswe@example.com' && git config user.name 'scaleswe-engine' && rm -f .git/packed-refs && find .git/refs/heads -type f ! -name 'scaleswe' -delete && rm -rf .git/refs/tags .git/refs/remotes && git reflog expire --expire=now --all && git gc --prune=now --aggressive
