# Setup notes of exp2-quant-context-full

## Roles

Implementer: a local model through OpenCode. Reviewers (spec compliance, simplicity, quality): Claude Code
`sonnet`, hosted, on a
subscription. The experiment is not fully local, and the reviewer is a constant across the arms. The planner
and the other
upstream steps are replayed from the freeze: a real Claude Code planner wrote them once, when the source run
was made, and they
are scripted afterwards. The retrospectives ran on Claude Code `sonnet` too. No role ran on OpenRouter.

## The arms

`baseline-iq4nl` is the table-effect arm: it differs from `baseline` in the weights layer's n-gram table only
(the original
11.5 GB IQ4_NL table against the shared Q8_0 table); the report labels the layer `weights`, which here means
`weights/table`.
The other four arms share one Q8_0 table (same sha256). `iq3-256k` and `iq3-512k` differ from the baseline in
the engine
layer (context) and the weights layer, so they are confounded (the diagnostics say so). Speculative decoding
(`draft-mtp`) is on in all arms.

## The frozen task

`slotbook/5` version 1: the project of `slotbook` version 1, with `slotbook-T001` to `slotbook-T004` landed
once by the baseline
model (setup, not a cell). Setup: T001, T002 and T003 landed in one attempt each; T004 in two. The frozen
folder was made three
times before this one worked; each earlier try failed for a fault of the old plan against today's realms, not
of the model: (1) the
realm versions the spec pinned (0.1.0) are not the store's (0.2.0): fixed with `--realms`; (2) T004 gave up
twice, because the
plan's contract had no `info.description`, which the realm's contract check requires: fixed with `--describe-
contracts`; (3) T004
was blocked by the pointer-contract gate because the plan's contract removes `GET /api/healthz`, and later
because `oasdiff` was not
on the host's PATH: the template's route is kept in the contracts, and `oasdiff` 1.33.0 was installed. The
plan's contracts are
therefore not the planner's text exactly. No setup task was landed by hand.

## Invalid cells and aborted starts

No cell of the record is invalid, and none was rerun. One start of the run was aborted before any cell was
written: the first
cell stopped at the hard approval point `budget-cap`, because the budget of the run counts the setup's turns
and the cap was 600; it
was killed, its folder kept apart, and the run restarted from nothing with higher caps (per run 2,500 turns
and 20,000,000
tokens). The caps are the experiment's, and the model is local.

## Peak prompt of the implementer's sessions

The most tokens of a prompt (input and cache) that any `step_finish` of an implementer transcript of the cell
reports, and its share of the window of the arm.

| cell | arm | peak tokens | share of the window | steps |
| --- | --- | --- | --- | --- |
| baseline-0 | baseline | 73458 | 0.717 | 88 |
| baseline-1 | baseline | 70903 | 0.692 | 89 |
| baseline-2 | baseline | 70496 | 0.688 | 128 |
| baseline-3 | baseline | 70333 | 0.687 | 74 |
| baseline-4 | baseline | 70201 | 0.686 | 44 |
| baseline-5 | baseline | 70322 | 0.687 | 139 |
| baseline-iq4nl-0 | baseline-iq4nl | 56834 | 0.555 | 26 |
| baseline-iq4nl-1 | baseline-iq4nl | 70492 | 0.688 | 71 |
| baseline-iq4nl-2 | baseline-iq4nl | 69070 | 0.675 | 24 |
| iq3-100k-0 | iq3-100k | 70960 | 0.693 | 52 |
| iq3-100k-1 | iq3-100k | 68414 | 0.668 | 48 |
| iq3-100k-2 | iq3-100k | 70193 | 0.685 | 100 |
| iq3-256k-0 | iq3-256k | 113650 | 0.434 | 42 |
| iq3-256k-1 | iq3-256k | 67267 | 0.257 | 57 |
| iq3-256k-2 | iq3-256k | 142638 | 0.544 | 67 |
| iq3-512k-0 | iq3-512k | 146779 | 0.28 | 127 |
| iq3-512k-1 | iq3-512k | 157657 | 0.301 | 65 |
| iq3-512k-2 | iq3-512k | 71641 | 0.137 | 36 |
