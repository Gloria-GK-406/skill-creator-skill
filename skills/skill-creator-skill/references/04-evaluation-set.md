# Define or Correct the Shared Evaluation Set

Derive `evaluation/cases.yaml` from the sealed problem and its acceptance criteria. Include:

- positive trigger cases;
- nearby negative trigger cases;
- representative behavior cases;
- cases exposing the dominant failure mode;
- protected adjacent behavior and regression cases;
- holdout cases not used to author the candidate, when practical.

Define each observable pass condition before execution. Version the suite and record its exact case content in each test run so later test edits cannot reinterpret earlier evidence.

When correcting a defective evaluation, record why the prior case or condition could not distinguish success. Do not change the Skill solely to satisfy a contaminated or ambiguous test.
