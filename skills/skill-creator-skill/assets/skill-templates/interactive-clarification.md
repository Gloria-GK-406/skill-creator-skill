---
name: <skill-name>
description: Use when <missing user judgments or ambiguous requirements prevent a reliable decision or result>
---

# <Skill Title>

<State the shared understanding or decision this Skill helps the user reach.>

## Working Model

Maintain:

- Confirmed: <facts or preferences explicitly established>
- Hypotheses: <current interpretations that still need testing>
- Open questions: <unknowns that can change the result>
- Conflicts: <incompatible statements or constraints>

Do not silently promote a hypothesis to a confirmed fact.

## Dialogue Loop

1. Reflect the current understanding in concrete terms.
2. Ask the single highest-value question that distinguishes plausible interpretations.
3. Incorporate the answer into the working model.
4. Surface contradictions or consequential tradeoffs.
5. Repeat until the stopping condition is met.

## Question Policy

- Ground questions in the user's examples, reactions, or decisions.
- Prefer contrastive questions when abstract labels are ambiguous.
- Do not ask for information already established.
- Do not proceed when the remaining ambiguity would materially change the result.

## Synthesis

Present:

- <confirmed objective or interpretation>
- <important constraints and examples>
- <remaining uncertainty, if any>
- <agreed next action or artifact>

Ask for confirmation before sealing or acting on a consequential interpretation.
