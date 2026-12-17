# Retro A: the factory

Run for real: the step `jormungandr/experiment-retro-factory` of the retro library, as a one-node graph, on a
Claude Code `sonnet` session (hosted, subscription), the retrospective role. Blind labels: baseline stays
`baseline`, `A` is `baseline-iq4nl`, `B` is `iq3-100k`, `C` is `iq3-256k`, `D` is `iq3-512k`; the session saw
only the labels. Its answer, as written, as lists:

## Went well

- category `other`, severity `medium`, block `params`: All 18 cells passed with no invalid cells. The larger-
  context arms C (262144) and D (524288) had 0 compactions in all 6 cells, against a baseline median of 2, and
  the report calls this clear-better. tokens_in for C was also clear-better. The 102400 context with
  compaction_buffer 0.2 forces compactions in the baseline, and larger context removes them without hurting
  the pass rate.
  Evidence: record:cells/C-0.json, record:cells/D-0.json, record:cells/baseline-0.json
- category `automated-checks`, severity `low`, block `params`: The attempts/first_pass loop converged in every
  cell. Cells needed 1 to 3 attempts and all landed with 0 findings open at landing (checked for D-0). The
  review and fix loop is reliable at this task size.
  Evidence: record:cells/D-0.json, record:cells/baseline-5.json

## Went wrong

- category `tool-economy`, severity `medium`, block `params`: Cost and turns vary widely within an arm.
  Baseline turns ran 49 to 144 and D turns 42 to 142. D-0 took 142 turns, 38 minutes and $1.72 over 2 attempts
  with 1 harness repair. With n=3 per arm, every non-compaction KPI is inconclusive, so the experiment cannot
  show whether the factory or noise drives the spread.
  Evidence: record:cells/D-0.json, record:cells/baseline-5.json, record:cells/A-1.json
- category `other`, severity `medium`, block `harness`: The harness repaired itself in 8 of 18 cells (baseline
  median 1, D median 1). The repairs span arms, so the harness causes some of them, not the weights. The cell
  records give only a count, not the cause.
  Evidence: record:cells/D-0.json, record:cells/baseline-1.json
- category `information-access`, severity `low`, block `harness`: The project copy has an empty run.log and no
  ledgers or transcripts, only the cell records. This retro could not trace why attempts failed or what the
  repairs were, so root causes are unshown.
  Evidence: record:run.log, record:cells/D-0.json

## Suggestions

- category `other`, severity `medium`, block `params`: Hypothesis, not a finding: every arm comparison is
  inconclusive. In the next experiment, set a context of 262144 or more as the default and use it as the
  baseline variant, to test whether it keeps removing compactions. Then raise repeats above 3 on the arms that
  matter for time, turns and cost. D (524288) did not beat C (262144) on compactions, so the larger context is
  unlikely to be worth its cost.
  Evidence: record:cells/C-0.json, record:cells/D-0.json, record:cells/baseline-0.json
- category `automated-checks`, severity `medium`, block `harness`: Record the cause of each harness repair,
  and each failed attempt, as a typed field on the cell record. Keep the ledger and transcript pointers in the
  retro input, so the next retro can name the failing check or tool.
  Evidence: record:cells/D-0.json, record:run.log

## Notes

- No ledger, transcript or finding data was available, so the evidence is cell records only. Entries are
  limited to what the KPIs show.
