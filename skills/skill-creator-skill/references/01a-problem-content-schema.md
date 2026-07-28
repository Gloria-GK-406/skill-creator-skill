# Problem Content Schema Contract

Use this contract while editing `skill-problem-content.yaml`. Treat field types, empty-value meanings, ID namespaces, and reference targets as constraints rather than suggestions.

## Contents

- [Global Conventions](#global-conventions)
- [Identity and Lifecycle](#identity-and-lifecycle)
- [Readiness](#readiness)
- [Objective and Scope](#objective-and-scope)
- [Behavior Gap](#behavior-gap)
- [Baseline Reproduction](#baseline-reproduction)
- [Skill Need Decision](#skill-need-decision)
- [Subjective Terms](#subjective-terms)
- [Evidence](#evidence)
- [Diagnoses and Problem Hypotheses](#diagnoses-and-problem-hypotheses)
- [Constraints](#constraints)
- [Acceptance](#acceptance)
- [Open Questions](#open-questions)
- [Solution Exclusion](#solution-exclusion)
- [Reference Integrity Check](#reference-integrity-check)

## Global Conventions

- Replace every angle-bracket placeholder before confirmation.
- Use `[]` only to mean “confirmed to contain no items.” Do not use an empty list for “not investigated.” Represent a material unknown in `open_questions`.
- Keep unresolved or bounded uncertainty only in `open_questions`. Do not embed uncertainty words in otherwise confirmed fields.
- Give every internal object a unique lowercase hyphenated ID using its namespace:

  | Object | ID form |
  | --- | --- |
  | Evidence case | `case-NNN` |
  | User diagnosis | `diagnosis-NNN` |
  | Agent problem hypothesis | `hypothesis-NNN` |
  | Planned acceptance scenario | `scenario-NNN` |
  | Acceptance criterion | `criterion-NNN` |
  | Open question | `question-NNN` |
  | Negative-trigger case | `negative-trigger-NNN` |

- Treat fields ending in `_refs` as typed foreign keys. Every referenced ID must exist in an allowed target collection. Do not use an ID merely because its subject is related.
- Treat `source_ref`, `user_confirmation_ref`, and similar provenance fields as references to an external message, file, trace, or artifact. They are not internal foreign keys unless explicitly stated.
- Prefer references over duplicated prose. A summary may synthesize referenced evidence but must not introduce unsupported facts.

## Identity and Lifecycle

| Field | Meaning and use |
| --- | --- |
| `schema_version` | Version of this schema contract. Use the version in the bundled template. |
| `problem_id` | Stable lowercase-hyphenated identity for the problem across revisions. Do not change it when reopening. |
| `revision` | Positive integer for the problem definition. Increment only when reopening a previously sealed problem. |
| `last_updated` | ISO-8601 timestamp of the most recent file update. |
| `lifecycle.status` | Current state: `draft`, `awaiting-confirmation`, `sealed`, `reopened`, or `blocked`. Set from observable process state. |
| `lifecycle.sealed_at` | ISO-8601 timestamp written only when sealed; otherwise use an empty string. |
| `lifecycle.user_confirmation_ref` | External reference to the message or artifact that confirms this semantic revision. Populate only after confirmation. |

Do not modify semantic fields after `sealed`. Reopen through the revision procedure instead.

## Readiness

Set each Boolean from the normalized YAML itself. Do not set readiness from confidence or conversation progress.

| Field | Set to `true` only when |
| --- | --- |
| `content_is_current_state_not_transcript` | Answered questions, obsolete notes, and conversation history have been integrated or removed. |
| `field_ownership_is_consistent` | Each fact has one canonical home and all typed references resolve to allowed targets. |
| `objective_is_concrete` | The desired outcome and user-visible value are specific enough to distinguish success. |
| `responsibility_boundary_is_concrete` | Users, contexts, included tasks, non-goals, constraints, and responsibility limits are resolved or explicitly bounded. |
| `baseline_has_evidence` | At least one concrete observed output, trace, artifact, or controlled observation supports the baseline. A complaint alone does not qualify. |
| `baseline_is_established` | Baseline status is `reproduced`, `reproducible-sample`, or `not-reproduced` after a controlled attempt; accepted runs use no candidate Skill or an exact supplied sample; every digest verifies; evidence refs resolve to concrete cases; and limitations are recorded. |
| `desired_behavior_is_observable` | The desired behavior or normative requirement is externally inspectable, not an internal intention. |
| `representative_cases_exist` | Evidence includes enough failure, success or contrast, and boundary material to define the dominant gap. A planned scenario is not existing evidence. |
| `subjective_terms_are_grounded` | Every material subjective term is tied to confirmed evidence and observable indicators, or the term remains in an open question. |
| `material_unknowns_are_resolved_or_bounded` | No material unknown exists outside `open_questions`, and every retained question is either actionable `open` or explicitly accepted as `bounded`. |
| `acceptance_is_testable` | Criteria specify valid scenarios, observable conditions, evaluation methods, thresholds when needed, negative triggers, and regressions. |
| `skill_need_is_resolved` | `skill_need.basis` is `corrective` or `normative`, disposition is `proceed-to-solution` or `no-skill-needed`, its rationale is supported by baseline evidence and user value, and the user confirmed the decision. |
| `no_solution_content` | No intervention, instruction wording, Skill structure, or candidate design appears in the problem file. |
| `user_confirmed_current_revision` | The user has confirmed the normalized semantic content of this revision. Set only while sealing. |

Use `readiness.blocking_items` as a list of `question-*` IDs whose `open` status prevents confirmation. Use `[]` only when no open question blocks confirmation. Do not place prose or answered-question IDs here.

## Objective and Scope

| Field | Meaning and use |
| --- | --- |
| `objective.desired_outcome` | Concise statement of what must become reliably true for the user. Describe the outcome, not the mechanism. |
| `objective.why_it_matters` | User-visible cost of the current gap or value of closing it. |
| `objective.user_preferences` | Confirmed quality judgments and trade-offs the result must respect. Do not duplicate scope items or evidence excerpts. |
| `scope.target_users` | People or roles for whom the Skill is intended. `[]` means no special user restriction, not unknown. |
| `scope.target_contexts` | Situations, domains, content types, or operating contexts where the behavior is expected. |
| `scope.in_scope` | Tasks or outcomes the Skill is responsible for. |
| `scope.non_goals` | Explicitly excluded tasks, contexts, outcomes, or interpretations. Do not put protected valid behavior here; use `constraints.protected_adjacent_behavior`. |

## Behavior Gap

| Field | Meaning and use |
| --- | --- |
| `behavior_gap.baseline_without_skill.summary` | Observable recurring behavior before the proposed Skill. Avoid causal speculation. |
| `behavior_gap.baseline_without_skill.evidence_refs` | One or more `case-*` IDs from `evidence.cases` that demonstrate the baseline. |
| `behavior_gap.desired_behavior.summary` | Observable behavior that should differ after the Skill. Do not specify how instructions will cause it. |
| `behavior_gap.desired_behavior.evidence_refs` | `case-*` IDs showing accepted outcomes, contrasts, or boundaries supporting the desired behavior. |
| `behavior_gap.dominant_observed_failure` | The single most consequential recurring deviation that organizes the problem. Use one synthesized statement. |

For a normative request with no observed failure, state that no failure was observed in `baseline_without_skill.summary`, describe the required behavior in `desired_behavior.summary`, and leave `dominant_observed_failure` as an empty string. Do not invent a defect to justify the Skill.

## Baseline Reproduction

`baseline_reproduction` summarizes immutable evidence stored under `baseline/run-NNN/`; it does not embed raw outputs.

| Field | Meaning and use |
| --- | --- |
| `reproducibility_claim` | User-reported frequency: `unknown`, `repeatable`, `intermittent`, or `sample-only`. This claim is not itself proof. |
| `user_statement_ref` | External reference to the user's reproducibility statement or supplied sample. |
| `status` | `not-attempted`, `reproduced`, `reproducible-sample`, `not-reproduced`, `inconclusive`, or `blocked`. The first and last two are unresolved; `not-reproduced` is a valid established observation, not proof that no problem can ever occur. |
| `runs` | Accepted baseline run records, each containing `run_ref`, `sha256`, and `outcome`. Use paths under `baseline/run-NNN/`. |
| `evidence_refs` | `case-*` IDs from `evidence.cases` that summarize the accepted baseline behavior. |
| `limitations` | Material mismatch, intermittency, or coverage limit that later comparisons must preserve. Use `[]` only when none exists. |

The accepted run must use a fresh subagent or independent session without the candidate Skill, or use `supplied-sample` with an exact preserved input/output pair. A `not-reproduced` conclusion requires controlled attempts under representative conditions and an explicit record of their limits. Do not mark a general complaint or planned scenario as established evidence.

## Skill Need Decision

Keep `skill_need` compact:

| Field | Meaning and use |
| --- | --- |
| `basis` | `corrective` for repairing a demonstrated behavior gap; `normative` for enforcing or packaging an explicit user-required behavior contract. Use `unclassified` only while investigating. |
| `disposition` | `undecided`, `collect-more-evidence`, `proceed-to-solution`, or `no-skill-needed`. Only the last two resolve the stage. |
| `rationale` | One concise evidence-backed reason why a Skill has sufficient expected value or why no intervention is warranted. Do not place a solution design here. |

For a corrective basis, use `proceed-to-solution` only when a reproduced failure or exact historical sample demonstrates a material gap. Otherwise collect more evidence or conclude no Skill is needed.

For a normative basis, reproduction of a prior failure is not required. Proceed only when the user confirms that the durable behavior contract itself has value or representative challenge cases demonstrate risk. If no-Skill behavior already satisfies the requirement and codifying it has no independent value, use `no-skill-needed`.

## Subjective Terms

Each `subjective_terms` item uses:

| Field | Meaning and use |
| --- | --- |
| `term` | The user's material subjective word, such as “natural” or “professional.” |
| `user_meaning` | Current meaning derived from and confirmed against the user's evidence. |
| `observable_indicators` | Inspectable signs that the user's intended quality is present. |
| `counter_indicators` | Inspectable signs that it is absent or distorted. |
| `evidence_refs` | Supporting `case-*` IDs from `evidence.cases`. |
| `status` | `unresolved`, `provisional`, or `confirmed`. Seal only with material terms confirmed. |

Do not mark a term `confirmed` from the Agent's ordinary-language interpretation alone.

## Evidence

Each `evidence.cases` item is an observed or user-confirmed case, not a future test plan.

| Field | Meaning and use |
| --- | --- |
| `id` | Unique `case-NNN` ID. |
| `kind` | `failure`, `success`, `contrast`, or `boundary`. Use `contrast` when one case intentionally contains a rejected and accepted version under comparable conditions. |
| `source_ref` | External provenance: user message, file, output, trace, or artifact. |
| `input_or_context` | Conditions necessary to interpret the behavior and judgment. |
| `observed_behavior` | Actual relevant output or action. Do not place a hypothetical future result here. |
| `user_judgment` | What the user accepted, rejected, or distinguished, including the reason when known. |
| `desired_difference` | Observable change or preservation implied by the judgment. |
| `status` | `provisional`, `user-confirmed`, or `rejected`. |

Do not fabricate an evidence case to fill coverage. Use `acceptance.planned_scenarios` for coverage that must be tested later.

## Diagnoses and Problem Hypotheses

Each `user_diagnoses` item uses `id`, `claim`, `evidence_refs`, and `status`:

- Use a `diagnosis-NNN` ID.
- Record a causal explanation proposed by the user, not a preference or judgment.
- Point `evidence_refs` only to `case-*` IDs.
- Use status `unverified`, `supported`, or `contradicted`.

Each `problem_hypotheses` item uses `id`, `claim`, `predicts`, `evidence_for`, `evidence_against`, and `status`:

- Use a `hypothesis-NNN` ID.
- Record an Agent-derived explanation of the behavior gap, not an intervention proposal.
- Express `predicts` as observable consequences that could distinguish the explanation.
- Point `evidence_for` and `evidence_against` only to `case-*` IDs.
- Use status `untested`, `testing`, `supported`, `rejected`, or `superseded`.

Leave either collection as `[]` when no causal claim is needed. Do not invent a diagnosis merely to fill the schema.

## Constraints

| Field | Meaning and use |
| --- | --- |
| `constraints.tools_and_environment` | Confirmed tool, runtime, file, platform, or operating restrictions. |
| `constraints.safety_and_authority` | Actions the Skill must avoid or authority it must not assume. |
| `constraints.compatibility` | Existing interfaces, formats, workflows, or behaviors the result must remain compatible with. |
| `constraints.protected_adjacent_behavior` | Valid nearby behavior that a fix could accidentally damage and must preserve. Reference corresponding boundary cases in acceptance when available. |

## Acceptance

### Planned scenarios

Use `acceptance.planned_scenarios` for a scenario that must be executed during evaluation but is not existing evidence.

| Field | Meaning and use |
| --- | --- |
| `id` | Unique `scenario-NNN` ID. |
| `purpose` | Why this scenario is necessary to distinguish success, cover scope, or close a bounded gap. |
| `input_or_context` | Required properties of the future test input without inventing its result. |
| `expected_observation` | What must be observed or compared; do not predeclare an unsupported actual outcome. |
| `origin_question_refs` | Zero or more `question-*` IDs from `open_questions` explaining a bounded evidence gap. |
| `status` | Use `planned` during problem definition. Later stages may copy or bind it to an executed evaluation case without rewriting the sealed problem. |

A planned scenario does not satisfy `baseline_has_evidence` or `representative_cases_exist`.

### Criteria

Each `acceptance.criteria` item uses:

| Field | Meaning and use |
| --- | --- |
| `id` | Unique `criterion-NNN` ID. |
| `scenario_refs` | IDs from `evidence.cases`, `acceptance.planned_scenarios`, or `acceptance.negative_trigger_cases` only. Never reference a diagnosis, hypothesis, criterion, or open question. |
| `observable_condition` | Condition that distinguishes success from a merely different result; include thresholds and hard-failure rules where needed. |
| `evaluation_method` | Comparison, inspection, execution, or user judgment used to decide the condition. |

Use an `acceptance.planned_scenarios` item when a criterion needs future coverage. If an open question motivates that coverage, link the planned scenario to it with `origin_question_refs`; do not put the question ID in `scenario_refs`.

### Negative triggers and regressions

Each `acceptance.negative_trigger_cases` item uses:

| Field | Meaning and use |
| --- | --- |
| `id` | Unique `negative-trigger-NNN` ID. |
| `input_or_context` | Request or context where the Skill must not activate. |
| `expected_observation` | Observable non-trigger behavior. |

Use `acceptance.regression_cases` as a list of `case-*` or `scenario-*` IDs representing protected behavior that must not regress. Referenced evidence cases should have `kind: boundary` unless a documented reason requires another kind.

## Open Questions

Retain only questions that remain open or are explicitly bounded.

| Field | Meaning and use |
| --- | --- |
| `id` | Unique `question-NNN` ID. |
| `question` | Material unknown that could change the problem boundary or acceptance. |
| `why_it_matters` | Decision affected by the answer. |
| `next_probe` | Smallest future question or observation that can resolve it. |
| `status` | `open` or `bounded`. Remove the item after an answer is integrated. |
| `accepted_bound` | Required only for `bounded`; record the user-accepted limit, fallback, or consequence of remaining uncertain. |

An open question is not evidence, a scenario, or an acceptance result. Other fields may reference it only where this contract explicitly permits `question-*` IDs.

## Solution Exclusion

Keep `solution_exclusions.note` unchanged. It marks the responsibility boundary of this file: record no intervention mechanism, candidate wording, Skill structure, or implementation choice.

## Reference Integrity Check

Before requesting confirmation, verify all of the following:

1. Every internal ID is unique and uses the correct namespace.
2. Every typed reference resolves to an existing object in an allowed target collection.
3. No `scenario_refs` value starts with `question-`, `diagnosis-`, `hypothesis-`, or `criterion-`.
4. Every `origin_question_refs` and `readiness.blocking_items` value resolves to `open_questions`.
5. Every baseline, desired-behavior, subjective-term, diagnosis, and hypothesis evidence reference resolves to `evidence.cases`.
6. Every regression reference resolves to a boundary `case-*` or a planned `scenario-*`.
7. No planned scenario is presented as observed evidence.
8. No answered or obsolete question remains.
9. Every `baseline_reproduction.evidence_refs` value resolves to `evidence.cases`, every accepted run path exists, and its recorded SHA-256 verifies.
10. `readiness.baseline_is_established` is false unless status is `reproduced`, `reproducible-sample`, or controlled `not-reproduced`, and each accepted execution confirms `skill_loaded: false` or `mode: supplied-sample`.
11. `readiness.skill_need_is_resolved` is false for `undecided` or `collect-more-evidence`, or when basis, rationale, evidence, and user confirmation do not support the chosen terminal disposition.
12. A corrective `proceed-to-solution` has failure evidence; a normative `proceed-to-solution` has confirmed standalone contract value or challenge evidence; `no-skill-needed` has evidence showing insufficient incremental value.

Do not seal while any integrity check fails.
