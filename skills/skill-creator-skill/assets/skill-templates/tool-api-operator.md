---
name: <skill-name>
description: Use when <the user requests the supported operations against the named external system or API>
---

# <Skill Title>

<State the external-state operation this Skill owns.>

## Authority and Boundary

- Allowed operations: <read or write operations>
- Required authority: <user authorization, account, or scope>
- Never infer: <target, identity, permissions, or consequential values>
- Confirm before: <irreversible or externally visible action>

## Resolve the Target

1. Identify <system, account, workspace, resource, and revision>.
2. Read current state before mutation when <condition>.
3. Stop on ambiguous targets, missing authority, or conflicting state.

## Operations

| Intent | Tool or API | Required inputs | Success evidence |
| --- | --- | --- | --- |
| <intent> | <operation> | <inputs> | <observable evidence> |

## Operating Policy

- Prefer the narrowest operation that satisfies the request.
- Preserve identifiers needed to verify or recover the operation.
- Handle pagination, rate limits, concurrency, and idempotency where applicable.
- Do not report success from a request alone; verify the resulting state.

## Failure Handling

- On <transient failure>, <bounded retry policy>.
- On <validation or permission failure>, preserve the error and request the missing input or authority.
- On partial success, report exactly what changed and what did not.

## Finish

Return <result>, <verification evidence>, and <remaining risk or follow-up>.
