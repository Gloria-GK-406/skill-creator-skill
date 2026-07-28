---
schema_version: "0.1"
kind: rks-task-contract
id: optimize-creator-schemas
revision: 1
status: ready
intake_mode: interactive
parent_contract: null
depends_on: []
contributes_to: []
---

# TaskContract: Optimize Skill Creator Schemas

## Source Request

The user asked the Agent to further optimize the schemas in the existing `skill-creator-skill`, selected `sdd-lite`, and authorized TaskContract authoring and task execution.

## Background

The Creator Skill currently separates problem, baseline, solution, candidate, evaluation, run, and terminal evidence correctly, but an independent review using the newly created `design-schemas` Skill found a systematic mismatch: Agent-facing state contains derived readiness assertions, constant notes, duplicated graph facts, and empty single/composite branches, while machine-facing evidence files lack complete artifact digests, immutable evaluation snapshots, instance-level conditional validation, and end-to-end result binding.

## Goal

Make the Creator Skill schemas lean for Agent use and rigorous at deterministic evidence boundaries, while preserving the existing single-Skill, composite-Skill, no-Skill, baseline-comparison, iteration, and promotion lifecycle.

## Scope

### In

- Simplify bundled YAML templates by removing derived, constant, duplicated, path-derived, or shape-inapplicable state.
- Strengthen immutable evidence binding for evaluation suites, test runs, artifacts, solution results, and task results.
- Make component, interface, and path targets and composition topology internally consistent.
- Add deterministic validation of real workspace instances, including enums, conditional fields, typed references, declared digests, graph invariants, and promotion identity.
- Update Creator Skill routing/reference documentation and contract tests to match the optimized schemas.
- Preserve readable handling of existing sealed workspaces without silently rewriting them.
- Forward-test the revised Creator Skill on a realistic creation task.

### Out

- Replacing the overall problem → solution → candidate → evaluation → result lifecycle.
- Migrating or rewriting previously sealed test-run workspaces in place.
- Installing the scenario-generated `design-schemas` Skill globally.
- Merge, push, pull request, release, or source-branch cleanup.

## Constraints

- Treat the workflow files as mixed contracts: keep Agent-facing prose flexible and keep deterministic manifests minimal but enforceable.
- Preserve problem revision and user-confirmation provenance, no-Skill baseline isolation, exact candidate manifests, scoped composite evidence, and root regression authority.
- Do not add generic metadata, compatibility slots, or schema machinery without a named reader, writer, validator, or migration requirement.
- Existing unrelated untracked scenario-test artifacts in the source checkout are user-visible evidence and must not be modified or included in this task.
- Use one isolated SDD worktree and one accepted-result local commit; do not merge, push, release, or clean up without separate authorization.

## Success Conditions

- SC-1: New Creator workspace templates no longer require derived readiness booleans, constant instructional notes, duplicated composition facts, or empty fields belonging only to the other implementation shape.
- SC-2: Every accepted evaluation, candidate test, solution conclusion, and final task conclusion can be traced through verifiable digests to the exact inputs, outputs, candidate snapshot, and evaluation case used.
- SC-3: Composite manifests have one source of truth for coordinator identity, dependency edges, evaluation targets, and reusable component pinning, while retaining responsibility and input/output/acceptance contracts.
- SC-4: Deterministic validation checks real workspace instances for supported schema versions, lifecycle and shape conditions, reference integrity, path/digest validity, composition graph invariants, accepted-run consistency, and promoted-artifact identity.
- SC-5: Existing committed fixtures and legacy sealed workspaces remain readable or receive an explicit compatible legacy-validation outcome; none is silently migrated.
- SC-6: Contract tests demonstrate the old behavior failing and the optimized behavior passing, and the Skill passes structural validation and repository regression checks.
- SC-7: A fresh forward test shows the revised Creator Skill can complete or correctly route a realistic creation task without rebuilding the removed schema bloat.

## Required Evidence

- SC-1: Field-level template assertions and review of generated new-schema instances.
- SC-2: Automated digest-chain tests that detect modified evaluation, artifact, run, solution-result, and task-result content.
- SC-3: Automated composition and scoped-target validation cases, including invalid combinations.
- SC-4: Workspace validator results for valid and deliberately invalid fixtures.
- SC-5: Validation results over committed historical run fixtures and proof that their files were unchanged.
- SC-6: Recorded RED/GREEN contract-test output, Creator Skill quick validation, YAML parsing, link checks, and full relevant test output.
- SC-7: Isolated subagent run artifacts and an evidence-backed comparison with the optimized schema contract.

## Traceable Authorization Evidence

### Contract Authoring

- User grant: “其余的编写和启动任务契约授权，我授权你执行。”
- Context: The Agent explicitly requested authorization to create and maintain TaskContract, Spec, and implementation artifacts for this schema optimization.

### Task Start

- User grant: “用sdd-lite就够了。修改本身代价不大。其余的编写和启动任务契约授权，我授权你执行。”
- Scope: Optimize the current Creator Skill schemas under one `sdd-lite` Spec.

### Child TaskContracts

- Authoring Scope: Not granted
- Execution Scope: Not granted

## Authorization

### Allowed

- Create and maintain the SDD task artifacts for this task.
- Create one isolated task worktree and task branch.
- Modify Creator Skill templates, references, validators, and tests inside that task worktree.
- Run local validation and isolated subagent forward tests.
- Create one local accepted-result commit after review and fresh verification pass.

### Requires Confirmation

- Merge or otherwise integrate the task branch into `main`.
- Push, open a pull request, release, delete the task branch/worktree, or modify unrelated scenario-test artifacts.

## Assumptions

- The current committed revision `2f8748d32af79379ed044f1498723ce11347bdc5` is the accepted implementation baseline.
- Historical workspace compatibility requires readable recognition and validation, not automatic conversion to the new schema.

## Open Questions

- None
