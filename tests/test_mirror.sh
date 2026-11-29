#!/usr/bin/env bash
# Verifica que el espejo funcione incluso con detached HEAD (como en GitLab CI).
set -euo pipefail

cd "$(dirname "$0")/.."

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

git clone --quiet --no-local . "${TMP_DIR}/src"
git -C "${TMP_DIR}/src" checkout --quiet --detach HEAD
git init --quiet --bare "${TMP_DIR}/dest.git"

GH_TOKEN="dummy" MIRROR_URL="${TMP_DIR}/dest.git" \
  "${TMP_DIR}/src/scripts/mirror-to-github.sh" >"${TMP_DIR}/mirror.log" 2>&1 \
  || { cat "${TMP_DIR}/mirror.log" >&2; exit 1; }

[[ -n "$(git --git-dir="${TMP_DIR}/dest.git" rev-parse refs/heads/main)" ]] \
  || { printf '[FAIL] falta refs/heads/main en el destino\n' >&2; exit 1; }

printf '[ok] espejo con detached HEAD verificado\n'
