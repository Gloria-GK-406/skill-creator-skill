---
kind: rks-spec
contract:
  path: ./TaskContract.md
  revision: 1
state: ready
---

# Specification: Environment-Aware Skill Creator Runtime

## Why and Outcome

Skill Creator must preserve its domain lifecycle without imposing a second workflow, storage hierarchy, or version policy on an active SDD controller. When no controller is active, it must still retain enough state to recover a creation or modification attempt without the current heavy artifact graph.

## Scope and Non-Goals

### In Scope

- Runtime-environment selection and progressive disclosure.
- Hosted-controller ownership and handoff behavior.
- Minimal standalone persistence and recovery behavior.
- Preservation of the shared Skill problem, hypothesis, candidate, evaluation, diagnosis, and completion lifecycle.
- Focused protection of machine-consumed runtime behavior.

### Non-Goals

- Product-specific SDD adapters.
- Changes to external controller implementations.
- A new generic workflow protocol or compatibility layer.
- Redesign of the Skill template taxonomy.

## Definitions

| Term | Meaning |
|---|---|
| Active controller | The outer workflow currently governing the task and explicitly supplying or establishing its authoritative artifacts and policies; repository residue alone does not establish activity. |
| Hosted mode | Skill Creator runs inside an active controller and records work through that controller's native carriers. |
| Standalone mode | Skill Creator has no active outer controller and owns a minimal recoverable runtime. |
| Runtime carrier | The controller-native artifact or standalone document that retains decisions and continuation state. |

## External Behavior and Data Rules

- The outermost active controller owns persistence, work-unit representation, versioning, and completion handoff.
- Creator-specific state is recorded once through the selected runtime carrier and is not mirrored into a parallel workspace.
- A standalone runtime stores only information required to resume decisions or establish a terminal result.

## Observable Requirements

| ID | Requirement |
|---|---|
| RQ-001 | Skill Creator distinguishes an explicitly active hosted controller from standalone execution before creating runtime artifacts. |
| RQ-002 | The shared entry instructions disclose only the selected environment-specific instructions while keeping the shared Skill lifecycle available to both modes. |
| RQ-003 | Hosted mode inherits the controller's objective source, current work unit when one exists, writable state carrier, version policy, and completion route. |
| RQ-004 | Hosted mode does not require a Creator-owned workspace, candidate snapshot hierarchy, commit policy, or controller-specific adapter. |
| RQ-005 | Standalone mode preserves the confirmed problem, current solution hypothesis, latest observations and verdict, next action when unfinished, and terminal outcome when finished, without unsupported lifecycle metadata. |
| RQ-006 | Standalone version history relies on Git identity when version checkpoints are useful and does not duplicate complete Skill trees solely as version snapshots. |
| RQ-007 | Problem definition, baseline comparison, solution hypothesis, candidate construction, evaluation, diagnosis, solution replacement or decomposition, and finalization remain executable under either runtime mode. |
| RQ-008 | Automated validation protects only machine-consumed structure and references for which a plausible regression has meaningful cost. |

## Acceptance Scenarios

| ID | Covers | Given | When | Then |
|---|---|---|---|---|
| AC-001 | RQ-001, RQ-002 | A caller supplies an active controller context and native runtime carrier | Skill Creator starts | Hosted instructions are selected without loading or creating the standalone runtime. |
| AC-002 | RQ-001, RQ-002 | No active controller or authoritative runtime carrier is established | Skill Creator starts | Standalone instructions are selected and no product-specific SDD behavior is guessed from repository directories. |
| AC-003 | RQ-003, RQ-004 | A hosted controller represents work as a task, artifact, story, step, or ledger event | Creator records an iteration or terminal result | The information is placed through the controller-native carrier and version policy without a parallel Creator state machine. |
| AC-004 | RQ-005, RQ-006 | A standalone attempt stops after a failed candidate | A later agent resumes it | The minimal runtime identifies the confirmed problem, active hypothesis, decisive observation, and next action, while Git identifies candidate versions when needed. |
| AC-005 | RQ-007 | Either runtime mode reaches a minor repair, new hypothesis, component split, no-Skill decision, or accepted candidate | Creator routes the outcome | The shared lifecycle selects the correct next semantic action and the active runtime decides how it is persisted. |
| AC-006 | RQ-008 | The final Skill and validation suite are inspected | Validation is run | Broken machine references or required standalone structure are detected, while wording and obsolete compatibility artifacts are not frozen by deterministic tests. |

## Success Evidence

| ID | Requirements | Scenarios | Evidence class |
|---|---|---|---|
| EV-001 | RQ-001, RQ-002 | AC-001, AC-002 | Entry-routing inspection and environment walkthroughs. |
| EV-002 | RQ-003, RQ-004 | AC-003 | Hosted-mode carrier and ownership review across representative host shapes. |
| EV-003 | RQ-005, RQ-006 | AC-004 | Standalone runtime field-consumer audit and recovery walkthrough. |
| EV-004 | RQ-007 | AC-005 | Shared lifecycle reference-graph and route inspection. |
| EV-005 | RQ-008 | AC-006 | Fresh focused automated validation and test-value decision record. |
