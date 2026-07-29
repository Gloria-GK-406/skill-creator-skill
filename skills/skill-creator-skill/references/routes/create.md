# Create a Skill

Use this route when the user wants a new reusable Skill or Skill group and no accepted target exists. Prove value, start with one Skill, make it meet the objective through observed behavior, optimize its delivery cost, then run final acceptance.

## 1. Decide Whether Creation Is Valuable

Read [Analyze a New Skill Need](../01a-create-need-analysis.md). Continue only for `valuable`.

For `not-valuable`, use [Close Without a Skill Change](../09-close-without-skill.md). For `uncertain`, stop with the missing evidence. Do not create a candidate merely to continue the route.

For `valuable`, use [Define or Correct the Root Evaluation](../04-evaluation-set.md) before forming a solution or writing a candidate.

## 2. Build an Initial Single-Skill Candidate

Read [Form a Solution Hypothesis](../02-solution-hypothesis.md). Load the [Skill Template Catalog](../02a-skill-template-catalog.md) only while choosing the primary implementation mechanism, then use `Write` from [Write or Patch a Single-Skill Candidate](../03-candidate-skill.md).

Assume one Skill can satisfy the confirmed need. Build the smallest structurally valid candidate that expresses the hypothesis and can be tested. Keep this topology through the correctness loop; evaluate split or merge only in the later optimization review.

## 3. Iterate Until the Candidate Meets the Objective

Run this loop:

1. Bind one immutable candidate identity and [Test the Candidate](../05-test-candidate.md) with fresh subagent execution.
2. If the complete root evaluation passes, end the correctness loop.
3. For a failure or inconclusive result, use [Diagnose and Route Evidence](../06-diagnose-and-iterate.md), then use the correctness routing in the [Perspective Catalog](../perspectives/00-catalog.md) to select only the perspective supported by the observation.
4. Execute the `goal-iteration` mode in [Staged Iteration Control](../control/staged-iteration.md). Apply one bounded repair through [Write or Patch a Single-Skill Candidate](../03-candidate-skill.md) only when that perspective is causal, then rerun affected cases and the root evaluation.

Use [Close a Solution Hypothesis](../07-close-solution.md) when evidence rejects or supersedes a hypothesis during this loop. Do not close the active hypothesis as accepted yet; optimization may create a new candidate or topology. Return to the problem, evaluation, environment, or solution decision identified by diagnosis rather than accumulating instructions around a bad premise.

Stop the loop when the root evaluation passes, the evidence cannot support another bounded iteration, or the active runtime's iteration boundary is exhausted.

## 4. Run the Fixed Optimization Review

Only after Step 3 passes, load the creation optimization order from the [Perspective Catalog](../perspectives/00-catalog.md) and execute the `optimization-sweep` mode in [Staged Iteration Control](../control/staged-iteration.md).

Review exactly once, in order:

1. boundary and topology efficiency; for `needed`, use [Write or Patch a Single-Skill Candidate](../03-candidate-skill.md) when the selected target is one Skill, or [Write a Composite Candidate](../03a-composite-candidate.md) and define [Composite Diagnostics](../04a-composite-evaluation.md) before testing when it is composite;
2. runtime and artifact cost; and
3. execution and context efficiency.

This sweep reduces loading, token, execution, state, maintenance, or topology cost. It must not add constraints or strengthen behavior without an observed correctness failure. Route any newly discovered correctness problem back to Step 3.

If an optimization changes behavior, responsibility boundaries, or Skill-group topology, invalidate the prior root pass and return to Step 3 before continuing the optimization sequence. Otherwise rerun the affected checks and keep the change only when efficiency improves without weakening protected behavior.

## 5. Run Final Acceptance and Finish

Run the complete [Root Evaluation](../04-evaluation-set.md) against one final candidate identity. For a Skill group, also run the required [Composite Diagnostics](../04a-composite-evaluation.md) before the root cases. Validate metadata and local references, and execute every added or changed deterministic script.

Route any failure to the earliest affected step. Only after the complete final candidate passes, close the active [Solution Hypothesis](../07-close-solution.md) as accepted and use [Finalize the Skill Task](../08-finalize-task.md).
