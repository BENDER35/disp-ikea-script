#!/usr/bin/env bash
# Uso desde GitLab CI: empuja ramas y etiquetas a GitHub.
set -euo pipefail

: "${GH_TOKEN:?Define GH_TOKEN con un token de GitHub con permiso repo}"

GITHUB_REPO="${GITHUB_REPO:-BENDER35/disp-ikea-script.git}"
REMOTE_URL="${MIRROR_URL:-https://x-access-token:${GH_TOKEN}@github.com/${GITHUB_REPO}}"
REMOTE_NAME="github-mirror"

git remote remove "${REMOTE_NAME}" 2>/dev/null || true
git remote add "${REMOTE_NAME}" "${REMOTE_URL}"

# GitLab CI suele usar detached HEAD: se usan las refs remote-tracking de origin.
if [[ "$(git rev-parse --is-shallow-repository)" == "true" ]]; then
  git fetch --unshallow --tags origin >/dev/null 2>&1 || true
fi
git fetch --force --prune --tags origin >/dev/null

declare -a refspecs=()
while IFS= read -r ref; do
  branch="${ref#refs/remotes/origin/}"
  [[ "${branch}" == "HEAD" ]] && continue
  refspecs+=("${ref}:refs/heads/${branch}")
done < <(git for-each-ref --format='%(refname)' refs/remotes/origin/)

(( ${#refspecs[@]} > 0 )) || { printf '[error] no se encontraron ramas en origin\n' >&2; exit 1; }

# --mirror también empujaría refs/remotes/*, que GitHub rechaza.
git push --force --prune "${REMOTE_NAME}" \
  "${refspecs[@]}" \
  'refs/tags/*:refs/tags/*'

printf '[ok] espejo GitLab -> GitHub actualizado\n'
