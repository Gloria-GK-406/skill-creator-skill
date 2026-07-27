# Define and Seal the Problem

Use only `skill-problem-content.yaml` in this stage. The file is the current, compact model of the problem the Skill must solve; it is not an interview transcript, a chronological notebook, or a proposed solution. Read and follow [01a-problem-content-schema.md](01a-problem-content-schema.md) whenever creating, updating, normalizing, or validating this YAML.

## Maintain the Problem Model

Create the file from `assets/skill-problem-content.yaml`, then update it after each material user answer or inspected artifact. Preserve source references so claims can be traced without copying the full conversation into YAML.

Give each fact one authoritative home:

| Information | Canonical field |
| --- | --- |
| Outcome, value, and user-selected qualities | `objective` |
| Intended users, contexts, included work, and non-goals | `scope` |
| Observed baseline and desired observable difference | `behavior_gap` |
| Meaning of subjective words such as “natural” | `subjective_terms` |
| Concrete failures, successes, contrasts, and boundaries | `evidence.cases` |
| User explanations of cause | `user_diagnoses` |
| Agent explanations of cause, without intervention ideas | `problem_hypotheses` |
| Environmental limits and behavior that must not regress | `constraints` |
| Observable pass conditions and evaluation methods | `acceptance` |
| Only material unknowns that are still open or explicitly bounded | `open_questions` |

Reference an item by ID from other fields instead of restating it. Empty means intentionally none; unknown means unresolved and therefore requires an `open_questions` item. Do not hide uncertainty in phrases such as “possibly,” “to be decided,” or “as appropriate” outside `open_questions`.

## Elicit What Is Missing

Start from the user's own evidence. Do not anchor them with a generic failure taxonomy before inspecting what they rejected or accepted.

1. Record the desired outcome and why it matters.
2. Establish the observable behavior without the proposed Skill. `baseline_has_evidence` requires at least one concrete output, trace, artifact, or controlled observation; a general complaint alone is not enough.
3. Ask for the smallest contrast that resolves the highest-impact unknown. For a subjective term, prefer a rejected example plus the reason for rejection and an accepted or improved contrast.
4. Identify the desired observable difference without prescribing how the Skill will cause it.
5. Clarify scope, non-goals, environmental constraints, and adjacent behavior that must remain valid.
6. Separate user goals and judgments from causal diagnoses. Mark Agent-derived explanations as hypotheses, not facts.
7. Turn the confirmed boundary into acceptance criteria that name scenarios, observable conditions, evaluation methods, and regressions.

Ask one focused group of closely related questions at a time. Do not re-ask an answered question. When an answer arrives, integrate it into its canonical field and remove the question; keep a question only while it is `open` or when the user explicitly accepts a bounded unknown.

Urgency, repetition, confidence, praise, and blame do not increase evidentiary weight. Examples reveal the user's boundary but do not automatically prove a universal rule. In particular, do not turn rejection of one construction into a blanket prohibition unless the user confirms that scope.

## Normalize Before Confirmation

When the material boundary appears complete, normalize the YAML before asking for confirmation:

1. Remove template placeholders, answered questions, obsolete questions, interview notes, and duplicate statements.
2. Merge repeated evidence only when the contexts and user judgments are materially the same; otherwise preserve them as distinct cases.
3. Populate `objective.user_preferences` with every confirmed quality preference, or leave it as `[]` only when the user has no additional preference.
4. Ensure unresolved content exists only in `open_questions`; every `bounded` question states the accepted bound and its consequence.
5. Ensure each subjective term is grounded in evidence and marked `confirmed`, or keep it open.
6. Ensure target users and contexts are concrete. Use `[]` only to mean no special restriction, never “not asked yet.”
7. Ensure acceptance distinguishes success from merely different output and protects confirmed boundary behavior.
8. Remove all intervention mechanisms, Skill organization, instruction wording, and candidate design.
9. Set the readiness flags from the normalized content, not from conversational confidence.
10. Validate every ID and reference against the schema contract. Reject dangling references, duplicate IDs, and references to the wrong object type. In particular, `scenario_refs` must never point to `open_questions`; create an `acceptance.planned_scenarios` item and reference its `scenario-*` ID instead.

Set `lifecycle.status` to `awaiting-confirmation`. Show the user a compact synthesis of the normalized problem, its acceptance boundary, and any bounded unknowns. Ask them to correct material misunderstandings or confirm this semantic revision. If they correct it, update and normalize again before requesting confirmation.

## Seal the Problem

Seal only when every readiness flag is true, `blocking_items` is empty, and the user confirms the normalized semantic content of the current revision.

1. Record the confirmation reference, set `user_confirmed_current_revision` to `true`, set `lifecycle.status` to `sealed`, and record `sealed_at`. Do not change any other semantic field after confirmation.
2. Stop editing the file.
3. Write a standard SHA-256 checksum line to `skill-problem-content.sha256`:

   ```text
   <sha256><two spaces>skill-problem-content.yaml
   ```

4. Verify the checksum, and require every solution to reference the sealed revision and digest.

Do not begin a solution before this seal exists.

If later evidence shows that the sealed problem is materially wrong, stop the active solution. Copy the sealed YAML and checksum into `problem-history/`, increment the root problem revision, set its status to `reopened`, correct and reconfirm it, then seal it again. Never silently rewrite a sealed problem. Existing solutions remain bound to the earlier revision and digest.
