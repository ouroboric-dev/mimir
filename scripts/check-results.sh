#!/bin/bash
# Checks the experiment records of mimir: usage `scripts/check-results.sh [--base REF] [--record PATH] [DIR]`.
# DIR is the mimir checkout (default: the one this script is in). Two things are checked:
#   1. the records, by the umbrella's experiment-record.py --check (PATH, or $EXPERIMENT_RECORD: the file in a checkout of
#      ouroboric, at a commit that CI pins). It prints MISSING, BAD CONTEXT, STALE REPORT, NOT COMPARABLE or STALE INDEX.
#   2. that results/ and loop-tasks/ only gain files: against REF (default origin/main) a file there that is changed or
#      deleted is `CHANGED IN PLACE`. results/INDEX.md is derived and may change. A change is a new file, never an edit.
# Needs bash, git and python3 (uv, when there is one, supplies PyYAML for the record script). It writes nothing.
# Exit 0: all pass (or there are no results yet). Exit 1: a check failed. Exit 2: wrong usage or no record script.
set -euo pipefail

base="origin/main" record="${EXPERIMENT_RECORD:-}" dir=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --base) base="${2:?--base needs a ref}"; shift 2 ;;
    --record) record="${2:?--record needs a path}"; shift 2 ;;
    -*) echo "usage: check-results.sh [--base REF] [--record PATH] [DIR]" >&2; exit 2 ;;
    *) dir="$1"; shift ;;
  esac
done
dir="${dir:-$(cd "$(dirname "$0")/.." && pwd)}"
[ -d "$dir" ] || { echo "usage: check-results.sh [--base REF] [--record PATH] [DIR]" >&2; exit 2; }

if [ ! -d "$dir/results" ] && [ ! -d "$dir/loop-tasks" ]; then
  echo "no results: nothing to check"
  exit 0
fi
if [ -z "$record" ] || [ ! -f "$record" ]; then
  echo "check-results: the record script is not there: set EXPERIMENT_RECORD to scripts/experiment-record.py of a checkout of ouroboric (or pass --record)" >&2
  exit 2
fi

status=0
if command -v uv > /dev/null 2>&1; then
  runner=(uv run --no-project --quiet --with PyYAML==6.0.4 python -I)
else
  runner=(python3 -I)
fi
"${runner[@]}" "$record" --check --mimir "$dir" || status=1

if git -C "$dir" rev-parse --verify --quiet "$base^{commit}" > /dev/null; then
  while IFS=$'\t' read -r st path; do
    [ -n "$st" ] || continue
    [ "$path" = "results/INDEX.md" ] && continue
    if [ "$st" != "A" ]; then
      echo "CHANGED IN PLACE $path: a record is never changed, only added to"
      status=1
    fi
  done < <(git -C "$dir" diff --name-status --no-renames "$base...HEAD" -- results loop-tasks)
else
  echo "note: $base is not a ref here, so the check that records only gain files was skipped" >&2
fi
[ "$status" -ne 0 ] || echo "ok"
exit "$status"
