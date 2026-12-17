#!/bin/bash
# Tests scripts/check-results.sh with a fake experiment-record.py and a throwaway git repo.
# Run: bash scripts/check-results.test.sh   Exit 0 when every case behaves.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
check="$root/scripts/check-results.sh"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
failed=0

# expect <name> <exit code> <text in the output> <args...>   (EXPERIMENT_RECORD and the cwd are set by the caller)
expect() {
  local name="$1" code="$2" text="$3" out rc=0
  shift 3
  out="$("$check" "$@" 2>&1)" || rc=$?
  if [ "$rc" -ne "$code" ] || ! grep -qF -- "$text" <<<"$out"; then
    echo "FAIL $name: exit $rc (want $code), output: $out"
    failed=1
  else
    echo "ok   $name"
  fi
}

# The fake record script: it prints what $work/faults holds for --check, and exits 1 when that is not empty.
cat > "$work/record.py" <<'PY'
import sys
text = open(sys.argv[0].rsplit("/", 1)[0] + "/faults").read()
sys.stdout.write(text)
sys.exit(1 if text else 0)
PY
: > "$work/faults"
export EXPERIMENT_RECORD="$work/record.py"

repo="$work/repo"
mkdir -p "$repo/results/exp1" "$repo/loop-tasks/t/1"
cd "$repo"
git init -q -b main
git config user.email t@example.invalid
git config user.name t
echo base > README.md
git add . && git commit -qm base && git tag b0
echo 1 > results/exp1/experiment.yaml
echo b > loop-tasks/t/1/brief.md
echo "# idx" > results/INDEX.md
git add -A && git commit -qm "add a result" && git tag b1

expect "a clean tree passes" 0 "ok" --base b0 .
printf 'STALE REPORT exp1: report.md is not what the cells give\n' > "$work/faults"
expect "a fault of the record script fails the check and is printed" 1 "STALE REPORT exp1" --base b0 .
: > "$work/faults"
echo 2 >> results/exp1/experiment.yaml
git commit -qam "edit a record"
expect "a record changed in place fails" 1 "CHANGED IN PLACE results/exp1/experiment.yaml" --base b1 .
git revert --no-edit HEAD >/dev/null
git rm -q loop-tasks/t/1/brief.md && git commit -qm "delete a task file"
expect "a deleted loop task file fails" 1 "CHANGED IN PLACE loop-tasks/t/1/brief.md" --base b1 .
git revert --no-edit HEAD >/dev/null
echo more >> results/INDEX.md && git commit -qam "index"
expect "the derived index may change" 0 "ok" --base b0 .
expect "a record script that is not there is exit 2 with the way to get it" 2 "EXPERIMENT_RECORD" --base b0 --record "$work/nope.py" .
mkdir "$work/empty" && (cd "$work/empty" && git init -q -b main && expect "a repo with no results passes" 0 "no results" .)
exit "$failed"
