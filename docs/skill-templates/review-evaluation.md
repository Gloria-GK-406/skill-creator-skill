# 审核与评估型模板

适用于代码审查、规范检查、方案评估、交付物验收或合规审核。默认只读，并要求每条发现都能回到证据和基线。

```markdown
---
name: {review-skill-name}
description: {State what this skill reviews, the baseline or rubric it uses, and when an independent verdict is required.}
---

# {Skill Title}

Review {target} against {baseline} and return an evidence-backed verdict.

## Authority and Scope

- Review target: {artifact, diff, system state, or deliverable}.
- Baseline: {requirements, contract, specification, rubric, or accepted behavior}.
- Default authority: read-only. Do not fix findings unless the user separately requests implementation.
- Exclude: {out-of-scope areas and pre-existing conditions}.

## Establish the Review Set

1. Resolve the exact target and version.
2. Read the governing baseline completely enough to evaluate it.
3. Identify changed, risk-sensitive, and dependency-affected areas.
4. Note missing evidence that limits the verdict.

## Rubric

Evaluate at least:

- Correctness: {expected behavior or factual accuracy}.
- Completeness: {required cases and deliverables}.
- Safety and integrity: {data, permissions, reversibility, or compliance}.
- Maintainability: {clarity, duplication, coupling, or operability}.
- Verification: {tests, checks, provenance, or inspection evidence}.

Tailor or remove dimensions that do not apply.

## Evidence Collection

- Inspect primary artifacts rather than relying on summaries.
- Reproduce or test material claims when safe and proportionate.
- Trace each finding to a specific location, behavior, or missing requirement.
- Distinguish confirmed defects, risks, questions, and optional improvements.

## Finding Threshold

Report a finding only when it is actionable and supported by evidence. Assign severity from impact, likelihood, reach, and recoverability. Do not inflate style preferences into correctness failures.

Each finding must include:

- concise title and severity;
- evidence and exact location;
- consequence or violated baseline;
- the condition under which it occurs;
- a bounded remediation direction.

## Verdict

Return one of: `{pass}`, `{pass with non-blocking findings}`, `{fail}`, or `{unable to verify}`.

Explain which evidence determines the verdict. If there are no findings, say so and identify any untested or unavailable evidence rather than inventing concerns.

## Completion Check

Confirm that the review covered the agreed scope, every finding is independently understandable, severities are consistent, and the verdict follows the rubric rather than the reviewer's preference.
```

领域基线和严重度示例适合放入 `references/`。实现修复与独立复审应保留清晰边界，以免审核者验证自己的假设。
