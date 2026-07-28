---
name: skill-creator-skill
description: Create a new reusable Skill from a user's requirements. Use when the user asks to create or generate a new Skill.
---

# Skill Creator Skill

Decide whether a Skill is warranted, then create one only by separating the confirmed need from competing solution hypotheses, testing each hypothesis through an isolated candidate, and promoting only a candidate that meets the confirmed objective.

## Route from Observable State

Inspect `.skillcreator/<problem-name>/` and load only the reference for the current state. Do not preload later-stage instructions.

| Observable state | Read and execute |
| --- | --- |
| No task workspace exists | [00-task-workspace.md](references/00-task-workspace.md) |
| A sealed problem lacks `readiness.baseline_is_established: true`, `readiness.skill_need_is_resolved: true`, or their verified evidence | Treat it as a material legacy gap: explicitly reopen the problem, then read [01-problem-definition.md](references/01-problem-definition.md), [01a-problem-content-schema.md](references/01a-problem-content-schema.md), and [01b-baseline-reproduction.md](references/01b-baseline-reproduction.md) before further solution work |
| `skill-problem-content.yaml` is missing, draft, reopened, blocked, or awaiting confirmation | Read [01-problem-definition.md](references/01-problem-definition.md) and use [01a-problem-content-schema.md](references/01a-problem-content-schema.md) while editing the YAML; when the baseline or Skill-need decision is unresolved, also execute [01b-baseline-reproduction.md](references/01b-baseline-reproduction.md) |
| The problem is sealed with `skill_need.disposition: no-skill-needed` and no root result exists | [09-close-without-skill.md](references/09-close-without-skill.md) |
| The problem is sealed with `skill_need.disposition: proceed-to-solution` and no active solution exists | Read [02-solution-hypothesis.md](references/02-solution-hypothesis.md) and select from [02a-skill-template-catalog.md](references/02a-skill-template-catalog.md) |
| A solution is sealed and its candidate is missing or needs an implementation repair | Read [03-candidate-skill.md](references/03-candidate-skill.md) and resolve its template ID through [02a-skill-template-catalog.md](references/02a-skill-template-catalog.md) |
| The shared evaluation set is missing or must be corrected | [04-evaluation-set.md](references/04-evaluation-set.md) |
| A candidate and applicable evaluation cases are ready | [05-test-candidate.md](references/05-test-candidate.md) |
| A run failed or was inconclusive and its cause is not yet routed | [06-diagnose-and-iterate.md](references/06-diagnose-and-iterate.md) |
| A solution has reached a terminal verdict | [07-close-solution.md](references/07-close-solution.md) |
| One closed solution is accepted and must be promoted | [08-finalize-task.md](references/08-finalize-task.md) |

After executing a reference, inspect the resulting files again and route from their new observable state.

## Cross-Stage Invariants

- Keep problem content, solution hypotheses, candidate Skills, test evidence, and conclusions in their assigned files.
- Do not begin a solution before the problem is confirmed, sealed, and explicitly disposed to `proceed-to-solution`.
- Establish the no-Skill baseline before deciding whether intervention is warranted. Failure to reproduce is evidence to route, not automatic proof of either a real gap or a false claim.
- Do not build a candidate before its solution hypothesis is sealed.
- Do not edit sealed files silently; use the explicit revision or new-solution path.
- Bind every test result to the exact candidate snapshot or immutable revision it evaluated.
- Compare candidate behavior with a frozen baseline under materially equivalent conditions; do not treat difference alone as improvement.
- Evaluate observable actions and results, not private chain-of-thought.
- Do not edit the promoted root Skill independently of the accepted candidate.

## Completion Check

Complete through exactly one terminal path:

- `skill-created`: the root `result.yaml` selects one accepted solution and the promoted root `skill/` exactly matches its accepted candidate manifest.
- `no-skill-needed`: the root `result.yaml` records the confirmed no-Skill disposition, and no solution or promoted root `skill/` was created for that disposition.
