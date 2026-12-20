#!/bin/bash
# Resolve just the identity and commit pair of a GitHub PR. Never read discussion or reviews.
# usage: pr-target.sh <number|url|current>
set -euo pipefail
target=${1:?expected a pull request number, URL or current}
for cmd in gh jq; do
  command -v "$cmd" >/dev/null || { echo "reviewing a pull request needs $cmd" >&2; exit 2; }
done
args=()
expected=""
if [[ $target =~ ^#?([1-9][0-9]*)$ ]]; then
  expected=${BASH_REMATCH[1]}
  args=("$expected")
elif [[ $target =~ ^https://github\.com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+/pull/[1-9][0-9]*/?$ ]]; then
  expected=${target%/}
  args=("$expected")
elif [ "$target" != current ]; then
  echo "expected a GitHub PR number, pull request URL or current" >&2; exit 2
fi

info=$(gh pr view "${args[@]}" --json number,url,state,headRefOid,baseRefName,baseRefOid)
url=$(jq -er .url <<<"$info")
[[ $url =~ ^https://github\.com/([A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+)/pull/([1-9][0-9]*)$ ]] ||
  { echo "expected a github.com pull request" >&2; exit 2; }
repo=${BASH_REMATCH[1]}; number=${BASH_REMATCH[2]}
if [ -n "$expected" ] && [ "$expected" != "$number" ] && [ "${expected,,}" != "${url,,}" ]; then
  echo "requested PR $expected but GitHub returned $url" >&2; exit 2
fi
jq -e --arg repo "$repo" --argjson n "$number" '
  select(.number == $n and .state == "OPEN" and (.baseRefName | length > 0)
         and (.headRefOid | test("^[0-9a-f]{40}$")) and (.baseRefOid | test("^[0-9a-f]{40}$")))
  | {url, repo: $repo, number, head: .headRefOid, base: .baseRefName, base_oid: .baseRefOid}
' <<<"$info" || { echo "cannot resolve an open pull request with both commits at $url" >&2; exit 2; }
