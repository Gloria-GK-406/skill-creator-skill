# Test the Candidate

For each run, create `solution-NNN/results/run-NNN/` and complete `test-run.yaml`.

Use a fresh subagent for each independent candidate run when subagents are available; otherwise use a fresh independent session and record that limitation. Present the task as normal work using the candidate Skill at its snapshot path. Do not ask the subagent to review or test the Skill.

Provide only the candidate Skill, exact test request, and normal task-local artifacts. Do not reveal the baseline output, hidden comparison condition, expected answer, suspected defect, previous verdict, or solution rationale unless the real user experience would include it.

Before execution, preserve the exact tested Skill in `candidate-snapshot/` or reference an immutable revision. Record a SHA-256 manifest for its files.

Keep the request, supplied artifacts, model, tools, and material conditions equivalent to the bound baseline. If equivalence cannot be maintained, mark the comparison `incomparable` rather than claiming improvement.

Observe external evidence: Skill activation, whether its required process was followed, questions, files read, tool calls, state transitions, produced artifacts, stopping behavior, and final results. Do not use private chain-of-thought as evidence. Store raw outputs and logs in `artifacts/`.

After execution, evaluate three questions separately:

1. Did the candidate Skill activate when it should and did the Agent follow its material instructions?
2. Did the result meet the case's predeclared observable pass condition?
3. Did the result satisfy the predeclared comparison condition against the frozen baseline without damaging protected behavior?

Record `observations.skill_execution`, `acceptance_assessment`, and `baseline_comparison` before the overall verdict. A run passes only when the required Skill behavior was followed, acceptance was met, and the comparison condition was satisfied as improvement or required preservation. For subjective comparisons, show the baseline and candidate outputs to the user without disclosing which mechanism produced which output when practical, then preserve their judgment reference.

After recording the run, return to the router. Do not edit the candidate until the failure has been classified.
