# Establish and Freeze the Baseline

Establish what the Agent does before any candidate Skill exists, then decide whether a Skill has enough expected value to justify intervention. Failure to reproduce is evidence to interpret, not an automatic blocker or proof that the user's concern is false.

## Ask for Reproducibility

Ask one focused group of questions:

- Is the problem repeatable, intermittent, or known only from a saved example?
- What exact request, input artifacts, relevant context, and environment produced it?
- Which observable part of the output or action demonstrates the failure?

Record the answer in `baseline_reproduction.reproducibility_claim` and preserve its source reference. Do not accept “the Agent usually does this” as sufficient evidence without an executable input or preserved input/output pair.

## Attempt a No-Skill Reproduction

When execution is safe and available:

1. Create the next `baseline/run-NNN/` directory from `assets/baseline-run.yaml`.
2. Use a fresh subagent or independent session with no candidate Skill loaded.
3. Provide the exact user request and normal task-local artifacts. Do not reveal the proposed solution, expected corrected answer, suspected cause, or later acceptance verdict.
4. Keep the model, tools, context, and environment representative of intended use and record material differences.
5. Preserve the complete output, observable actions, logs, and artifacts.
6. Ask the user to confirm whether the observed result actually exhibits the reported problem when that judgment is subjective or ambiguous.

Set the run outcome to `reproduced` only when the claimed failure is observably present and, where necessary, user-confirmed. For a reportedly repeatable or intermittent failure, choose a small bounded number of independent trials before seeing their results. If no failure appears, use `not-reproduced` and preserve the attempt count, conditions, outputs, and limitations; do not keep retrying until a desired failure appears.

## Accept a Reproducible Sample

Use `reproducible-sample` only when the user supplies an exact input or context together with the observed output or trace, and the pair is sufficiently complete to run as a later evaluation case. Preserve both under the run's `artifacts/`, set execution mode to `supplied-sample`, and record why a fresh execution was unavailable or unnecessary.

A description without the exact input/output evidence is not a reproducible sample. `inconclusive` and `blocked` do not establish a baseline. `not-reproduced` can establish what was observed under the tested conditions, but it does not establish that the reported behavior is impossible.

## Decide Whether a Skill Is Needed

After recording the baseline, classify the user need:

- `corrective`: the proposed Skill is intended to repair an observed behavior gap.
- `normative`: the user requires a durable behavior contract, policy, preference, or reusable operating method independently of whether the current Agent failed once.

Then set one disposition:

- `collect-more-evidence`: the environment mismatch, intermittency, missing artifact, ambiguous judgment, or weak coverage prevents a responsible decision. Keep the problem unsealed and name the evidence needed next.
- `proceed-to-solution`: a corrective gap is demonstrated, or a normative contract has user-confirmed standalone value or representative challenge evidence. State that value without proposing how the Skill will implement it.
- `no-skill-needed`: controlled baseline evidence shows no material gap, the current behavior already satisfies the requirement, and the user confirms that codifying it has no independent value.

Do not turn an unobserved corrective claim into a normative requirement without asking the user. Do not create synthetic failures merely to justify a Skill. A `no-skill-needed` conclusion completes the creation task successfully without a solution directory or promoted Skill.

## Record and Freeze

1. Add corresponding `failure`, `success`, `contrast`, or `boundary` items to `evidence.cases` whose `source_ref` points to the baseline run.
2. Record the evidence case IDs and artifact SHA-256 values in `baseline-run.yaml`.
3. Write `baseline-run.sha256`, verify it, and stop editing the accepted run.
4. Update the compact `baseline_reproduction` summary in `skill-problem-content.yaml` with the claim, accepted outcome, run paths and digests, evidence refs, and material limitations.
5. Set `readiness.baseline_is_established` to true for verified `reproduced`, `reproducible-sample`, or controlled `not-reproduced` evidence sufficient to support the stated limits.
6. Record `skill_need.basis`, disposition, and concise rationale. Set `readiness.skill_need_is_resolved` only for a user-confirmed `proceed-to-solution` or `no-skill-needed` decision.

If the disposition proceeds, later candidate tests must receive the same request and materially equivalent artifacts and must compare observable behavior against this frozen baseline. A normative candidate may satisfy comparison through required preservation when the baseline already behaved correctly. Do not give the baseline output or hidden user judgment to the test subagent unless a normal user would have supplied it.
