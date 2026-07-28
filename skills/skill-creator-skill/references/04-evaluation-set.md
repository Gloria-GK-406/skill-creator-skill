# Define or Correct the Shared Evaluation Set

Derive `evaluation/cases.yaml` from the sealed problem and its acceptance criteria. Include:

- positive trigger cases;
- nearby negative trigger cases;
- representative behavior cases;
- cases exposing the dominant failure mode;
- protected adjacent behavior and regression cases;
- holdout cases not used to author the candidate, when practical.

Define each observable pass condition before execution. Version the suite and record its exact case content in each test run so later test edits cannot reinterpret earlier evidence.

For each representative, dominant-failure, or regression case, bind the relevant frozen baseline run path, verified digest, and problem evidence refs. Define `comparison_condition` before candidate execution: state what must improve or remain preserved relative to that baseline. Difference alone is not improvement.

Use the same request and materially equivalent provided artifacts for baseline and candidate runs. If a baseline limitation prevents a fair comparison, fix the evaluation or reopen the problem instead of weakening the comparison after seeing candidate output. Holdout cases may use an independently generated no-Skill baseline that is hidden from candidate authoring.

When correcting a defective evaluation, record why the prior case or condition could not distinguish success. Do not change the Skill solely to satisfy a contaminated or ambiguous test.

This root suite remains authoritative for the user objective regardless of candidate shape. A composite solution may derive component, interface, and path suites inside its own directory, but those suites cannot weaken, replace, or reinterpret root acceptance. For a composite solution, also read [04a-composite-evaluation.md](04a-composite-evaluation.md).
