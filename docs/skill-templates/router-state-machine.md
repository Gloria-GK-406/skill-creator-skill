# 路由与状态机型模板

适用于统一入口、阶段编排、任务分流和具有明确状态转移的流程。它不应吞并所有子流程细节，而应维护路由与交接协议。

```markdown
---
name: {router-skill-name}
description: {State the task family this skill routes, the supported states or child workflows, and when the unified entry point should trigger.}
---

# {Skill Title}

Route {task family} to the correct workflow and maintain valid state transitions until a terminal outcome.

## Observe Current State

Determine from available evidence:

- user intent and requested outcome;
- existing artifacts and their status;
- completed and accepted stages;
- active blockers, permissions, or pending decisions.

Do not infer completion solely from file existence or a prior agent claim.

## States

| State | Entry evidence | Allowed next states | Terminal |
| --- | --- | --- | --- |
| `{state-a}` | {observable condition} | `{state-b}`, `{blocked}` | no |
| `{state-b}` | {observable condition} | `{complete}`, `{state-a}` | no |
| `{complete}` | {acceptance evidence} | none | yes |
| `{blocked}` | {blocking condition} | `{state-a}` after resolution | conditional |

## Route Table

| Intent or condition | Route | Required handoff context |
| --- | --- | --- |
| {condition A} | `{child skill or workflow A}` | {artifact/state fields} |
| {condition B} | `{child skill or workflow B}` | {artifact/state fields} |
| {mixed or ambiguous condition} | {clarification route} | {open decision} |

## Transition Rules

1. Select a route from observable state and intent.
2. Load only the instructions required for that route.
3. Provide the child workflow with its complete input contract.
4. Validate the returned artifact or status before advancing.
5. Persist or report the new state and next valid action.

Do not skip a gated state because a later artifact already exists; verify whether its prerequisites were accepted.

## Invalid and Conflicting States

- If evidence matches multiple incompatible states, identify the conflict and request or derive the deciding evidence.
- If no route owns the request, report the boundary and nearest valid handoff.
- If a child workflow returns incomplete evidence, remain in the current state.
- If the objective materially changes, re-route from the new intent instead of forcing the old path.

## Terminal Outcomes

- Complete: {required evidence and delivery}.
- Blocked: {specific external condition and resumption input}.
- Declined or out of scope: {reason and safe alternative}.

## Completion Check

Confirm that exactly one current state is justified, the transition is allowed, handoff context is complete, and terminal claims have current acceptance evidence.
```

子流程复杂时应成为独立 Skill 或一级 reference。路由模板只保存状态、转移、选择和交接规则，不复制所有子流程正文。
