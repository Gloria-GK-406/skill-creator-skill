# Create a Skill

Use this route when no accepted Skill target exists for the confirmed reusable need. Creation produces an initial candidate first, then deliberately evaluates that candidate through the shared perspective sequence before final acceptance.

## 1. Confirm the Need and Baseline

Read [Define the Problem](../01-problem-definition.md) and, when baseline evidence is unresolved, [Establish the Baseline](../01b-baseline-reproduction.md). Run the baseline without a candidate Skill.

If controlled evidence and user intent show that a Skill has no demonstrated incremental value, use [Close Without a Skill Change](../09-close-without-skill.md). Do not manufacture a candidate merely to continue the route.

## 2. Build the Initial Candidate

Read [Form a Solution Hypothesis](../02-solution-hypothesis.md). Load the [Skill Template Catalog](../02a-skill-template-catalog.md) only while choosing the initial implementation shape.

- For one Skill, use [Build a Single-Skill Candidate](../03-candidate-skill.md).
- When the confirmed boundary already requires independently callable components, use [Build a Composite Candidate](../03a-composite-candidate.md).

This is a baseline candidate, not the final result. Keep it small enough that later evidence can identify which perspective or hypothesis caused an improvement.

## 3. Run the Ordered Perspective Sweep

Read the [Perspective Catalog](../perspectives/00-catalog.md), freeze its current creation order, then execute the `creation-sweep` mode in [Staged Iteration Control](../control/staged-iteration.md).

Invoke every configured perspective once in order. Each pass must return `needed`, `not-needed`, `misattributed`, or `inconclusive`:

- Apply a bounded change only for `needed`.
- For `not-needed`, state briefly why the current candidate is sufficient and continue.
- For `misattributed`, preserve the causal observation and continue in the fixed sequence; do not jump into an unbounded side investigation.
- For `inconclusive`, preserve the material uncertainty and continue only when final acceptance can still be meaningful.

Do not reopen an already completed perspective merely because another pass suggests optional polish. Revisit one only when final root evidence identifies it as the dominant unresolved cause.

## 4. Evaluate the Whole Result

Use [Define or Correct the Root Evaluation](../04-evaluation-set.md), plus [Define Composite Diagnostics](../04a-composite-evaluation.md) when applicable. Run [Test the Candidate](../05-test-candidate.md) against the whole accepted candidate identity, not against isolated perspective output.

Route failed or inconclusive evidence through [Diagnose and Route Evidence](../06-diagnose-and-iterate.md). Close each terminal hypothesis through [Close a Solution Hypothesis](../07-close-solution.md). Only after one complete candidate passes the root evaluation, use [Finalize the Skill Task](../08-finalize-task.md).
