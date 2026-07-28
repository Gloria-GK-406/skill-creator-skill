# Define or Correct the Root Evaluation Set

Create `evaluation/cases.yaml` from the bundled asset and bind `problem_ref` to the sealed problem. Include only cases needed to cover positive and negative triggers, representative behavior, the dominant failure, protected regressions, and practical holdouts.

For every case, define before execution:

- the normal user request and every provided artifact with path and SHA-256;
- the source problem case, scenario, message, or artifact;
- relevant frozen baseline run refs with verified digests;
- one observable pass condition;
- one improvement or preservation condition against the baseline;
- protected behavior that must remain valid.

Use materially equivalent requests and artifacts for baseline and candidate executions. If a baseline limitation prevents fair comparison, correct the evaluation or reopen the problem; do not weaken the condition after seeing output.

When ready, set `status: ready` and write `evaluation/cases.sha256`. If the suite changes, preserve the old YAML and checksum under `evaluation/revisions/revision-NNN/`, increment `revision`, explain the defect in the surrounding task record, and reseal. Never edit a ready revision in place.

Each test run receives one complete case snapshot as `evaluation-case.yaml` and binds that snapshot by digest. This keeps later suite revisions from reinterpreting earlier results.

The root suite alone decides the user objective. Composite scoped suites are diagnostics and cannot weaken or replace it.

## Decide What Deserves Automated Regression Protection

Before turning an acceptance condition into an executable test, establish all of the following:

1. The condition protects important observable behavior, not the current wording or incidental file shape.
2. A later change could plausibly break it without the failure being obvious in an ordinary diff or review.
3. The automated oracle can faithfully distinguish success from failure.
4. The expected prevention value exceeds the test's maintenance and execution cost.

If any condition is absent, do not manufacture a test merely because the task changes behavior. Use the cheapest faithful verification instead. Static Skill prose normally needs structural validation, focused review, and representative forward execution; it does not earn assertions that freeze sentences, headings, or optional fields. Machine-consumed schemas and executable scripts may earn focused tests for their real parser or runtime contracts. Record protected behavior in the evaluation case even when its verification method is observation rather than automation.
