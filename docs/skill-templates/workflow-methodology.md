# 工作流与方法论型模板

适用于通过有序阶段、决策点和检查点保证质量的任务。模板应描述推进条件，而不是只列一串理想步骤。

```markdown
---
name: {workflow-skill-name}
description: {State the repeatable workflow, its trigger conditions, expected result, and important prerequisites.}
---

# {Skill Title}

Execute {workflow} from {starting state} to {accepted result}.

## Preconditions

Before starting, establish:

- {required inputs or authority};
- {environment or dependency state};
- {acceptance criteria or destination}.

If a missing prerequisite would invalidate later work, stop and obtain it. Otherwise state a reasonable assumption and proceed.

## Workflow

### 1. {Orient or inspect}

- Perform: {actions}.
- Produce: {intermediate result}.
- Continue when: {checkpoint}.

### 2. {Decide or design}

- Evaluate: {decision factors}.
- Choose: {allowed branches}.
- Record: {decision that later stages need}.

### 3. {Execute}

- Perform: {ordered actions}.
- Preserve: {user data, compatibility, or existing work}.
- Report progress at: {meaningful milestones}.

### 4. {Verify and deliver}

- Test or inspect: {observable properties}.
- Compare against: {acceptance criteria}.
- Deliver: {result and evidence}.

## Branches

- If {condition A}, follow {alternate path A}.
- If {condition B}, pause before {irreversible or externally visible action}.
- If {condition C}, hand off to {other skill or owner} with {required context}.

## Failure Recovery

- Preserve evidence from failed attempts.
- Diagnose before repeating an unchanged action.
- Prefer reversible recovery steps.
- Stop when continuing would exceed authority, risk user data, or require a materially different objective.

## Completion Contract

Do not claim completion until {required checks} have run against the current result. Report the outcome, material deviations, verification evidence, and any remaining user action.
```

阶段很多时可把只在特定分支加载的细节放进一级 `references/`。不要把检查点退化成“步骤已执行”；检查点应描述可观察的状态。
