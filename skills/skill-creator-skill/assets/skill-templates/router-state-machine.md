---
name: <skill-name>
description: Use when <observable durable state must select the next valid workflow transition>
---

# <Skill Title>

<State the durable process this Skill routes.>

## Observe State

Inspect <files, fields, external records, or checks>. Derive state only from observable evidence. Do not infer completion from conversation history alone.

## State Table

| Observable state | Required action | Next valid state |
| --- | --- | --- |
| <state> | <load and execute one stage> | <state> |
| <state> | <load and execute one stage> | <state> |

## Transition Rules

- Execute only the action assigned to the current state.
- Verify the transition's exit condition before routing again.
- Persist the state evidence required by later invocations.
- Do not skip a required gate or silently edit sealed state.

## Conflicts and Invalid State

- If multiple rows appear to match, apply <explicit precedence> or stop for repair.
- If no row matches, preserve evidence and route to <recovery action>.
- If persisted state conflicts with observed reality, <reconciliation rule>.

## Terminal States

- Success: <observable terminal condition and result>.
- Blocked or failed: <observable condition and required handoff>.
