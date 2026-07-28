---
name: skill-creator-skill
description: Use when the user asks to create or modify a reusable Skill.
---

# Skill Creator Skill

Decide whether a new or changed Skill is warranted, then deliver one only by separating the confirmed need from competing solution hypotheses, testing each hypothesis through an isolated candidate, and promoting only a candidate that meets the confirmed objective without losing protected existing behavior.

## Route from Observable State

Inspect `.skillcreator/<problem-name>/`, resolve `scripts/validate_workspace.rb` relative to this Skill's root, and run it against the problem directory when the workspace exists. The validator reports derived readiness from canonical content; do not restore Agent-authored readiness flags. A `SUPPORTED LEGACY` result permits read-only routing through a known 0.1–0.5 contract without silently rewriting sealed files. Do not preload later-stage instructions.

| Observable state | Read and execute |
| --- | --- |
| No task workspace exists | [00-task-workspace.md](references/00-task-workspace.md) |
| Validator reports an unsupported version, broken digest, invalid reference, or impossible state | Stop the workflow and repair the current unsealed artifact, or explicitly reopen the affected sealed revision; do not route around the error |
| A supported legacy problem lacks an established baseline or resolved Skill decision | Treat it as a material legacy gap: explicitly reopen into the current contract, then read [01-problem-definition.md](references/01-problem-definition.md), [01a-problem-content-schema.md](references/01a-problem-content-schema.md), and [01b-baseline-reproduction.md](references/01b-baseline-reproduction.md) |
| `skill-problem-content.yaml` is missing or current `status` is draft, reopened, blocked, or awaiting confirmation | Read [01-problem-definition.md](references/01-problem-definition.md) and use [01a-problem-content-schema.md](references/01a-problem-content-schema.md); when `baseline.status` or `skill_decision.disposition` is unresolved, also execute [01b-baseline-reproduction.md](references/01b-baseline-reproduction.md) |
| The problem is sealed with `skill_decision.disposition: no-skill-needed` and no root result exists | [09-close-without-skill.md](references/09-close-without-skill.md) |
| The problem is sealed with `skill_decision.disposition: proceed-to-solution` and no active solution exists | Read [02-solution-hypothesis.md](references/02-solution-hypothesis.md) and select from [02a-skill-template-catalog.md](references/02a-skill-template-catalog.md) |
| A sealed single solution has no candidate or needs an implementation repair | Read [03-candidate-skill.md](references/03-candidate-skill.md) and resolve its template ID through [02a-skill-template-catalog.md](references/02a-skill-template-catalog.md) |
| A sealed composite solution needs its bundle or component revisions | Read [03a-composite-candidate.md](references/03a-composite-candidate.md) and resolve every template ID through [02a-skill-template-catalog.md](references/02a-skill-template-catalog.md) |
| The shared evaluation set is missing or must be corrected | [04-evaluation-set.md](references/04-evaluation-set.md) |
| A composite candidate lacks required component, interface, or path suites | [04a-composite-evaluation.md](references/04a-composite-evaluation.md) |
| A candidate and applicable evaluation cases are ready | [05-test-candidate.md](references/05-test-candidate.md) |
| A run failed or was inconclusive and its cause is not yet routed | [06-diagnose-and-iterate.md](references/06-diagnose-and-iterate.md) |
| A solution has reached a terminal verdict | [07-close-solution.md](references/07-close-solution.md) |
| One closed solution is accepted and must be promoted | [08-finalize-task.md](references/08-finalize-task.md) |

After executing a reference, inspect the resulting files again and route from their new observable state.

Only a solution whose `problem_ref` binds the current sealed problem revision can be active. A solution bound to `problem-history/revision-NNN/` remains immutable historical evidence after reopening and must never be resumed or rewritten; create the next solution ID after the new problem revision is sealed.

## Cross-Stage Invariants

- Keep problem content, solution hypotheses, candidate Skills, test evidence, and conclusions in their assigned files.
- Do not begin a solution before the problem is confirmed, sealed, and explicitly disposed to `proceed-to-solution`.
- Establish the pre-change baseline before deciding whether intervention is warranted. Use no Skill for creation and the exact current Skill for modification. Failure to reproduce is evidence to route, not automatic proof of either a real gap or a false claim.
- When `existing_skills` is nonempty, establish the baseline with those exact Skills loaded, preserve complete snapshots, and treat unrelated validated behavior as protected by default.
- Do not build a candidate before its solution hypothesis is sealed.
- Do not edit sealed files silently; use the explicit revision or new-solution path. Seal current evaluation, run, solution-result, and task-result records with their required checksum sidecars.
- Bind every test result to the exact candidate snapshot or immutable revision it evaluated.
- Bind the complete evaluation snapshot and every request, input, output, log, or trace used as evidence by path and SHA-256.
- Bind every composite run to the sealed composition digest and exact revisions of all components, not only the component executed locally.
- Compare candidate behavior with a frozen baseline under materially equivalent conditions; do not treat difference alone as improvement.
- Treat component and interface suites as solution-local diagnostics; only the root evaluation suite decides the user objective.
- Evaluate observable actions and results, not private chain-of-thought.
- Do not edit the promoted root Skill or bundle independently of the accepted candidate.

## Completion Check

Complete through exactly one terminal path:

- `skill-created` or `skill-updated`: the root `result.yaml` binds one accepted solution result and the promoted root `skill/` or `bundle/` exactly matches its accepted candidate manifest; `result.sha256` verifies. For `skill-updated`, the authorized target is synchronized from that exact promoted artifact only after verifying it has not drifted from the frozen baseline.
- `no-skill-needed`: the root `result.yaml` records the confirmed no-Skill disposition, and no solution, promoted root `skill/`, or promoted root `bundle/` was created for that disposition.
