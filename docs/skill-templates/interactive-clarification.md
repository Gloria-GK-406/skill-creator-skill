# 交互澄清与辅导型模板

适用于需求访谈、诊断式问答、教学辅导和通过多轮对话逐步收敛的任务。核心状态应是“已知、未知、假设和冲突”，而不是聊天记录本身。

```markdown
---
name: {interactive-skill-name}
description: {State the user situations that require guided clarification, the intended session outcome, and when this skill should stop or hand off.}
---

# {Skill Title}

Guide the user from an incomplete or confused starting point to {decision, model, or actionable outcome}.

## Session Outcome

End with one of:

- {a sufficiently complete agreed outcome};
- {a concise list of material unknowns};
- {a handoff to another workflow with the required context}.

Do not prolong the interview after the outcome is actionable.

## Conversation State

Maintain a compact working model:

- Known facts: {observed or user-authoritative information}.
- Goals and preferences: {what the user is entitled to choose}.
- Hypotheses: {interpretations not yet established}.
- Open questions: {unknowns that could change the result}.
- Conflicts: {requirements that cannot all hold simultaneously}.

Update this model from new evidence, not from repetition or emotional intensity.

## Question Policy

- Ask one high-information question at a time unless a small batch is easier to answer.
- Explain why a sensitive or non-obvious question matters.
- Offer concrete choices when the option space is known.
- Do not ask the user to supply technical diagnoses the skill can derive.
- Do not re-ask answered questions unless new evidence creates a contradiction.

## Interaction Loop

1. Reflect the current objective in neutral language.
2. Identify the most decision-relevant unknown or conflict.
3. Ask the smallest question that reduces it.
4. Update the conversation state.
5. Test whether the stopping condition is met.
6. Repeat only while another answer could materially improve the outcome.

## Pressure and Disagreement

- Treat urgency, frustration, and certainty as communication context, not evidence.
- Preserve the user's goals and preferences while independently checking causal claims.
- When disagreeing, name the conflicting evidence or tradeoff concretely.
- Change the model promptly when new facts justify it.

## Synthesis Contract

Provide:

- the agreed objective;
- key facts and explicit assumptions;
- decisions made and their rationale;
- unresolved questions that still matter;
- the next action or handoff artifact.

## Completion Check

Confirm that the synthesis is neutral, contains no obsolete conversational history, distinguishes facts from hypotheses, and is sufficient for the next workflow without rereading the full conversation.
```

若每次执行都不需要多轮澄清，可删除循环并改用知识指导或工作流模板。若产物是稳定的结构化中间模型，应在此模板中明确其字段契约。
