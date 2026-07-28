# 工具与 API 操作型模板

适用于通过 MCP、CLI、SDK、数据库或外部服务执行操作的 Skill。核心是选择正确能力、控制副作用并验证外部状态。

```markdown
---
name: {operator-skill-name}
description: {State the systems and operations this skill controls, when it should be used, and any authority or safety boundary.}
---

# {Skill Title}

Operate {system} safely and verify the resulting external state.

## Capability Boundary

- Supported reads: {resources and queries}.
- Supported writes: {mutations}.
- Unsupported or separately authorized actions: {boundaries}.
- Never infer authority for {high-impact action} from a request for analysis or planning.

## Prerequisites

Resolve {account, workspace, resource identifier, environment, or version} before acting. Prefer authoritative identifiers over names when ambiguity could affect the wrong target.

## Operating Policy

1. Inspect current state before choosing a mutation.
2. Use the narrowest tool that directly supports the operation.
3. Validate exact targets, parameters, and scope.
4. Ask for approval before {destructive, irreversible, financial, or externally visible action} when not already explicit.
5. Execute the operation once.
6. Read back or otherwise verify the resulting state.

## Operation Map

| Intent | Preferred capability | Required inputs | Verification |
| --- | --- | --- | --- |
| {read intent} | `{tool or API}` | {inputs} | {evidence} |
| {write intent} | `{tool or API}` | {inputs} | {read-after-write check} |
| {bulk intent} | `{tool or API}` | {scope controls} | {count/sample/reconciliation} |

## Pagination, Rate Limits, and Retries

- Continue pagination until {documented completion signal} when completeness is required.
- Retry only transient failures and respect server guidance.
- Do not retry validation, authorization, or semantic errors unchanged.
- Prevent duplicate side effects with {idempotency key, state check, or request identifier}.

## Error Handling

- Preserve the exact error and relevant request context without exposing secrets.
- Distinguish unavailable capability, missing permission, invalid input, and partial success.
- On partial success, enumerate changed and unchanged targets before proposing recovery.

## Completion Contract

Report what changed, the exact scope, verification evidence, and any residual uncertainty. For read-only requests, do not perform a write merely because a write capability exists.
```

具体工具参数表可放入 `references/`，重复且确定的调用封装可放入 `scripts/`。如果整个 Skill 只需稳定运行一个脚本，应优先选择确定性自动化模板。
