# Close the Task Without a Skill Change

Use this terminal path only when the sealed problem has `skill_decision.disposition: no-skill-needed`.

1. Verify the problem and baseline run checksums and confirm the decision is supported by controlled evidence rather than an inconclusive or mismatched attempt.
2. Create root `result.yaml` from `assets/no-skill-result.yaml`.
3. Bind `problem_ref` to the sealed problem and list only concrete conditions that should trigger reconsideration.
4. Seal with `result.sha256` and run the workspace validator.

Do not create a solution directory, root `skill/`, or root `bundle/`. This is a successful conclusion that no new Skill or modification currently has demonstrated incremental value, not a claim that the behavior can never occur.
