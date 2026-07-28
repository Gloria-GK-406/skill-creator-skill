---
schema_version: "0.1"
kind: rks-spec
task_contract: ./TaskContract.md
contract_revision: 1
status: ready
---

# Specification: Lean and Verifiable Creator Schemas

## Why and Outcome

The Creator Skill must stop asking Agents to maintain state that can be derived from the underlying problem and evidence while making every deterministic acceptance and promotion claim independently verifiable. The resulting workflow remains understandable to an Agent, preserves the existing creation lifecycle, and rejects inconsistent or tampered machine-bound evidence.

## Scope and Non-Goals

### In Scope

- Agent-maintained problem, solution, composition, evaluation, run, and result records created for new Skill-creation workspaces.
- Deterministic validation of lifecycle state, conditional shape content, references, digests, composite topology, accepted evidence, and promoted artifacts.
- Readable recognition of historical sealed workspaces created with supported prior schema versions.
- Single-Skill, composite-Skill, and no-Skill terminal paths.

### Non-Goals

- Changing the semantic lifecycle from problem definition through final promotion.
- Automatically rewriting historical sealed workspaces.
- Requiring full formal schemas for flexible Agent-authored prose.
- Changing unrelated Skills or publishing the result outside the task branch.

## Constraints

- Every retained field must have a current Agent or deterministic-program consumer.
- Derived checks belong to validation results rather than Agent-authored canonical state.
- Compatibility structure is retained only for known historical sealed-workspace readers.
- Candidate identity, baseline isolation, user confirmation, root acceptance authority, and exact promotion identity must not weaken.
- Invalid state must be rejected with an actionable location and reason rather than silently normalized.

## Definitions

| Term | Meaning |
|---|---|
| `Agent state` | Flexible problem or decision content that an Agent reads and updates to choose the next lifecycle action. |
| `Evidence manifest` | A deterministic list of referenced artifacts and their content digests. |
| `Supported legacy workspace` | A sealed workspace using a known earlier schema version that remains readable without in-place conversion. |
| `Shape-conditional content` | State that exists only for a single or composite candidate, or only for one evaluation scope. |

## External Behavior and Data Rules

- New records omit derived readiness assertions, constant instructional notes, path-derived values, duplicated graph facts, and fields inapplicable to their declared shape or scope.
- A validation result derives readiness and lifecycle eligibility from canonical content and reports every unmet condition.
- Exact evaluation inputs, outputs, candidate content, run assessments, solution conclusions, and final promotion claims remain recoverable and digest-verifiable.
- A composite manifest expresses each coordinator, component boundary, transfer edge, and selected path once; conflicting representations are invalid.
- A scoped evaluation identifies exactly one target appropriate to its declared scope.
- A terminal accepted result may reference only passing evidence for one exact accepted candidate or bundle revision.

## Migration and Compatibility

- Known prior schema versions remain recognizable and readable for audit and resume decisions.
- Historical sealed records are never silently upgraded or edited.
- New optimized records use a distinct schema version when their required shape differs from historical records.
- Unknown schema versions are rejected instead of interpreted heuristically.

## Observable Requirements

| ID | Requirement |
|---|---|
| `RQ-001` | New Agent-facing records contain no derived readiness flags, constant rule text, duplicated facts, or shape-inapplicable empty branches. |
| `RQ-002` | Every evaluation and candidate run binds the exact case, request, supplied artifacts, produced artifacts, candidate snapshot, and assessments through recoverable content digests. |
| `RQ-003` | Every solution and task conclusion binds the exact terminal evidence and promoted artifact through verifiable digests without contradictory duplicate evidence lists. |
| `RQ-004` | Composite state has one coordinator identity, one dependency-edge source of truth, one target per scoped suite, pinned reused content, and retained responsibility plus input/output/acceptance contracts. |
| `RQ-005` | Deterministic validation rejects unsupported versions, invalid lifecycle or shape combinations, dangling typed references, missing paths, digest mismatches, invalid composition graphs, mixed accepted revisions, and promotion mismatches. |
| `RQ-006` | Supported historical workspaces remain readable without mutation and are explicitly identified as legacy rather than treated as optimized current-schema instances. |
| `RQ-007` | The existing problem, baseline, solution iteration, composite local loop, no-Skill decision, root regression, and promotion semantics remain operational. |

## Acceptance Scenarios

| ID | Covers | Given | When | Then |
|---|---|---|---|---|
| `AC-001` | `RQ-001,RQ-007` | A new single-Skill creation task with a confirmed problem and baseline | Its canonical workspace records are produced | The records contain only current problem and decision facts and omit composite-only, constant, and derived readiness state. |
| `AC-002` | `RQ-002,RQ-005` | A completed candidate run with sealed case, input, output, and candidate evidence | Any bound artifact or assessment is replaced after completion | Validation reports the exact broken digest or immutable reference and refuses acceptance. |
| `AC-003` | `RQ-003,RQ-005` | A terminal accepted solution and promoted artifact | A run from another candidate revision is included or the promoted artifact differs | Validation rejects the conclusion and identifies the revision or manifest mismatch. |
| `AC-004` | `RQ-004,RQ-005` | Composite and scoped-evaluation records | Coordinator identity, edge topology, reused content, or scoped target is missing or contradictory | Validation rejects the invalid boundary without requiring duplicate graph or path-derived fields. |
| `AC-005` | `RQ-006` | A sealed workspace using a known prior schema version | It is inspected or resumed | It remains unchanged and receives an explicit supported-legacy result or legacy route. |
| `AC-006` | `RQ-001,RQ-002,RQ-003,RQ-004,RQ-007` | A fresh realistic Skill-creation request | An independent Agent follows the revised Creator Skill | It routes through the lifecycle, produces schema-conforming evidence, and does not recreate removed schema bloat. |

## Success Evidence

| ID | Requirements | Scenarios | Evidence class |
|---|---|---|---|
| `EV-001` | `RQ-001,RQ-007` | `AC-001,AC-006` | Optimized template assertions plus forward-test workspace inspection. |
| `EV-002` | `RQ-002,RQ-003,RQ-005` | `AC-002,AC-003` | Tamper-detection and accepted-revision consistency tests over real workspace instances. |
| `EV-003` | `RQ-004,RQ-005` | `AC-004` | Valid and invalid composition and scoped-target validation fixtures. |
| `EV-004` | `RQ-006` | `AC-005` | Historical fixture validation and unchanged-content evidence. |
| `EV-005` | `RQ-001,RQ-002,RQ-003,RQ-004,RQ-005,RQ-006,RQ-007` | `AC-001,AC-002,AC-003,AC-004,AC-005,AC-006` | Structural Skill validation, complete contract-test output, and independent change review. |

## Assumptions

- Historical compatibility is required for known sealed records, but automatic migration is not required.
- Local deterministic validation can inspect all workspace files referenced by a terminal result.

## Blocking Questions

- None
