# Diagnose and Route Test Evidence

Classify failures from three observations: whether the Agent followed the candidate Skill, whether the result satisfied the sealed acceptance criteria, and whether it improved against or preserved the frozen baseline.

- **Candidate implementation failure:** The Agent did not reliably follow the candidate Skill, or the candidate did not faithfully implement the sealed solution. Repair one evidenced implementation defect, create the next candidate revision, and rerun the same case against the same baseline.
- **Solution hypothesis failure:** The Agent followed the candidate Skill, but the result failed the sealed acceptance criteria, remained unchanged from baseline, regressed, or introduced an unacceptable protected-behavior cost. Close this solution and create a new solution hypothesis.
- **Problem-content failure:** The objective, baseline, subjective term, scope, or acceptance criteria were wrong. Stop solution work and explicitly reopen the problem revision.
- **Evaluation failure:** The test was contaminated, ambiguous, leaked hidden expectations, used a non-equivalent baseline, or could not distinguish improvement. Correct the evaluation and rerun without changing the solution solely to satisfy a defective test.
- **Environment failure:** Tools, permissions, model availability, or infrastructure caused the result. Correct or report the environment without changing the Skill hypothesis.

Record the classification and evidence in the test run before returning to the router. Keep the solution only while its core hypothesis remains plausible and the next change is an implementation repair. Do not accumulate speculative instructions to make one failing example pass.
