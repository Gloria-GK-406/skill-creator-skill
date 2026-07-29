---
kind: rks-task-contract
revision: 1
state: ready
---

# TaskContract: Restructure skill-creator-skill around create and iterate routes

## Context

### Source Request

The user asked to first restructure the current `skill-creator-skill` according to the agreed architecture, before optimizing the individual analysis perspectives: “对，先拆成你设计的方案再说。拆完了再一个一个做优化。比如分析时候看的方面等。你先拆一下当前的skill吧。”

### Current Situation

The publishable Skill currently exposes one mostly linear lifecycle from `SKILL.md` into numbered reference documents. Creation, diagnosis, iteration, runtime control, composite-skill handling, and completion are present, but they are not organized around the newly agreed public model: two entry routes (`create` and `iterate`), reusable internal analysis perspectives, and a shared staged-iteration control plane. The existing reference set and workflow contract test provide behavior that must remain available during the structural reorganization.

## Goal

Reorganize the publishable `skill-creator-skill` into a progressively disclosed architecture with one thin public router, two explicit entry routes (`create` and `iterate`), and shared internal control/reference modules, while preserving the current lifecycle capabilities and leaving perspective-specific optimization for later tasks.

## Scope

### In

- Make `skills/skill-creator-skill/SKILL.md` a concise router that selects runtime and dispatches to exactly two user-facing routes: create or iterate.
- Add or reorganize progressively disclosed references for the create route, iterate route, shared staged-iteration control, and an analysis-perspective catalog or placeholders.
- Preserve access to the existing problem definition, baseline reproduction, solution hypothesis, candidate construction, composite candidate, evaluation, diagnosis, closure, finalization, and no-skill-needed behaviors.
- Keep reusable creation templates under `assets/skill-templates/` and link them from the appropriate creation references.
- Update local workflow-contract validation so it verifies the new route/reference structure and rejects broken disclosure links.
- Verify all referenced local files resolve and the repository's relevant structural tests pass.

### Out

- Optimizing the substance, ordering, or completeness of individual analysis perspectives.
- Deciding or implementing runtime-weight reductions, prompt-density optimization, fast paths, persistence-schema reduction, or other performance improvements beyond what the structural split strictly requires.
- Redesigning template contents, public metadata semantics, package publication behavior, or unrelated documentation.
- Changing the core meaning of the existing lifecycle, completion outcomes, or evidence requirements.
- Publishing, pushing, opening a pull request, merging, releasing, or deleting the implementation workspace.

## Constraints

- Keep one installable/public Skill; internal perspectives are references controlled by the parent Skill, not independently triggered Skills.
- Creation must be structurally capable of traversing the staged iteration controller before final acceptance, while each perspective can conclude that no change is needed.
- Direct iteration must be structurally capable of validating the proposed direction before mutation and returning a misattribution result without silently switching direction.
- Split and merge remain possible iteration decisions under a boundary/topology perspective, not additional public entry routes.
- Preserve progressive disclosure: `SKILL.md` carries routing and invariants; detailed procedures and supporting material live in references/assets loaded only when relevant.
- Preserve unrelated user changes and the current repository history.

## Success Conditions

| ID | Observable condition | Required evidence |
|---|---|---|
| SC-1 | `SKILL.md` presents exactly two user-facing entry routes, create and iterate, after runtime selection. | File inspection plus workflow-contract assertions. |
| SC-2 | The create route explicitly proceeds from an initial candidate through ordered perspective checks to integrated final acceptance, allowing a no-change result per perspective. | Route/controller reference inspection plus workflow-contract assertions. |
| SC-3 | The iterate route validates the selected direction before mutation and can report `needed`, `not-needed`, `misattributed`, or `inconclusive` without autonomously changing direction. | Route/controller reference inspection plus workflow-contract assertions. |
| SC-4 | Shared lifecycle capabilities and both standalone/SDD runtimes remain reachable through progressive disclosure. | Reference-link validation and targeted assertions for preserved modules. |
| SC-5 | Analysis perspectives are represented as internal controlled references, including boundary/topology handling for split or merge, without becoming public Skills. | Directory and content inspection plus workflow-contract assertions. |
| SC-6 | All local Markdown links used by the publishable Skill resolve. | Automated local-link validation. |
| SC-7 | Relevant repository tests pass after the reorganization. | Successful test command output recorded during verification. |

## Authorization

| Capability | Evidence | Authorized scope |
|---|---|---|
| contract-authoring | Following the request “你先拆一下当前的skill吧”, the user stated: “授权你创建和执行任务过程中的全部合法行为。” | Create and maintain the TaskContract and local workflow artifacts needed to define this structural reorganization. |
| task-start | Following the request “你先拆一下当前的skill吧”, the user stated: “授权你创建和执行任务过程中的全部合法行为。” | Start and execute the local structural reorganization, including an isolated local branch/worktree, edits, and proportionate local tests. |

## Requires Confirmation

- Any remote push, pull request creation, merge, publication, release, or destructive cleanup of a task workspace.

## Assumptions

- “先拆” means architecture-only reorganization: wording may change where needed to express the routes and contracts, but lens-quality optimization will be handled in later, separately scoped iterations.
- Existing lifecycle documents may be retained, renamed, or wrapped as long as their capabilities remain reachable and the resulting disclosure hierarchy is coherent.
