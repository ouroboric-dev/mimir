# mimir

Public benchmark tasks for [Yggdrasil](https://github.com/ouroboric-dev/yggdrasil), the Ouroboric
software factory. Each task is a frozen product brief that a factory builds from scratch, in
[Harbor](https://github.com/harbor-framework/harbor)'s task format.

| Task                                                       | Version | Brief SHA-256                                                      |
| ---------------------------------------------------------- | ------- | ------------------------------------------------------------------ |
| [`client-gallery-lite`](client-gallery-lite/)              | 4.1.0   | `bd4b2c7aaf532d51acb3a7edfd5b193d368db8445093b7a24cd80b7ee24d8319` |
| `client-gallery-lite`, in the history (no services baked)  | 4.0.0   | `bd4b2c7aaf532d51acb3a7edfd5b193d368db8445093b7a24cd80b7ee24d8319` |
| [`smoke-notes`](smoke-notes/)                              | 1.0.0   | `637d14afbc4140df9ce586123a51804ddfc81a70ef1e91ae6fa1662a92f0ef82` |

A task holds:

- `instruction.md`: the brief. It is frozen: any change makes a new task version.
- `task.toml`: limits, budget and grading settings.
- `environment/`: the machine a build runs on, and the machine it is graded on.
- `sample-suite/` (optional): a small PUBLIC suite that shows the shape of the hidden one and tests the
  grader. It is not the hidden suite and it scores nothing. `smoke-notes` has one, with a reference
  solution that only tests the suite.

Builds are graded by hidden black-box suites, which are kept private so they don't leak to other
factories or into model training data. When a suite is retired, it is published here with its scores.

## Checking a task

`scripts/check-task.sh <task-dir>` checks the brief hash, the `task.toml` keys, the weights and, when
there is a sample suite, its manifest. `bash scripts/check-task.test.sh` tests the check.

## Experiment records

`results/<id>/` holds one experiment of the factory's loops: its spec, cells, weights, report, diagnostics and
retrospectives. `loop-tasks/<task>/<version>/` holds the frozen tasks they ran on. The rules are in
`results/METHOD.md`. Both folders only gain new files: a record is written once by the umbrella's
`scripts/experiment-record.py` and never changed. `scripts/check-results.sh` checks them (set `EXPERIMENT_RECORD` to that
script); `bash scripts/check-results.test.sh` tests the check.

## Mímir's well

In the myth, wisdom is hidden in Mímir's well. Here, `mimir` is the benchmarks the factory is measured against.
It is one of the three wells of the [Ouroboric standards](https://github.com/ouroboric-dev/ouroboric/blob/main/standards/README.md).

- `mimir` is never a node of any tree. The `ouroboric` repo will pin it as a submodule (tree design step 5) that
  its `umbrella.yaml` does not list, so the factory can never change the benchmark it is measured by.
- The pin records which benchmark version each release was measured on.
- The hidden suites stay outside the tree, in a private repo that the operator's config points to.

## Contributing

Run `uvx pre-commit install` once after cloning, so `gitleaks` checks each commit for secrets.

## Licence

The task files are AGPL-3.0-only; this README and `AGENTS.md` are CC-BY-4.0 (see `REUSE.toml`). The
name "Ouroboric" and the logos are trademarks and are not covered by these licences; see
[TRADEMARKS.md](https://github.com/ouroboric-dev/ouroboric/blob/main/TRADEMARKS.md).
