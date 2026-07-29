---
name: skill-creator-skill
description: Use when the user asks to create or iterate a reusable Skill or Skill group.
---

# Skill Creator

Create a Skill only for a confirmed reusable need. Iterate an existing Skill only against an evidenced problem or selected improvement direction. Preserve the root objective, compare against the pre-change baseline, and keep only changes that improve the whole result without damaging protected behavior.

## Select the Runtime

Select one runtime before route work begins.

- When an active outer workflow supplies authoritative artifacts and policies, read [runtime-sdd.md](references/runtime-sdd.md).
- Otherwise read [runtime-standalone.md](references/runtime-standalone.md).

Repository files or stale task artifacts do not prove that a controller is active. Do not load both runtime references. The selected runtime owns persistence and version policy; the routes below own lifecycle meaning.

## Choose One Task Route

| User intent | Route |
|---|---|
| Build a reusable Skill or Skill group where no accepted target currently exists | [Create](references/routes/create.md) |
| Diagnose or improve an existing Skill or Skill group, including possible split or merge | [Iterate](references/routes/iterate.md) |

These are the only public task routes. Once selected, load that route and only the supporting references it requests. Do not treat an internal analysis perspective as another entry route.

## Shared Invariants

- Keep the problem, baseline, hypothesis, candidate, evaluation evidence, and verdict conceptually distinct even when the runtime stores them together.
- Treat a user-observed problem separately from a proposed cause. Confirm causal relevance before mutating for that cause.
- Evaluate observable actions and results, not private chain-of-thought. Compare materially equivalent baseline and candidate conditions.
- Use Git or the active controller's version identity for candidate history. Do not copy complete Skill trees merely to represent revisions.
- Preserve raw examples, outputs, diffs, and traces only when they materially support a decision.
- Only complete with `skill-created`, `skill-updated`, or `no-skill-needed` through the selected runtime's completion path.
