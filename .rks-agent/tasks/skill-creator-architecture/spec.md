---
kind: rks-spec
contract:
  path: ./TaskContract.md
  revision: 1
state: ready
---

# Specification: Two-route Skill creation and iteration architecture

## Why and Outcome

The Skill's existing lifecycle capabilities need a stable organizing model that matches how users enter the work and how the agent controls long, multi-angle improvement. A user can enter through creation or iteration, detailed material is disclosed only when relevant, and both routes share one staged controller that preserves the root objective while allowing an analysis perspective to recommend no mutation.

## Scope and Non-Goals

### In Scope

- The public routing behavior for new-Skill creation and existing-Skill iteration.
- The route-level contracts for producing an initial candidate, evaluating proposed iteration causes, running staged perspective passes, and performing integrated acceptance.
- Continued reachability of existing lifecycle and runtime capabilities through progressive disclosure.
- Internal ownership of analysis perspectives, including boundary/topology decisions such as splitting or merging Skills.
- Structural evidence that the routing and disclosure contract is complete and internally resolvable.

### Non-Goals

- Improving the analytical quality, order, or completeness of any perspective.
- Reducing runtime state, prompt density, execution steps, or persisted artifacts.
- Changing template substance, publication metadata, package behavior, lifecycle outcomes, or evidence standards.
- Publishing or integrating the result outside the isolated task boundary.

## Constraints

- The package exposes one installable Skill; analysis perspectives are controlled internal capabilities rather than independently triggered Skills.
- The public routing surface has exactly two task routes after runtime selection: create and iterate.
- A direct iteration may identify a different likely cause, but it does not silently change to another perspective or mutate under that new cause.
- Creation can pass through every configured perspective without forcing a change when the evidence does not justify one.
- Split and merge are possible boundary/topology conclusions inside iteration, not additional public entry routes.

## Definitions

| Term | Meaning |
|---|---|
| Public route | A top-level task intention the Skill accepts directly after choosing its execution runtime. |
| Perspective | An internal analysis direction that tests one class of possible causes and may propose a bounded change. |
| Staged controller | The shared control contract that anchors the root objective, sequences perspective work, constrains mutation, and returns to integrated acceptance. |
| Integrated acceptance | A final evaluation of the complete Skill or Skill group against its root objective and preserved lifecycle requirements. |

## External Behavior and Data Rules

- Create starts from a defined problem and baseline, produces an initial candidate or justified no-Skill outcome, evaluates the candidate through configured perspectives in order, and performs integrated acceptance.
- Iterate starts from an existing Skill or Skill group and a proposed problem or direction, establishes a baseline, validates that direction's causal relevance before mutation, and then either performs bounded iteration or reports why that direction should not mutate the candidate.
- Every perspective decision uses one of four stable outcomes: `needed`, `not-needed`, `misattributed`, or `inconclusive`.
- `misattributed` may identify likely alternative directions, but route selection remains with the user or parent controller.

## Observable Requirements

| ID | Requirement |
|---|---|
| RQ-001 | After runtime selection, an operator can unambiguously choose exactly one of two public task routes: create or iterate. |
| RQ-002 | The create route exposes a complete path from problem definition and baseline through initial candidate construction, ordered perspective evaluation, and integrated final acceptance, including justified no-Skill and no-change outcomes. |
| RQ-003 | The iterate route validates the selected problem or direction before mutation and reports one of the four stable perspective outcomes without silently switching to another direction. |
| RQ-004 | Both routes use a shared staged-control contract that preserves the root objective and baseline, limits each pass to its selected perspective, and rechecks the complete result after bounded changes. |
| RQ-005 | Existing standalone and governed runtimes plus problem, baseline, hypothesis, candidate, composite, evaluation, diagnosis, closure, finalization, and no-Skill-needed capabilities remain reachable when relevant. |
| RQ-006 | Analysis perspectives remain internal to the parent Skill, and boundary/topology analysis owns split or merge recommendations without creating additional public routes. |
| RQ-007 | Supporting creation templates remain available through progressive disclosure without becoming part of the always-loaded routing surface. |
| RQ-008 | The publishable Skill has no unresolved internal disclosure targets, and automated structural validation detects violations of the two-route and shared-controller contracts. |

## Acceptance Scenarios

| ID | Covers | Given | When | Then |
|---|---|---|---|---|
| AC-001 | RQ-001 | An operator invokes the Skill with a creation or modification request | The Skill selects its runtime and classifies the request | Exactly one create or iterate route is selected, with no third public task route. |
| AC-002 | RQ-002, RQ-004, RQ-007 | A new capability appears suitable for a Skill | The create route is followed | The operator can trace problem and baseline work to an initial candidate, ordered perspective decisions, and integrated acceptance while templates load only when candidate construction needs them. |
| AC-003 | RQ-002 | Baseline evidence shows no reusable Skill should be created, or a perspective finds no justified change | The create route evaluates that point | The route can close with the existing justified no-Skill outcome or continue with an explicit `not-needed` decision without manufacturing a mutation. |
| AC-004 | RQ-003, RQ-004 | An existing Skill is presented with a proposed iteration direction | The iterate route tests that direction | Mutation occurs only for `needed`; `not-needed`, `misattributed`, and `inconclusive` remain explicit non-mutation outcomes for that pass. |
| AC-005 | RQ-003 | A selected direction does not explain the observed problem | The perspective returns `misattributed` | Likely alternative directions may be reported, but a different route or perspective is not selected without user or parent-controller action. |
| AC-006 | RQ-005 | Either route requires an existing lifecycle or runtime capability | Progressive disclosure reaches the relevant supporting material | The capability remains available with its prior completion and evidence meaning. |
| AC-007 | RQ-006 | Boundary/topology analysis finds that one Skill should become several, or several should become one | The staged controller evaluates the recommendation | Split or merge is treated as an internal iteration conclusion and the public route count remains two. |
| AC-008 | RQ-008 | The reorganized Skill is inspected and structurally validated | Its routing, controller, perspective, runtime, and supporting references are resolved | All disclosure targets exist and violations of required route/control markers cause validation failure. |

## Success Evidence

| ID | Requirements | Scenarios | Evidence class |
|---|---|---|---|
| EV-001 | RQ-001 | AC-001 | Inspection and automated assertions showing exactly two named public task routes after runtime selection. |
| EV-002 | RQ-002, RQ-007 | AC-002, AC-003 | Route-contract inspection showing initial construction, ordered perspective traversal, final acceptance, no-change/no-Skill paths, and deferred template access. |
| EV-003 | RQ-003 | AC-004, AC-005 | Iteration-contract inspection and assertions covering causal validation, four stable outcomes, mutation gating, and no silent rerouting. |
| EV-004 | RQ-004 | AC-002, AC-004 | Shared-controller inspection showing root-objective anchoring, baseline use, bounded perspective passes, and integrated re-evaluation. |
| EV-005 | RQ-005 | AC-006 | Disclosure graph and compatibility assertions showing all named existing lifecycle and runtime capabilities remain reachable. |
| EV-006 | RQ-006 | AC-007 | Perspective ownership inspection and route-count assertions covering split and merge. |
| EV-007 | RQ-008 | AC-008 | Passing automated structural checks plus a complete local-reference resolution report. |

## Assumptions

- Existing lifecycle capabilities may be wrapped or regrouped without changing their observable meaning.
- This structural baseline intentionally leaves perspective content available for subsequent focused optimization tasks.
