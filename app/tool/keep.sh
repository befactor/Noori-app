#!/bin/bash
# Puts a folder alone on a branch of this repository, in place of what was there. Use: keep.sh <folder> <branch>
set -e
case $2 in native-try-*) ;; *) echo "only native-try-* branches"; exit 1 ;; esac
[ -d "$1" ] || exit 0
cd "$1"
echo '{"git":{"deploymentEnabled":false}}' > vercel.json
git init -q . && git add -A && git -c user.name=build -c user.email=build@users.noreply.github.com commit -qm "Trial: $GITHUB_SHA"
git push -qf "https://x-access-token:$TOKEN@github.com/$GITHUB_REPOSITORY.git" "HEAD:refs/heads/$2"
