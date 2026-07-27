# Diagnose and Route Test Evidence

Classify failures before changing anything:

- **Candidate implementation failure:** The mechanism remains plausible, but its wording, trigger, loading, sequencing, or degree of freedom is defective. Return to candidate construction, increment its revision, and retest within the same solution.
- **Solution hypothesis failure:** The candidate performed the sealed mechanism, but the target behavior did not improve or unacceptable tradeoffs appeared. Close this solution and create the next solution from preserved lessons.
- **Problem-content failure:** The objective, baseline, subjective term, scope, or acceptance criteria were wrong. Stop solution work and explicitly reopen the problem revision.
- **Evaluation failure:** The test was contaminated, ambiguous, or unable to distinguish success. Correct the evaluation and rerun without changing the solution solely to satisfy a defective test.
- **Environment failure:** Tools, permissions, model availability, or infrastructure caused the result. Correct or report the environment without changing the Skill hypothesis.

Treat a solution as structurally wrong when the candidate correctly executes its hypothesized mechanism and the mechanism still fails. Do not decide from the apparent size of the textual edit.

Record the classification and evidence in the test run before returning to the router.
