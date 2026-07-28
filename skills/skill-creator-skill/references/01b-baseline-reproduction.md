# Establish and Freeze the Baseline

Establish what happens before the candidate change, then decide whether intervention has demonstrated value. For creation this is the no-Skill behavior. For modification it is the behavior of the exact existing Skill snapshot. Failure to reproduce is evidence with limited scope, not proof that the user's concern is false.

## Establish the Source

Ask whether the issue is repeatable, intermittent, or known only from a preserved sample. Obtain the smallest exact request, input artifacts, relevant context, and observable claimed failure. Record this as `source.claim`, `source.user_ref`, and `case` in the next `baseline/run-NNN/baseline-run.yaml`.

A general complaint is not reproducible evidence. A supplied sample qualifies only when its input and output or trace are complete enough to become a later evaluation case.

## Run Without a Candidate

When safe and available:

1. Create the next run from `assets/baseline-run.yaml`.
2. For creation, use a fresh subagent or independent session without a candidate Skill and keep `execution.skill_loaded: false`.
3. For modification, copy every regular file from each `existing_skills` root under `artifacts/existing-skills/`, bind those files by SHA-256 in `observation.artifacts`, execute with that frozen Skill state, and set `execution.skill_loaded: true`.
4. Provide the exact request and normal task-local artifacts without suspected causes, expected corrections, or later verdicts.
5. Keep model, tools, and material conditions representative; record differences in `execution.conditions`.
6. Preserve each request, input, output, log, or trace under `artifacts/` and bind it in `observation.artifacts` by path and SHA-256.
7. When judgment is subjective or ambiguous, obtain and preserve the user's judgment reference.

Choose a small trial count before seeing results. Do not keep sampling until a desired failure appears.

Set `outcome` to:

- `reproduced` when the claimed failure is observed and, when needed, user-confirmed;
- `reproducible-sample` for a complete supplied input/output pair;
- `not-reproduced` after a controlled attempt that did not show the failure;
- `inconclusive` or `blocked` when the attempt cannot support a decision.

Set `status: sealed`, write `baseline-run.sha256`, and stop editing the accepted run.

## Decide Whether to Proceed

Update the problem's compact `baseline` with the claim, status, digest-bound run refs, corresponding `case-*` evidence refs, and material limits. Then classify `skill_decision.basis`:

- `corrective`: repair a demonstrated behavior gap;
- `normative`: preserve a user-confirmed reusable contract or policy even if the controlled baseline already behaves correctly.

Choose one disposition:

- `collect-more-evidence` when missing artifacts, environment mismatch, intermittency, or ambiguous judgment prevents a responsible decision;
- `proceed-to-solution` when a corrective gap is demonstrated, or a normative contract has confirmed standalone value or representative challenge evidence;
- `no-skill-needed` when controlled evidence already satisfies the requirement and the user confirms that a new Skill or change has no independent value.

Do not silently convert an unobserved corrective claim into a normative requirement or invent a failure to justify intervention. The validator derives whether the baseline and decision are ready; do not add readiness fields.

Later candidate tests must use materially equivalent requests and artifacts and compare against these frozen runs. If equivalence is impossible, report the comparison as `incomparable`.
