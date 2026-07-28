# Close a Solution

Write `solution-NNN/result.yaml` when the solution is accepted, rejected, superseded, or no longer testable. Reference the sealed solution, tested candidate or complete-bundle revision, evaluation evidence, failure class, conclusion, preserved findings, and lessons for any next solution.

Accept a single solution only when all required root cases show the intended Skill execution, meet their acceptance conditions, satisfy the predeclared baseline comparison as improvement or required preservation, and pass regression coverage. Accept a composite solution only when required component and interface suites pass, impacted path suites pass, and the same complete-bundle revision passes the entire root suite. Record the supporting candidate run and baseline comparison refs. Do not accept from a candidate-only or component-only output with no verified root baseline.

Use `superseded` rather than `rejected` when evidence preserves the core route but requires a new implementation boundary:

- `decomposition-required`: a single candidate must become a coordinator plus independently callable components;
- `composition-revision-required`: a composite candidate needs different component membership, responsibility boundaries, edge contracts, or main topology.

Record the transition reason, evidence, and next zero-padded solution ID. A superseded solution is terminal and immutable; its successor may reuse preserved findings but must create and seal its own solution and, when composite, its own composition manifest.

After writing the result, treat the solution directory as closed and do not modify its hypothesis, candidate, results, or conclusion. The closed state is recorded in `result.yaml`; do not rewrite the sealed `solution.yaml`. A new hypothesis requires a new solution directory.

Return to the router. An accepted solution proceeds to finalization; a rejected or superseded solution proceeds to the recorded successor unless the problem itself must be reopened.
