# Experiment exp2-quant-context-full

- mode: full; method version 1; seed 20261218
- task: slotbook/5 (version 1); baseline: baseline
- weights: sha256 423d10bcf133
- ygg_build: eabcd7ec527fc84a

## Arms

| arm | differs from the baseline in | weights | context | cells |
| --- | --- | --- | --- | --- |
| baseline | - | UD-IQ4_XS (9b6fb7e3) | 102400 | 6 |
| baseline-iq4nl | weights | UD-IQ4_XS (705e5991) | 102400 | 3 |
| iq3-100k | weights | IQ3_XXS (febe0462) | 102400 | 3 |
| iq3-256k | engine, weights | IQ3_XXS (febe0462) | 262144 | 3 |
| iq3-512k | engine, weights | IQ3_XXS (febe0462) | 524288 | 3 |

## Results

| arm | valid cells | invalid | pass rate | unreliable | verdict | score | wins |
| --- | --- | --- | --- | --- | --- | --- | --- |
| baseline (baseline) | 6 | 0 | 100% | - | - | - | - |
| baseline-iq4nl | 3 | 0 | 100% | no | inconclusive | 0 (score) | - |
| iq3-100k | 3 | 0 | 100% | no | inconclusive | 0 (score) | - |
| iq3-256k | 3 | 0 | 100% | no | inconclusive | 1.099 (score) | compactions |
| iq3-512k | 3 | 0 | 100% | no | inconclusive | 1.099 (score) | compactions |

## KPIs

Median, then each passing cell's value, then the label against the baseline.

| KPI | baseline (baseline) | baseline-iq4nl | iq3-100k | iq3-256k | iq3-512k |
| --- | --- | --- | --- | --- | --- |
| active_time_min | 21.21 (20.91, 21.68, 21.21, 15.23, 10.1, 37.95) | 10.26 (9.14, 20.83, 10.26) inconclusive | 20.05 (20.05, 11.62, 20.9) inconclusive | 13.57 (13.57, 12.37, 17.74) inconclusive | 32.08 (38.39, 32.08, 16.73) inconclusive |
| turns | 102 (99, 102, 142, 78, 49, 144) | 32 (32, 83, 31) inconclusive | 56 (56, 53, 104) inconclusive | 64 (49, 64, 73) inconclusive | 71 (142, 71, 42) inconclusive |
| tokens_in | 4.365e+05 (4.365e+05, 4.416e+05, 4.6e+05, 2.999e+05, 1.951e+05, 4.167e+05) | 1.162e+05 (1.035e+05, 4.555e+05, 1.162e+05) inconclusive | 3.064e+05 (3.064e+05, 2.076e+05, 3.256e+05) inconclusive | 1.599e+05 (1.185e+05, 1.599e+05, 1.874e+05) clear-better | 1.504e+05 (3.38e+05, 1.504e+05, 1.29e+05) inconclusive |
| tokens_out | 1.162e+05 (9.892e+04, 1.162e+05, 1.301e+05, 8.417e+04, 4.729e+04, 1.461e+05) | 3.782e+04 (2.642e+04, 1.197e+05, 3.782e+04) inconclusive | 1.111e+05 (1.148e+05, 6.385e+04, 1.111e+05) inconclusive | 7.743e+04 (7.743e+04, 7.022e+04, 9.57e+04) inconclusive | 1.13e+05 (1.317e+05, 1.13e+05, 3.483e+04) inconclusive |
| cost_usd | 1.373 (1.373, 1.454, 1.581, 0.8446, 0.6253, 1.236) | 0.5514 (0.4779, 1.453, 0.5514) inconclusive | 0.8654 (0.8654, 0.7141, 0.9358) inconclusive | 0.7331 (0.7331, 0.7113, 0.9448) inconclusive | 0.968 (1.724, 0.968, 0.5644) inconclusive |
| attempts | 2 (2, 2, 2, 1, 1, 3) | 1 (1, 2, 1) inconclusive | 1 (1, 1, 2) inconclusive | 1 (1, 2, 1) inconclusive | 1 (2, 1, 1) inconclusive |
| first_pass | 0 (0, 0, 0, 1, 1, 0) | 1 (1, 0, 1) inconclusive | 1 (1, 1, 0) inconclusive | 1 (1, 0, 1) inconclusive | 1 (0, 1, 1) inconclusive |
| findings_per_attempt | 1.5 (1, 2, 1.5, 0.6667) | 1.5 (1, 2) inconclusive | - | 1 (1, 0.5, 1) inconclusive | 1.5 (2, 1) inconclusive |
| harness_repairs | 1 (0, 1, 1, 1, 0, 0) | 0 (0, 0, 0) inconclusive | 0 (1, 0, 0) inconclusive | 0 (0, 0, 1) inconclusive | 1 (1, 1, 0) inconclusive |
| compactions | 2 (2, 2, 2, 2, 1, 3) | 0 (0, 2, 0) inconclusive | 2 (2, 1, 2) inconclusive | 0 (0, 0, 0) clear-better | 0 (0, 0, 0) clear-better |

## Cells

| arm | repeat | class | reason |
| --- | --- | --- | --- |
| baseline | 0 | pass | - |
| baseline | 1 | pass | - |
| baseline | 2 | pass | - |
| baseline | 3 | pass | - |
| baseline | 4 | pass | - |
| baseline | 5 | pass | - |
| baseline-iq4nl | 0 | pass | - |
| baseline-iq4nl | 1 | pass | - |
| baseline-iq4nl | 2 | pass | - |
| iq3-100k | 0 | pass | - |
| iq3-100k | 1 | pass | - |
| iq3-100k | 2 | pass | - |
| iq3-256k | 0 | pass | - |
| iq3-256k | 1 | pass | - |
| iq3-256k | 2 | pass | - |
| iq3-512k | 0 | pass | - |
| iq3-512k | 1 | pass | - |
| iq3-512k | 2 | pass | - |

## Notes

- 0 invalid cell(s)
