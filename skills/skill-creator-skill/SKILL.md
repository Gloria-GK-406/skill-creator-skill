---
name: skill-creator-skill
description: Use when the user asks to create or modify a reusable Skill.
---

# Skill Creator Skill

Create or change a Skill only when a confirmed reusable need warrants it. Separate the problem from the proposed solution, compare candidate behavior with the pre-change baseline, and keep only changes that improve the confirmed objective without damaging protected behavior.

## Select the Runtime Environment

Select the runtime before writing Creator state.

- When an outer workflow is actively governing the current task and supplies or establishes authoritative runtime artifacts and policies, read and follow [runtime-sdd.md](references/runtime-sdd.md).
- Otherwise read and follow [runtime-standalone.md](references/runtime-standalone.md).

Repository directories, installed Skills, or stale task files do not by themselves prove that a controller is active. Do not load both runtime files preemptively. The selected runtime owns how shared lifecycle information is persisted; the lifecycle below owns what the information means.

## Route by Semantic State

Inspect the selected runtime carrier, then read only the reference needed for the next action.

| Current state | Read and execute |
| --- | --- |
| The problem, baseline, or need for a Skill is not confirmed | [01-problem-definition.md](references/01-problem-definition.md), including [01b-baseline-reproduction.md](references/01b-baseline-reproduction.md) when baseline evidence is unresolved |
| Evidence shows no new or changed Skill is warranted | [09-close-without-skill.md](references/09-close-without-skill.md) |
| The confirmed problem has no active solution hypothesis | [02-solution-hypothesis.md](references/02-solution-hypothesis.md), using [02a-skill-template-catalog.md](references/02a-skill-template-catalog.md) |
| A single-Skill hypothesis needs a candidate or bounded repair | [03-candidate-skill.md](references/03-candidate-skill.md) |
| A confirmed composite hypothesis needs a coordinator or component candidate | [03a-composite-candidate.md](references/03a-composite-candidate.md) |
| Evaluation coverage is missing or defective | [04-evaluation-set.md](references/04-evaluation-set.md), plus [04a-composite-evaluation.md](references/04a-composite-evaluation.md) for composite diagnostics |
| A candidate and applicable cases are ready | [05-test-candidate.md](references/05-test-candidate.md) |
| A run failed or is inconclusive | [06-diagnose-and-iterate.md](references/06-diagnose-and-iterate.md) |
| A solution hypothesis reached a terminal verdict | [07-close-solution.md](references/07-close-solution.md) |
| One candidate is accepted | [08-finalize-task.md](references/08-finalize-task.md) |

After each action, update only the selected runtime carrier and route again from the resulting semantic state.

## Shared Invariants

- Confirm the problem and establish a representative baseline before proposing a solution. For creation, the baseline uses no candidate Skill. For modification, it uses the exact current Skill.
- Treat failure to reproduce as bounded evidence, not automatic proof that the concern is false. A user-confirmed reusable rule may justify a normative Skill even when a corrective failure is not reproduced.
- Keep the current problem, solution hypothesis, candidate implementation, evaluation evidence, and verdict conceptually separate even when the runtime stores them in one document.
- Do not change the core solution hypothesis merely to repair a small candidate implementation defect. Do not keep patching the candidate when evidence contradicts the core hypothesis.
- Use Git or the active controller's version identity for candidate history. Do not copy complete Skill trees merely to represent revisions.
- Evaluate observable actions and results, not private chain-of-thought. Compare materially equivalent baseline and candidate conditions.
- Treat component and interface checks as diagnostics. Only the root evaluation decides whether a composite Skill satisfies the user objective.
- Split a component only when it has an independently callable responsibility, input/output boundary, acceptance boundary, and credible reuse or separate-evolution value. Stage count and file length are not sufficient evidence.
- Preserve raw examples, outputs, diffs, or traces only when they materially support a decision. Do not create checksum, manifest, compatibility, or lifecycle machinery without a current machine consumer or expensive migration boundary.

## Completion

Complete through one outcome:

- `skill-created` or `skill-updated`: the accepted candidate is the delivered Skill, passes structural validation, and has evidence against the confirmed root evaluation.
- `no-skill-needed`: controlled evidence and user intent show that a new or changed Skill has no demonstrated incremental value.

Use the selected runtime's completion path. Hosted mode hands the outcome back to its controller. Standalone mode records it in the minimal runtime and leaves the accepted Skill at its authorized target.
