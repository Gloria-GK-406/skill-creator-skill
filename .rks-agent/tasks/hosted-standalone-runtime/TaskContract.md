---
kind: rks-task-contract
revision: 1
state: ready
---

# TaskContract: Split Skill Creator Runtime by Host Environment

## Context

### Source Request

The user identified that Skill Creator output and runtime organization must differ between an active SDD environment and a standalone environment. The user asked to expose these two paths progressively from `SKILL.md`, then explicitly authorized TaskContract authoring and execution: “好，我授权你完成任务契约的全部权限，包括但不限于编写和执行。”

### Current Situation

The current Skill assumes one `.skillcreator/<problem-name>/` workspace, fixed lifecycle files, copied candidate Skill snapshots, checksum sidecars, and a validator-driven state machine. Those assumptions duplicate or conflict with SDD controllers whose native execution units may instead be tasks, artifacts, stories, steps, or append-only logs. The same structure is also heavier than necessary when no controller exists.

## Goal

Make Skill Creator select one of two progressively disclosed runtime paths: inherit the active SDD controller's native persistence and versioning when hosted, or use a minimal self-owned runtime when standalone.

## Scope

### In

- Separate hosted-SDD and standalone runtime instructions.
- Keep shared Skill-creation reasoning and lifecycle guidance discoverable without loading both runtime variants.
- Remove the default requirement to create `.skillcreator/` or a parallel state machine in an active SDD workflow.
- Reduce standalone persistence and machine validation to information that has a current consumer.
- Update focused validation so it protects runtime routing and genuinely machine-consumed structure without freezing prose wording.

### Out

- Adapters tied to individual SDD products or repository names.
- Changes to any external SDD implementation, including RKS Agent upstreams.
- Redesign of the Skill template catalog or the substantive problem/solution/testing method except where storage assumptions must be removed.
- Merge, push, publication, installation, remote mutation, or worktree cleanup.

## Constraints

- Hosted mode must treat the outermost active controller as owner of persistence, work-unit representation, versioning, and completion handoff.
- The mere presence of SDD-looking directories is not sufficient evidence that a controller is active.
- Standalone mode must remain recoverable without copying complete candidate Skills as version snapshots.
- Automated tests must target machine-consumed behavior with plausible regression value; prose quality is verified by focused review or representative execution.

## Success Conditions

| ID | Observable condition | Required evidence |
|---|---|---|
| SC-1 | `SKILL.md` selects hosted or standalone runtime from active context and progressively loads only the selected runtime instructions. | Inspection of the final Skill navigation and valid local references. |
| SC-2 | Hosted execution inherits a controller-provided goal source, work unit when present, state sink, version policy, and completion route without requiring `.skillcreator/` or Creator-owned commits. | Hosted scenario review showing native-carrier use across task-, artifact-, story-, step-, or ledger-shaped hosts. |
| SC-3 | Standalone execution has a small recoverable runtime containing only confirmed problem, current hypothesis, observations/verdict, next action, and terminal outcome as needed. | Standalone scenario review plus schema/validator inspection showing no unsupported lifecycle or compatibility structure. |
| SC-4 | Shared problem definition, solution hypothesis, candidate construction, comparison, diagnosis, and completion behavior remains reachable in both modes. | Reference graph inspection and representative route walkthroughs. |
| SC-5 | Existing machine validation is removed or narrowed where it protects obsolete incidental structure, and retained checks pass on the final Skill. | Fresh focused validation output and documented TDD value decision. |

## Authorization

| Capability | Evidence | Authorized scope |
|---|---|---|
| contract-authoring | “好，我授权你完成任务契约的全部权限，包括但不限于编写和执行。” after the assistant explicitly requested authorization to write the TaskContract and start the refactor | Create and maintain the TaskContract and required SDD artifacts for this refactor. |
| task-start | “好，我授权你完成任务契约的全部权限，包括但不限于编写和执行。” after the assistant explicitly requested authorization to write the TaskContract and start the refactor | Create one task worktree, execute and verify the bounded refactor, create the single accepted-result commit, or roll back an unsuccessful attempt. |

## Requires Confirmation

- Merge or otherwise integrate the accepted task branch into `main`.
- Push, publish, install, release, or remove the task worktree/branch.

