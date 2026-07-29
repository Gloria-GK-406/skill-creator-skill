# Diagnose and Route Evidence

Classify the result from instruction following, acceptance, and baseline comparison. Persist only the decisive observation, verdict, and next semantic action through the selected runtime.

- **Candidate regression or wrong route:** The current candidate is worse than the immediately previous identity, damages protected behavior, or contradicts the selected cause. Record the decisive evidence, discard the current candidate through the runtime's version policy, restore the previous identity, close the failed hypothesis as rejected when applicable, and select another evidence-supported route.
- **Candidate implementation:** The Agent did not reliably follow the candidate, or the candidate does not faithfully implement the active hypothesis. Repair one evidenced defect and rerun the affected cases.
- **Topology concern:** A single candidate suggests an independently callable responsibility with its own input/output, acceptance boundary, and credible reuse or separate-evolution value. Preserve the observation without changing topology. In creation, route it to the later optimization review; in iteration, route it only when the user selected boundary or topology optimization.
- **Component implementation:** One component fails while its boundary and surrounding contracts remain valid. Revise that component, then rerun local, affected interface, impacted path, and root coverage.
- **Orchestration:** The coordinator selects the wrong component, passes the wrong valid artifact, or advances incorrectly while the topology remains valid. Repair the coordinator and rerun affected routing and root coverage.
- **Composition architecture:** Membership, responsibility, handoff contract, or topology is wrong. Close the current hypothesis and create a successor composition.
- **Solution hypothesis:** The Agent followed the Skill, but the result fails acceptance, fails to improve, regresses protected behavior, or imposes unacceptable cost. Close it and form a different hypothesis.
- **Problem:** The objective, baseline, scope, or acceptance is wrong. Reopen the confirmed problem and invalidate affected downstream conclusions.
- **Evaluation:** The test is contaminated, ambiguous, non-equivalent, or unable to distinguish improvement. Use the [Evaluation and Reliability Perspective](perspectives/05-evaluation-reliability.md) to establish the defect, then correct the [Root Evaluation](04-evaluation-set.md) and rerun without changing the Skill solely to satisfy the defective test.
- **Environment:** Tools, permissions, model availability, or infrastructure caused the result. Correct or report the environment without changing the hypothesis.

Keep the current hypothesis only while its core explanation and route remain plausible and the next change is a bounded implementation repair. Do not accumulate speculative instructions to make one failing example pass.
