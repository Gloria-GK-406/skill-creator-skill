# Problem Content Contract

Use this contract for `skill-problem-content.yaml` schema `0.6`. The file is primarily Agent-facing, while identity, lifecycle, typed references, and checksums are deterministic boundaries.

## Conventions

- Omit an optional collection when the problem has no corresponding content; do not store empty compatibility slots.
- Use `[]` only when an always-present collection was investigated and currently contains no items.
- Keep unresolved material uncertainty only in `open_questions`.
- Use unique IDs: `case-NNN`, `scenario-NNN`, `criterion-NNN`, `question-NNN`, and optional `diagnosis-NNN` or `hypothesis-NNN`.
- Treat fields ending in `_refs` as typed internal references unless the field explicitly names an external source.
- Prefer references over duplicated prose, but keep short summaries that materially guide the next Agent action.

## Identity and Status

| Field | Consumer |
| --- | --- |
| `schema_version` | Selects the current or supported-legacy validator. |
| `problem_id` | Keeps one identity across reopened revisions. |
| `revision` | Distinguishes reconfirmed semantic problem versions. |
| `status` | Routes draft, confirmation, sealed, reopened, and blocked work. |
| `confirmation_ref` | Binds a sealed semantic revision to explicit user confirmation; omit before sealing. |

Readiness is derived. Never add `readiness`, `last_updated`, constant exclusion notes, or a second lifecycle object.

## Existing Skill Targets

`existing_skills` is an always-present shallow list of Skill root paths. Leave it empty when creating a Skill. For modification, list the actual Skill roots whose current behavior will form the baseline. The router and baseline stage consume this list; it is not a lifecycle decision and does not imply patch, rewrite, split, or merge.

## Core Sections

### `objective`

- `outcome`: observable result the user needs.
- `value`: user-visible reason it matters.
- `preferences`: confirmed quality or trade-off judgments; do not duplicate scope.

### `scope`

- `applies_to`: users, contexts, domains, or situations where the Skill is expected.
- `includes`: responsibilities the Skill owns.
- `excludes`: responsibilities or interpretations it does not own.

### `behavior`

- `baseline`: observable behavior without a Skill for creation, or with the frozen current Skill for modification, without causal speculation.
- `desired`: observable change or preservation.
- `dominant_gap`: one organizing deviation; use an empty string for a normative contract with no observed failure.

### `baseline`

- `claim`: `unknown`, `repeatable`, `intermittent`, or `sample-only`.
- `status`: `not-attempted`, `reproduced`, `reproducible-sample`, `not-reproduced`, `inconclusive`, or `blocked`.
- `runs`: sealed records with `path`, `sha256`, and `outcome`.
- `evidence_refs`: `case-*` IDs summarizing accepted observations.
- `limits`: material coverage or environment limitations.

### `skill_decision`

- `basis`: `unclassified`, `corrective`, or `normative`.
- `disposition`: `undecided`, `collect-more-evidence`, `proceed-to-solution`, or `no-skill-needed`.
- `rationale`: one evidence-backed reason; never include implementation design.

### `evidence`

Each item contains `id`, `kind` (`failure`, `success`, `contrast`, or `boundary`), external `source_ref`, `context`, actual `observation`, and user `judgment`. Add `desired_difference` only when the judgment does not already state it clearly. Evidence is observed or explicitly user-confirmed; future test inputs belong in acceptance.

### Optional causal and subjective content

Add only when material:

- `subjective_terms`: `term`, confirmed `meaning`, observable `indicators`, `counter_indicators`, `evidence_refs`, and `status`.
- `user_diagnoses`: user-originated causal claim with evidence and status.
- `problem_hypotheses`: Agent-originated causal claim with distinguishing predictions, evidence for/against, and status.

Keep user and Agent causal claims separate. Omit these keys entirely when no such claim is needed.

### `constraints`

Keep shallow string lists for `environment`, `safety`, `compatibility`, and `protected_behavior`. Protected behavior is valid nearby behavior a fix must not damage; exclusions are work the Skill does not own.

### `acceptance`

`scenarios` unifies positive, negative-trigger, representative, dominant-failure, regression, and holdout cases. Each item has `id`, `kind`, `context`, and `expected`. Add `origin_question_refs` only when a bounded question motivates the future coverage.

Each `criteria` item has `id`, `scenario_refs`, observable `condition`, and evaluation `method`. References may target `case-*` evidence or `scenario-*` future coverage, never questions or hypotheses. `regression_refs` identifies boundary evidence or scenarios that must remain valid.

### `open_questions`

Each item has `id`, `question`, `why_it_matters`, and `status` (`open` or `bounded`). Add `accepted_bound` only for bounded uncertainty. Remove answered questions instead of keeping history.

## Derived Seal Gate

The validator decides readiness from content. A current problem cannot seal unless:

- objective, value, scope, baseline, desired behavior, and responsibility boundary are concrete;
- baseline status is established and every referenced run and artifact digest verifies;
- evidence, acceptance scenarios, and criteria are nonempty and internally referenced correctly;
- no open question remains;
- the Skill decision is `proceed-to-solution` or `no-skill-needed` with a supported rationale;
- a corrective intervention has failure evidence, while a normative intervention has confirmed contract value or challenge evidence;
- `confirmation_ref` exists and the problem checksum verifies.

Fix canonical content when this gate fails. Do not add a Boolean that merely claims the condition is true.
