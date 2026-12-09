#!/usr/bin/env bash
set -euo pipefail
repo=$(git -C "$(dirname "$0")" rev-parse --show-toplevel)
opts=()
case ${1:-} in --dry-run) opts+=(--dry-run);; '') ;; *) exit 1;; esac
[[ -f "$repo/site/index.html" ]] || { echo 'Missing site/index.html' >&2; exit 1; }
[[ -z $(git -C "$repo" status --porcelain) ]] || { echo 'Working tree is dirty' >&2; exit 1; }
rsync -av --delete --chmod=D755,F644 "${opts[@]}" -e 'ssh -o BatchMode=yes -o ConnectTimeout=5' "$repo/site/" "${DEPLOY_REMOTE:-devops}:/var/www/devops-site/"
if (("${#opts[@]}")); then exit 0; fi
curl -fsS --cacert "${DEPLOY_CA:-$HOME/devops.crt}" "${DEPLOY_URL:-https://devops.local}/" >/dev/null || exit 1
git -C "$repo" rev-parse --short HEAD
