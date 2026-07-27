# Test the Candidate

For each run, create `solution-NNN/results/run-NNN/` and complete `test-run.yaml`.

Use a fresh subagent or independent session when available. Provide only the candidate Skill, test request, and normal task-local artifacts. Do not reveal the expected answer, suspected defect, previous verdict, or solution rationale unless the real user experience would include it.

Before execution, preserve the exact tested Skill in `candidate-snapshot/` or reference an immutable revision. Record a SHA-256 manifest for its files.

Observe external evidence: questions, files read, tool calls, state transitions, produced artifacts, stopping behavior, and final results. Do not use private chain-of-thought as evidence. Store raw outputs and logs in `artifacts/` and record the verdict in `test-run.yaml`.

After recording the run, return to the router. Do not edit the candidate until the failure has been classified.
