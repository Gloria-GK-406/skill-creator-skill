# Define or Correct the Root Evaluation

Derive a small evaluation set from the confirmed problem before judging a candidate. Persist it through the selected runtime rather than creating a parallel case protocol.

Cover only what changes the decision:

- positive and negative trigger boundaries;
- representative normal behavior;
- the dominant reproduced failure or supplied sample;
- protected nearby behavior and regressions;
- a practical holdout when overfitting is plausible.

For each case, establish before execution the normal request and inputs, relevant baseline observation, observable pass condition, improvement or preservation condition, and protected behavior. Use materially equivalent conditions for baseline and candidate. Correct a contaminated or ambiguous case instead of weakening it after seeing output.

## Decide Whether Automation Is Worthwhile

Automate a regression check only when all are true:

1. It protects important observable behavior rather than wording or incidental structure.
2. A later unnoticed regression is plausible and costly enough to prevent.
3. Automation supplies a faithful oracle rather than a weak proxy.
4. Protection value exceeds implementation, maintenance, execution, and evidence cost.

Static Skill prose normally earns metadata and reference validation, focused review, and representative forward execution—not assertions that freeze sentences, headings, optional fields, or a transient workflow layout. Machine-consumed schemas and executable scripts may earn focused tests for their actual consumers.

The root evaluation alone decides the user objective. Composite local suites are diagnostics and cannot replace it.
