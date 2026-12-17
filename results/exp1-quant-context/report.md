# Experiment exp1-quant-context

- mode: fast; method version 1; seed 20261217
- task: slotbook (version 1); baseline: baseline
- weights: sha256 423d10bcf133
- ygg_build: e4915901a00ded47

## Arms

| arm | differs from the baseline in | weights | context | cells |
| --- | --- | --- | --- | --- |
| baseline | - | UD-IQ4_XS (705e5991) | 102400 | 1 |
| iq3-100k | weights | IQ3_XXS (febe0462) | 102400 | 1 |
| iq3-256k | engine, weights | IQ3_XXS (febe0462) | 262144 | 1 |
| iq3-512k | engine, weights | IQ3_XXS (febe0462) | 524288 | 1 |

## Results

| arm | valid cells | invalid | pass rate | unreliable | verdict | score | wins |
| --- | --- | --- | --- | --- | --- | --- | --- |
| baseline (baseline) | 1 | 0 | 100% | - | - | - | - |
| iq3-100k | 1 | 0 | 100% | no | screening: promising | 0.1896 (indicative) | active_time_min |
| iq3-256k | 1 | 0 | 100% | no | screening: promising | 0.1641 (indicative) | active_time_min |
| iq3-512k | 1 | 0 | 100% | no | screening: worse | -4.903 (indicative) | - |

## KPIs

Median, then each passing cell's value, then the label against the baseline.

| KPI | baseline (baseline) | iq3-100k | iq3-256k | iq3-512k |
| --- | --- | --- | --- | --- |
| active_time_min | 8.754 (8.754) | 7.466 (7.466) better | 8.288 (8.288) better | 15.4 (15.4) worse |
| turns | 23 (23) | 31 (31) worse | 23 (23) same | 65 (65) worse |
| tokens_in | 9.983e+04 (9.983e+04) | 6.473e+04 (6.473e+04) better | 1.01e+05 (1.01e+05) worse | 2.048e+05 (2.048e+05) worse |
| tokens_out | 4.652e+04 (4.652e+04) | 3.788e+04 (3.788e+04) better | 4.004e+04 (4.004e+04) better | 6.582e+04 (6.582e+04) worse |
| cost_usd | 0.4321 (0.4321) | 0.3994 (0.3994) better | 0.4367 (0.4367) worse | 0.8925 (0.8925) worse |
| attempts | 1 (1) | 1 (1) same | 1 (1) same | 2 (2) worse |
| first_pass | 1 (1) | 1 (1) same | 1 (1) same | 0 (0) worse |
| findings_per_attempt | - | - (1) left out | - (2) left out | - (2) left out |
| harness_repairs | 0 (0) | 0 (0) same | 0 (0) same | 0 (0) same |

## Cells

| arm | repeat | class | reason |
| --- | --- | --- | --- |
| baseline | 0 | pass | - |
| iq3-100k | 0 | pass | - |
| iq3-256k | 0 | pass | - |
| iq3-512k | 0 | pass | - |

## Notes

- 0 invalid cell(s)
