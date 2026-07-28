# Define and Seal the Problem

Use only `skill-problem-content.yaml` in this stage. It is the current compact problem model, not an interview transcript, chronological notebook, readiness checklist, or proposed solution. Follow [01a-problem-content-schema.md](01a-problem-content-schema.md) whenever editing it.

## Maintain Canonical Content

Create the file from `assets/skill-problem-content.yaml`. Give each fact one authoritative home:

| Information | Canonical field |
| --- | --- |
| Existing Skill roots, if any | `existing_skills` |
| User outcome, value, and preferences | `objective` |
| Applicable context, included work, and exclusions | `scope` |
| Observed baseline, desired behavior, and dominant gap | `behavior` |
| Frozen pre-change evidence and limitations | `baseline` |
| Whether a Skill intervention should proceed | `skill_decision` |
| Observed or user-confirmed examples and boundaries | `evidence` |
| Environment, safety, compatibility, and protected behavior | `constraints` |
| Future scenarios, decision criteria, and regressions | `acceptance` |
| Only material unknowns still open or explicitly bounded | `open_questions` |

Add optional `subjective_terms`, `user_diagnoses`, or `problem_hypotheses` collections only when the current problem actually has such content. Follow their contracts in `01a`; do not add empty placeholders. Keep intervention mechanisms, Skill structure, and candidate wording out of the problem file.

## Elicit What Is Missing

Start from the user's own evidence and ask one focused group at a time:

1. Establish the observable outcome and value.
2. When `existing_skills` is nonempty, read each Skill and its directly referenced resources, identify its trigger, responsibility boundary, workflow, outputs, and current validations, and preserve an exact snapshot for baseline execution.
3. Ask whether the problem is repeatable, intermittent, or sample-only and obtain the smallest exact request, artifacts, context, and observed failure.
4. Execute [01b-baseline-reproduction.md](01b-baseline-reproduction.md).
5. Obtain the smallest contrast or boundary that resolves the highest-impact unknown, especially for subjective qualities.
6. Clarify applicable scope, exclusions, environment, safety, compatibility, and protected nearby behavior.
7. Separate observed behavior and user judgments from causal diagnoses.
8. Classify the need as corrective or normative and decide whether to collect evidence, proceed, or close without a Skill change.
9. Express future coverage as acceptance scenarios and criteria; do not present a planned scenario as observed evidence.

Do not re-ask an answered question. Integrate its answer and remove it from `open_questions`. Examples reveal a boundary but do not prove a universal prohibition without user confirmation.

## Normalize and Derive Readiness

Before confirmation:

1. Remove placeholders, transcript fragments, obsolete questions, duplicate prose, empty optional sections, and solution content.
2. Ensure evidence and scenario IDs are unique and all typed references resolve.
3. Ensure the baseline references sealed digest-bound runs and states material limits.
4. Ensure a corrective intervention has demonstrated failure evidence; ensure a normative intervention has confirmed standalone contract value or challenge evidence.
5. Ensure criteria distinguish success from merely different output, define comparisons, and protect valid nearby behavior.
6. Set `status: awaiting-confirmation` and run `ruby scripts/validate_workspace.rb <problem-directory>`.

The validator derives readiness from the canonical content. Fix reported content gaps; never copy those derived checks back into a `readiness` mapping.

Show the user a compact synthesis of the problem, evidence boundary, acceptance, and bounded uncertainty. Ask them to correct it or confirm the semantic revision.

## Seal or Reopen

After confirmation:

1. Add `confirmation_ref`, set `status: sealed`, and change no other semantic content.
2. Write `skill-problem-content.sha256` in standard checksum format and verify it.
3. Verify every referenced baseline run checksum and artifact manifest.
4. Run the workspace validator again. Proceed only when it returns `VALID current workspace`.

Do not modify a sealed problem. If later evidence changes its objective, boundary, baseline, or acceptance, preserve the sealed YAML and checksum under `problem-history/revision-NNN/`, increment `revision`, set `status: reopened`, update and reconfirm it, then seal again. Preserve evaluation revisions bound to the old problem under `evaluation/revisions/`. Existing solutions remain bound to the historical revision and digest and become inactive; never rewrite or resume them. After sealing the new problem and root evaluation, create the next solution ID.

A known 0.1–0.5 workspace may remain `SUPPORTED LEGACY` for audit or unchanged routing. Reopen it into the current contract before new semantic solution work when its baseline or Skill decision is incomplete. Never silently rewrite it.
