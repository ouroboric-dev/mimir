# Method, version 1

The rules of the experiments recorded here. An experiment's `experiment.yaml` names the `method_version` it was run
under. Two experiments of one task and version with different method versions are not comparable (`NOT COMPARABLE` in
`scripts/check-results.sh`); a change to these rules is a new method version, and a new file.

## The rules

1. **Cells and arms.** A cell is one run of one arm on the frozen task. An arm is a candidate: its weights, engine,
   harness and reasoning, each hashed. The baseline has at least 6 cells (they double as the calibration of the noise
   floor) and every other arm at least 3. A fast experiment has one cell for each arm and its verdicts are marked
   `screening:`.
2. **Order.** The cells run in a seeded block order, so no arm always runs first or last.
3. **Quality is a gate.** A cell passes the gate or it does not. The pass rate is scored. A cell that cannot run for a
   reason of the infrastructure (out of memory, server unreachable, check unavailable) is `invalid`, is run once more
   and is never counted as a failure. A candidate that does not fit is reported, not scored.
4. **The score.** For each KPI that is not zero in the baseline, `d = ln(median arm / median baseline)`, with a count
   smoothed by plus one; the score is `- sum(weight * sign * d)`. A positive score is better than the baseline. The
   weights are the operator's, in a file that is not committed; its sha256 is in `experiment.yaml` before the first
   cell runs.
5. **Clear or inconclusive.** A KPI is clear only when every cell of the arm is better than every cell of the baseline,
   or every one is worse. An inconclusive KPI counts at zero and the report says so; it is never evidence of equality.
6. **Close enough.** An arm is close enough to the baseline when no quality KPI (pass rate, attempts, harness repairs)
   is clear-worse. It wins on speed or context KPIs only where they are clear-better as well.
7. **Reuse.** Baseline cells of an earlier experiment are reused only when the comparability key is equal (task,
   version, layer hashes, build, lab graph, prompts, reviewer, method) and the operator said yes.
8. **Records are new files.** Everything under `results/<id>/` and `loop-tasks/<task>/<version>/` is written by
   `experiment-record.py` and never changed afterwards. `results/INDEX.md` is derived. A mistake is corrected by a new
   experiment that names the old one.
9. **Nothing here names an operator.** No login, home folder or personal setting.
10. **Diagnostics are computed.** Noise floor, power, gate saturation, order effects, weight dominance, judge overlap and
    confounding are in `diagnostics.json`; the retrospective reads them and does not invent them.
