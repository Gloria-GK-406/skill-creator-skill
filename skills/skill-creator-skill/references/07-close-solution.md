# Close a Solution

Create `solution-NNN/result.yaml` from the bundled asset when the route is terminal.

Bind `solution_ref.sha256`, the exact tested candidate revision and complete manifest, and every supporting run by path and SHA-256. Group run refs under their actual `root`, `component`, `interface`, or `path` scope. An accepted result requires a passing root run owned by this solution for every case in the authoritative ready root suite, all on one candidate revision and manifest. A composite accepted result also binds the composition digest and exact component revisions and cites a passing matching-snapshot run for every case in each required generated-component, interface, and path suite on that same complete-bundle revision.

Record a concise conclusion, preserved findings, lessons, and known limits. Do not duplicate per-run assessments.

Use `superseded` when the core route remains plausible but its implementation boundary must change:

- `decomposition-required` turns a single candidate into a coordinator plus independently callable components;
- `composition-revision-required` changes component membership, responsibility boundaries, edge contracts, or main topology.

Only a superseded result adds `transition` with `reason`, `successor_solution_id`, and digest-bound evidence refs. Other verdicts omit it.

Seal the result with `result.sha256`. The closed solution directory is immutable; do not rewrite `solution.yaml`, candidate revisions, evaluations, runs, or the conclusion. Return to the router for final promotion, a successor solution, or problem reopening.
