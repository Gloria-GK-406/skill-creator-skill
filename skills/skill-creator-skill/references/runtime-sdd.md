# Run Inside an Active Controller

Use this mode only when the current task is actively governed by an outer workflow. The outermost active controller owns persistence, work-unit representation, versioning, gates, and completion handoff.

## Bind to the Host

Before persisting Creator state, identify from the active handoff or controller artifacts:

- the authoritative source for the objective and acceptance boundary;
- the current work unit, when the controller has one;
- the writable runtime carrier for observations and decisions;
- the controller's version and checkpoint policy;
- the route for completion, replacement work, decomposition, blockage, or failed assumptions.

These are runtime bindings, not a new schema. Use the host's own terms and representation. A work unit may be a task, artifact, story, step, ledger event, or nothing separate. If a required binding cannot be established from active context, pause before writing and obtain it from the controller; do not guess from repository residue.

## Persist Through Native Artifacts

Store only Creator-specific information that is not already authoritative elsewhere. Link or refer to the host's confirmed goal instead of copying it. Record the current hypothesis, decisive observations, verdict, and next semantic action in the native carrier using its normal format.

Do not:

- create `.skillcreator/` or another parallel workflow directory;
- introduce Creator-owned status fields, task IDs, checksums, manifests, or readiness flags into host files;
- require the host to represent an iteration as a Task;
- copy candidate Skill trees for version history;
- create commits, checkpoints, branches, or rollback operations independently of the host policy;
- infer product-specific behavior from names such as RKS, Kiro, OpenSpec, Spec Kit, BMAD, or Superpowers.

When the host has no durable work unit for an internal repair loop, keep the loop within the current action and write only the observation needed for recovery or routing.

## Return Control at Boundaries

- Keep a small candidate repair inside the current host work unit when its acceptance boundary and core hypothesis remain unchanged.
- When evidence requires a new solution hypothesis, close the current hypothesis semantically and request or enter the host's native successor unit.
- When decomposition becomes justified, return the component boundaries and supporting evidence to the host so it can decide how to decompose work.
- When the problem or evaluation is wrong, return to the earliest affected host artifact and invalidate downstream conclusions through the host's rules.
- On acceptance, no-Skill conclusion, blockage, or invalidated assumptions, report the outcome through the host's configured completion route and stop before any host-controlled transition that is not authorized.

Do not mirror the result into a standalone runtime after handoff.
