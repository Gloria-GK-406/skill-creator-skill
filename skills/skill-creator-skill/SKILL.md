---
name: skill-creator-skill
description: Create a new reusable Skill from a user's requirements. Use when the user asks to create or generate a new Skill.
---

# Skill Creator Skill

Create a Skill by separating the confirmed problem from competing solution hypotheses, testing each hypothesis through an isolated candidate, and promoting only a candidate that meets the confirmed objective.

## Route from Observable State

Inspect `.skillcreator/<problem-name>/` and load only the reference for the current state. Do not preload later-stage instructions.

| Observable state | Read and execute |
| --- | --- |
| No task workspace exists | [00-task-workspace.md](references/00-task-workspace.md) |
| `skill-problem-content.yaml` is missing, draft, reopened, blocked, or awaiting confirmation | Read [01-problem-definition.md](references/01-problem-definition.md) and use [01a-problem-content-schema.md](references/01a-problem-content-schema.md) while editing the YAML |
| The problem is sealed and no active solution exists | [02-solution-hypothesis.md](references/02-solution-hypothesis.md) |
| A solution is sealed and its candidate is missing or needs an implementation repair | [03-candidate-skill.md](references/03-candidate-skill.md) |
| The shared evaluation set is missing or must be corrected | [04-evaluation-set.md](references/04-evaluation-set.md) |
| A candidate and applicable evaluation cases are ready | [05-test-candidate.md](references/05-test-candidate.md) |
| A run failed or was inconclusive and its cause is not yet routed | [06-diagnose-and-iterate.md](references/06-diagnose-and-iterate.md) |
| A solution has reached a terminal verdict | [07-close-solution.md](references/07-close-solution.md) |
| One closed solution is accepted and must be promoted | [08-finalize-task.md](references/08-finalize-task.md) |

After executing a reference, inspect the resulting files again and route from their new observable state.

## Cross-Stage Invariants

- Keep problem content, solution hypotheses, candidate Skills, test evidence, and conclusions in their assigned files.
- Do not begin a solution before the problem is confirmed and sealed.
- Do not build a candidate before its solution hypothesis is sealed.
- Do not edit sealed files silently; use the explicit revision or new-solution path.
- Bind every test result to the exact candidate snapshot or immutable revision it evaluated.
- Evaluate observable actions and results, not private chain-of-thought.
- Do not edit the promoted root Skill independently of the accepted candidate.

## Completion Check

Complete only when the root `result.yaml` selects one accepted solution and the promoted root `skill/` exactly matches that solution's accepted candidate manifest.
