# Analyze a New Skill Need

Use this analysis only when no accepted Skill target exists. Complete the selected runtime's problem and baseline record before proposing a solution.

## 1. Define the User Need

Establish:

- the observable behavior the user wants and the future contexts where it should recur;
- the contexts to exclude;
- exact requests, inputs, current no-Skill behavior when known, desired behavior, and protected nearby behavior;
- user observations separately from proposed causes or solutions; and
- acceptance examples that distinguish improvement from merely different output.

For subjective language, obtain concrete examples and contrasts. Confirm the need with the user when its meaning or boundary remains materially ambiguous. Do not treat the stated need as proof that a no-Skill problem exists.

## 2. Demonstrate the Need and Bind the No-Skill Baseline

Use either a user-provided auditable record or controlled independent runs.

An auditable record must contain the original request, inputs, material context, actual output or trace, evidence that no candidate Skill was loaded, and the observable mismatch. A conclusion or paraphrase without the underlying record is insufficient.

For controlled runs:

1. Define the observable pass and failure conditions before execution.
2. Preselect between two and five trials. Use a fresh independent subagent for each trial, with a maximum of five. If two independent runs are unavailable, use an auditable record or conclude `uncertain`; do not reuse one contaminated context as independent evidence.
3. Give each subagent the normal request and task-local artifacts without a candidate Skill, suspected cause, expected correction, or another run's output.
4. Keep model, tools, and material conditions equivalent enough to compare.
5. Preserve the decisive outputs or traces and complete the declared trial count. Do not add trials after seeing the results.

Classify existence separately from value:

- `demonstrated`: an auditable record or at least one valid run meets the predeclared failure condition; record the observed frequency as `failures / valid trials` when trials were run;
- `not-demonstrated`: every valid trial meets the requested behavior and no auditable failure record establishes otherwise;
- `uncertain`: the record is incomplete, the runs are blocked or materially incomparable, or the evidence cannot support either classification.

Bind the no-Skill baseline to the exact request, conditions, evidence, outcomes, and coverage limits.

## 3. Determine Creation Value

Judge whether a Skill is a worthwhile intervention, separately from whether a failure occurred:

- the behavior has credible reuse across future tasks rather than one-case value;
- a Skill can plausibly change the observed behavior;
- the issue is not better explained by a tool, environment, invalid evaluation, or isolated execution error;
- expected improvement justifies context, execution, and maintenance cost; and
- the intervention can preserve nearby behavior that already works.

Do not assume the user's proposed cause or requested implementation proves that a Skill is the right intervention.

## 4. Select the Conclusion

Return exactly one value conclusion while preserving the separate existence classification:

- `valuable`: evidence establishes the need and a Skill has credible reusable incremental value;
- `not-valuable`: the baseline is sufficient, the problem is not demonstrated, or a Skill is not a worthwhile intervention despite a real problem;
- `uncertain`: the available evidence cannot establish either conclusion within the five-trial limit.

Show the user a compact synthesis of the need, baseline, existence result, value reasoning, protected behavior, evidence limits, and conclusion. Only `valuable` may proceed to a solution hypothesis. Close `not-valuable` without creating a candidate. For `uncertain`, stop and state the specific evidence needed to continue.
