# Close a Solution

Write `solution-NNN/result.yaml` when the solution is accepted, rejected, or no longer testable. Reference the sealed solution, tested candidate revision, evaluation evidence, failure class, conclusion, preserved findings, and lessons for any next solution.

Accept a solution only when all required cases show the intended Skill execution, meet their acceptance conditions, satisfy the predeclared baseline comparison as improvement or required preservation, and pass regression coverage. Record the supporting candidate run and baseline comparison refs. Do not accept from a candidate-only output with no verified baseline.

After writing the result, treat the solution directory as closed and do not modify its hypothesis, candidate, results, or conclusion. The closed state is recorded in `result.yaml`; do not rewrite the sealed `solution.yaml`. A new hypothesis requires a new solution directory.

Return to the router. An accepted solution proceeds to finalization; a rejected solution proceeds to the next solution hypothesis unless the problem itself must be reopened.
