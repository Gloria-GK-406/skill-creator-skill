# Close the Task Without Creating a Skill

Use this terminal path only when the sealed problem records `skill_need.disposition: no-skill-needed` and the user confirmed that disposition.

1. Verify the problem checksum and every referenced baseline run checksum.
2. Confirm the decision is supported by controlled no-Skill evidence and does not merely reflect an inconclusive or mismatched reproduction attempt.
3. Copy `assets/no-skill-result.yaml` to the root `result.yaml`.
4. Record the corrective or normative basis, baseline runs, decisive evidence, concise rationale, and concrete conditions that should trigger reconsideration.
5. Do not create a solution directory, root `skill/`, or root `bundle/`. If one already exists from an earlier problem revision, preserve it as historical evidence but do not present it as the outcome of this revision.

Complete the task with outcome `no-skill-needed`. This is a successful decision that no intervention currently has demonstrated incremental value, not a claim that the reported behavior can never occur.
