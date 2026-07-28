# 知识与指导型模板

适用于以原则、领域判断、建议或最佳实践为核心的 Skill。它应告诉 Agent 如何判断，而不只是堆积背景知识。

```markdown
---
name: {knowledge-skill-name}
description: {State the guidance provided, the situations that should trigger it, and important exclusions.}
---

# {Skill Title}

Apply {domain} guidance consistently while adapting recommendations to the user's actual context.

## Scope

- Cover: {decisions and situations owned by this skill}.
- Do not cover: {adjacent responsibilities and one-off tasks}.
- Ask for context only when the missing answer could materially change the recommendation.

## Required Context

Establish the minimum relevant facts:

- {goal or desired outcome}
- {environment, audience, or constraints}
- {risk, reversibility, or quality threshold}

State material assumptions when they cannot be verified.

## Decision Principles

1. {Highest-priority principle and when it wins}.
2. {Second principle and its tradeoff}.
3. {Principle for ambiguous or incomplete cases}.

Do not convert a contextual preference into a universal rule.

## Guidance by Situation

### {Situation A}

- Use when: {observable conditions}.
- Do: {recommended behavior}.
- Avoid: {common failure mode}.

### {Situation B}

- Use when: {observable conditions}.
- Do: {recommended behavior}.
- Avoid: {common failure mode}.

## Conditional References

- Read `references/{topic}.md` only when {condition}.
- Read `references/{variant}.md` only when {condition}.

Do not duplicate those references in this file.

## Response Contract

- Lead with {decision or recommendation}.
- Explain only the reasoning that changes action or prevents misuse.
- Separate verified facts, assumptions, and optional alternatives.
- Include concrete next steps when the user is expected to act.

## Self-Check

Before finishing, confirm that:

- the recommendation follows the stated principles;
- advice is tailored to the known context;
- uncertainty is visible rather than hidden;
- no excluded responsibility was silently assumed.
```

裁剪时优先保留决策原则和适用条件。纯资料可移入条件性 reference；如果 Skill 实际上需要搜索最新事实，应改用研究与检索型模板。
