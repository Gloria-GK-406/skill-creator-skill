# Test the Candidate

Bind the run to the candidate identity supplied by Git or the active controller. Do not make a copied Skill snapshot merely for the run.

Use a fresh subagent for candidate behavior testing. If no subagent is available, use a fresh independent session only when the selected runtime accepts that evidence limitation; otherwise mark the run blocked or inconclusive. Present the task as normal Skill use. Supply only the request and artifacts a real user would receive; do not leak the baseline output, hidden comparison conditions, suspected defect, prior verdict, or solution rationale.

Preserve raw request, output, trace, or user judgment only when it supports the verdict or future diagnosis. Do not use private chain-of-thought as evidence.

Assess separately:

1. Did the Skill activate or decline appropriately, and were its material instructions followed?
2. Did the result meet the predeclared observable condition?
3. Did it improve against or preserve the baseline without damaging protected behavior?

A functional case passes only when applicable activation and instruction following are demonstrated, acceptance is met, and the required improvement or preservation holds. A negative-trigger case may pass through correct non-activation. When conditions are not materially comparable, mark the comparison inconclusive rather than claiming improvement.

For subjective outcomes, blind candidate and baseline identity when practical and obtain the user's judgment or another valid external assessment.

Persist the observation and verdict through the selected runtime, then use [06-diagnose-and-iterate.md](06-diagnose-and-iterate.md) for any failure or inconclusive result.

For a composite candidate, use the cases defined by [04a-composite-evaluation.md](04a-composite-evaluation.md). Run the relevant component cases, then affected interfaces, impacted paths, and finally the root evaluation. Accept only one consistent complete-bundle revision.
