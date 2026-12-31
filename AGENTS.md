# AGENTS.md: mimir

Public benchmark tasks for Yggdrasil. The company invariants apply:
[ouroboric AGENTS.md](https://github.com/ouroboric-dev/ouroboric/blob/main/AGENTS.md#invariants).

- Never change a task's `instruction.md`, `task.toml` or `environment/` in place. A change is a new
  task version, made by the founder.
- `results/` and `loop-tasks/` only gain files. Never edit or delete a file there (only the derived
  `results/INDEX.md` changes); write a record with the umbrella's `scripts/experiment-record.py`, then run
  `scripts/check-results.sh`. A record never names an operator.
- Hidden test suites never go in this repo. Only retired suites are published here, by the founder.
- Never look for, read or reconstruct a task's hidden suite. Build to the brief.
- A `sample-suite/` is public and is not a hidden suite. Its `reference/` solution only tests the suite; never
  use it to build a task. Run `scripts/check-task.sh <task-dir>` after any change to a task folder.
- Check a brief's SHA-256 against the table in `README.md` before running a task.
- Tasks: work starts with a tracker item. The lifecycle is in the umbrella's `docs/2-engineering/task-tracker.md`;
  file and claim items with the `write-task` skill, through `scripts/beads.sh`.

## Standards

This repo obeys these standards, merged from the top down. A lower one may add or tighten, never loosen.

1. [Ouroboric](https://github.com/ouroboric-dev/ouroboric/blob/main/standards/README.md)
