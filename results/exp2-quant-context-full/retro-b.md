# Retro B: the method

Run for real: the step `jormungandr/experiment-retro-method` of the retro library, as a one-node graph, on a
Claude Code `sonnet` session (hosted, subscription), the retrospective role. Blind labels: baseline stays
`baseline`, `A` is `baseline-iq4nl`, `B` is `iq3-100k`, `C` is `iq3-256k`, `D` is `iq3-512k`; the session saw
only the labels. Its answer, as written, as lists:

## Proposals

- category `gate`, severity `high`, diagnostic `gate_saturation`: All 18 valid cells passed the gate, so it
  separated nothing between arms. Add a harder gate or graded acceptance criteria (e.g. first-pass
  correctness, finding quality) so that pass/fail varies. Test: at least some cells fail in the baseline or in
  some arm.
- category `power`, severity `high`, diagnostic `power`: With 3 repeats per arm against 6 baseline cells, the
  minimum detectable relative difference is about 0.62 for tokens_in, 0.73 for cost, 0.95 for turns and 1.32
  for active time. That is larger than any plausible effect, so 'inconclusive' is the expected outcome. Raise
  N to roughly 8-10 per arm, and state the effect size the operator cares about before the run. Test:
  min_detectable_relative falls below that size.
- category `noise`, severity `high`, diagnostic `noise_floor`: Baseline spread is large. Active time ranges
  from 10 to 38 minutes, and half-diff is 0.24-0.47 relative on most KPIs. Arm differences of the size seen
  (for example, medians halving) sit inside that range. Add baseline repeats, report medians with intervals,
  and consider a fixed-effort or fixed-seed control. Test: baseline range_rel is below the effect size
  claimed.
- category `weights`, severity `high`, diagnostic `weight_dominance`: The scores for C and D (1.099) come
  entirely from the compactions KPI (share 1.0), and A and B score 0. The ranking C, D, A, B therefore rests
  on one KPI. Spread the weights, or drop compactions as a scored KPI and use it only as a mechanism check.
  Test: the ranking holds when the weights are perturbed.
- category `confounds`, severity `medium`, diagnostic `confounding`: Arms C and D change both engine (context
  size) and weights, so their effect cannot be attributed to either. Add arms that change only the context
  (the baseline weights at 262144 and 524288), or the B weights at 102400. Test: the compaction and token
  differences are separable by layer.
- category `task-coverage`, severity `medium`, diagnostic `clear_share`: Only 0-2 KPIs per arm are clearly
  better (clear share 0-0.2), and the whole experiment uses one frozen task (slotbook/5). Compactions are
  probably a feature of this task's length. Add a second, longer-horizon task so that the context-size effect
  is tested where compaction matters. Test: results agree across tasks.
- category `judge-bias`, severity `low`, diagnostic `judge_overlap`: No judge is identified, so overlap cannot
  be assessed. Record the judge in the spec so that a future run can check whether it overlaps with an arm.
