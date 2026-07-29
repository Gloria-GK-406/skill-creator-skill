# Iterate an Existing Skill

Use this route for an existing Skill or Skill group. Start from an observed problem and one selected improvement direction; do not turn the request into a simultaneous audit of every possible concern.

## 1. Establish the Iteration Baseline

Read [Define the Problem](../01-problem-definition.md) and [Establish the Baseline](../01b-baseline-reproduction.md). Inspect the exact current Skill and its directly referenced resources, and bind the baseline to its accepted version identity.

Separate three things before continuing:

- the observed failure, cost, or desired improvement;
- the user's proposed cause, if any;
- the selected perspective that will test that cause.

When no direction was supplied, read the [Perspective Catalog](../perspectives/00-catalog.md), offer a short evidence-ranked choice, and let the user or active parent controller select one. Do not silently choose and execute a full sweep.

## 2. Test One Selected Direction

Load only the selected perspective from the catalog, then execute the `targeted-iteration` mode in [Staged Iteration Control](../control/staged-iteration.md). The perspective must test whether its claimed cause explains a material part of the observed problem before proposing edits.

Act on the pass outcome:

- `needed`: form or update the bounded [Solution Hypothesis](../02-solution-hypothesis.md), then change the [single Skill](../03-candidate-skill.md) or [composite candidate](../03a-composite-candidate.md) as justified.
- `not-needed`: make no mutation and explain why this direction has insufficient expected value.
- `misattributed`: make no mutation, identify the evidence against this cause, and name likely alternative perspectives. Stop so the user or parent controller can choose another direction.
- `inconclusive`: make no mutation, state what evidence is missing, and stop unless the user authorizes a bounded evidence-gathering step.

Never convert `misattributed` into an automatic reroute. A likely alternative is a recommendation, not permission to optimize it.

## 3. Verify a Needed Change

For `needed`, define or correct the [Root Evaluation](../04-evaluation-set.md) and any required [Composite Diagnostics](../04a-composite-evaluation.md), then [Test the Candidate](../05-test-candidate.md) under materially equivalent conditions.

Use [Diagnose and Route Evidence](../06-diagnose-and-iterate.md) for failure or uncertainty and [Close a Solution Hypothesis](../07-close-solution.md) for a terminal hypothesis. If a split or merge becomes justified, keep it inside the boundary/topology perspective and evaluate the complete Skill group. Finalize an accepted result through [Finalize the Skill Task](../08-finalize-task.md); otherwise use [Close Without a Skill Change](../09-close-without-skill.md) when controlled evidence and user intent establish no incremental value.
