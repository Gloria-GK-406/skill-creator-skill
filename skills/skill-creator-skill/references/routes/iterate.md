# Iterate an Existing Skill

Use this route when the user wants to diagnose or improve an existing Skill or Skill group. First decide whether modification has value, then iterate across evidence-supported problem perspectives until one final candidate satisfies the objective without regressing the prior version.

## 1. Decide Whether Modification Is Valuable

Read [Analyze an Existing Skill Problem](../01b-iterate-problem-analysis.md). This analysis owns the exact Skill baseline and returns `valuable`, `not-valuable`, or `uncertain`.

Continue only for `valuable`. For `not-valuable`, use [Close Without a Skill Change](../09-close-without-skill.md). For `uncertain`, stop with the missing evidence.

Separate three things before continuing:

- the observed failure, cost, or desired improvement;
- the user's proposed cause, if any;
- the selected perspective that will test that cause.

When no direction was supplied, read the [Perspective Catalog](../perspectives/00-catalog.md), offer a short evidence-ranked choice, and let the user or active parent controller select one. Do not silently choose and execute a full sweep.

Route split, merge, or another topology change through the boundary and topology perspective only when the user explicitly selects that optimization direction. Do not infer permission to change topology from another problem direction.

## 2. Iterate Across Evidence-Supported Perspectives

Define or correct the [Root Evaluation](../04-evaluation-set.md) before the first mutation. Add [Composite Diagnostics](../04a-composite-evaluation.md) when the baseline is already composite or the user-selected topology optimization changes its structure.

If the user's evidenced problem clearly maps to one perspective in the [Perspective Catalog](../perspectives/00-catalog.md), start there. Load only that perspective and execute the `targeted-iteration` mode in [Staged Iteration Control](../control/staged-iteration.md).

For each candidate iteration:

1. Validate that the selected perspective explains a material part of the current observation.
2. For `needed`, form or update a bounded [Solution Hypothesis](../02-solution-hypothesis.md). Use [Write or Patch a Single-Skill Candidate](../03-candidate-skill.md) when the selected target topology is one Skill, or [Write a Composite Candidate](../03a-composite-candidate.md) when it is composite. Preserve the current topology unless the user explicitly selected topology optimization. For `not-needed`, make no mutation and route from the evidence. For `misattributed` or `inconclusive`, make no mutation and select another supported perspective or ask the user for the missing judgment or evidence.
3. Bind one candidate identity. Before execution, choose between three and five independent trials. Use a fresh subagent for each trial through [Test the Candidate](../05-test-candidate.md), keep the candidate and material conditions fixed, and complete the declared trial count before judging it.
4. Compare the results with both the immediately previous candidate and the original accepted baseline.
5. Route the aggregate observation:
   - **Improved and complete:** keep the candidate and leave the loop.
   - **Improved but incomplete:** keep the candidate and continue with the same perspective while the same evidenced cause remains dominant.
   - **Improved with a new problem:** keep it only when protected behavior is preserved and the whole result still improves, then select the perspective supported by the new observation.
   - **Regressed or wrong route:** record the decisive evidence, discard the current candidate through the selected runtime's version policy, restore the immediately previous candidate identity, close the failed hypothesis as rejected when applicable, and select another route.
   - **Inconclusive after mutation:** do not advance the candidate. Restore the previous identity unless bounded additional evidence is explicitly chosen, then switch perspective or ask the user.

When Step 2 makes no mutation, skip Steps 3–5 and start the newly supported perspective pass or stop for user input.

Use [Diagnose and Route Evidence](../06-diagnose-and-iterate.md) after every failed, regressed, or inconclusive aggregate result. Switch perspectives only when new evidence identifies a different causal question; do not turn the loop into an unaimed full audit.

Continue until the complete root evaluation passes, no evidence-supported route remains, or the active runtime's iteration boundary is exhausted.

## 3. Run Final Acceptance and Finish

Bind one final Skill or Skill-group identity. Preselect between three and five fresh independent subagent trials and run the complete [Root Evaluation](../04-evaluation-set.md) under materially equivalent conditions. For a composite, run the required [Composite Diagnostics](../04a-composite-evaluation.md) before the root cases.

Validate metadata and local references, and execute every added or changed deterministic script. If final evidence regresses against the prior accepted version or reveals another material problem, return to Step 2 and select the supported perspective.

Only after the complete final candidate passes, close the active [Solution Hypothesis](../07-close-solution.md) as accepted and use [Finalize the Skill Task](../08-finalize-task.md).
