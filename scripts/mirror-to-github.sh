#!/usr/bin/env bash
# Uso desde GitLab CI: empuja todos los refs a GitHub.
set -euo pipefail

: "${GH_TOKEN:?Define GH_TOKEN con un token de GitHub con permiso repo}"

GITHUB_REPO="${GITHUB_REPO:-BENDER35/disp-ikea-script.git}"
REMOTE_URL="https://x-access-token:${GH_TOKEN}@github.com/${GITHUB_REPO}"

git remote remove github-mirror 2>/dev/null || true
git remote add github-mirror "${REMOTE_URL}"
git fetch --all --tags --prune >/dev/null 2>&1 || true
# Solo ramas y etiquetas: --mirror también empujaría refs/remotes/*, que GitHub rechaza.
git push --force --prune github-mirror \
  'refs/heads/*:refs/heads/*' \
  'refs/tags/*:refs/tags/*'

printf '[ok] espejo GitLab -> GitHub actualizado\n'
