# 元能力与生命周期型模板

适用于创建、诊断、更新或治理其他 Skill、模板、规则集等能力对象。它必须先建立中性问题模型，再决定生命周期动作。

```markdown
---
name: {meta-skill-name}
description: {State which capability objects this skill creates or updates, supported lifecycle actions, and the prompts that should invoke it.}
---

# {Skill Title}

Create, diagnose, or evolve {capability object} from evidence while preserving validated behavior.

## Supported Lifecycle Actions

- Create a new object.
- Make no change when evidence does not justify one.
- Patch a bounded defect.
- Rewrite a section or the full object.
- Split responsibilities with distinct triggers or acceptance boundaries.
- Merge genuinely duplicate objects.
- Change evaluation evidence instead of production instructions when the implementation is not at fault.

## Build a Neutral Problem Model

Separate:

- objective and representative use cases;
- observable successes and failures;
- user goals and preferences;
- user diagnoses and proposed solutions;
- hypotheses with supporting and conflicting evidence;
- constraints, non-goals, acceptance criteria, and material unknowns.

Do not let repetition, urgency, frustration, or confidence increase the evidentiary weight of a diagnosis.

## Inspect the Baseline

For an existing object:

1. Read its current instructions and directly referenced resources.
2. Identify its trigger, responsibility boundary, workflow, outputs, and tests.
3. Compare observed behavior with the intended acceptance criteria.
4. Preserve unrelated user changes and already validated behavior.

## Choose the Lifecycle Action

- Choose no change when the failure is accidental, unsupported, or outside scope.
- Patch when the structure is sound and one transferable gap is isolated.
- Rewrite when the core perspective, decomposition, trigger, or workflow order is wrong.
- Split when one object contains independently triggered responsibilities or incompatible permission boundaries.
- Merge when separate objects duplicate triggers, workflow, and acceptance criteria without useful isolation.

Record the evidence that makes the chosen action preferable to the nearest alternative.

## Authoring Rules

- Keep the final object focused on future execution, not the history of the conversation.
- Remove apologies, blame, obsolete rules, temporary rationales, and case-specific wording.
- Put always-required instructions in the main file.
- Put conditional knowledge in directly linked references.
- Put deterministic repeated operations in tested scripts.
- Create only resource directories that contain useful content.

## Validation

Validate at the levels relevant to the object:

1. Structure and metadata.
2. Positive and negative triggering.
3. Representative success behavior.
4. Known failure regression.
5. Adjacent behavior that must remain unchanged.
6. Pressure invariance for semantically equivalent inputs.

Do not claim improvement from format validation alone.

## Completion and Handoff

Return the chosen lifecycle action, changed artifacts, preserved boundaries, validation evidence, and remaining uncertainty. If the problem model is insufficient, return to clarification rather than filling material assumptions silently.
```

该模板适合当前 Skill Creator 的核心，但最终实现可能由路由型入口编排“诉求分析、编写、更新、评估”等专用 Skill。是否拆分应由触发、权限和验收边界决定。
