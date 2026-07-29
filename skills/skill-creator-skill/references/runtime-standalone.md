# Run Standalone

Use this mode when no active outer controller supplies an authoritative runtime carrier. Creator owns one lightweight document and the Skill files at the authorized target.

## Create or Resume the Runtime

Use `.skillcreator/<problem-name>/runtime.md` inside the working project unless the user names another task-scoped location. Normalize `<problem-name>` to a short lowercase hyphenated name. Resume an existing matching runtime instead of creating a second record.

Keep only sections that currently carry information:

```markdown
# Skill Creation Runtime: <problem name>

## Problem

- Objective and value: <observable outcome and why it matters>
- Applies to / excludes: <boundary>
- Baseline and evidence: <request, sample, run, or limitation>
- Desired behavior: <observable difference>
- Acceptance and protected behavior: <cases and criteria>
- Existing Skill target: <path or none>
- Decision: <valuable | not-valuable | uncertain>

## Current Hypothesis

- Core cause: <why the baseline misses the objective>
- Solution: <how the Skill should change Agent behavior>
- Lifecycle action: <create | patch | rewrite | split | merge>
- Template: <catalog ID>
- Additional information: <only when needed>

## Latest Observation

- Candidate identity: <Git revision or current working-tree identity>
- Observed behavior: <what happened>
- Comparison and verdict: <improved, preserved, regressed, or inconclusive>
- Route: <repair-candidate | switch-perspective | rollback-candidate | new-hypothesis | decompose | reopen-problem | fix-evaluation | fix-environment | accept>

## Next Action

<One executable continuation. Omit when terminal.>

## Outcome

<skill-created | skill-updated | no-skill-needed, evidence, and material limits. Omit until terminal.>
```

The headings are a writing aid, not a machine protocol. Omit unused optional lines. Expand a section with raw evidence links only when those links change a decision or are needed to reproduce a comparison. Do not add IDs, schema versions, timestamps, digests, manifests, status histories, empty metadata, or separate result files by default.

## Manage Candidate Versions

Create or edit the candidate directly at the authorized Skill target inside a Git workspace. Record the accepted baseline revision before modification. When a recoverable candidate checkpoint is useful and authorized, use Git identity rather than copying the Skill into a revision folder. Temporary checkpoint commits may be discarded or consolidated according to the repository's final-delivery policy; the final runtime needs only the identity that explains the latest observation or accepted result.

If the target is not under Git, do not invent a snapshot protocol. Ask for a versioned workspace when reversible iteration matters, or state the limitation when the user accepts non-versioned work.

## Update Discipline

- Confirm the Problem section before filling Current Hypothesis.
- Replace Current Hypothesis only after recording the decisive observation that closed the previous one.
- Replace Latest Observation after each meaningful comparison; preserve additional raw artifacts only when the next decision depends on them.
- Keep exactly one Next Action while unfinished.
- On completion, remove Next Action, write Outcome, validate the delivered Skill, and leave the accepted candidate at the authorized target. Do not copy it into a second “final” folder.
