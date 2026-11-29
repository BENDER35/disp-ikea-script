#!/usr/bin/env bash
# Uso local o desde GitHub Actions: empuja todos los refs a GitLab.
set -euo pipefail

: "${GITLAB_TOKEN:?Define GITLAB_TOKEN con un token de proyecto de GitLab con permiso write_repository}"

GITLAB_REPO="${GITLAB_REPO:-BENDER_5000/disp-ikea-script.git}"
REMOTE_URL="https://oauth2:${GITLAB_TOKEN}@gitlab.com/${GITLAB_REPO}"

git remote remove gitlab-mirror 2>/dev/null || true
git remote add gitlab-mirror "${REMOTE_URL}"
git fetch --all --tags --prune >/dev/null 2>&1 || true
git push --mirror gitlab-mirror

printf '[ok] espejo GitHub -> GitLab actualizado\n'
